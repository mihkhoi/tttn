import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../shared/widgets/add_button.dart';
import '../../categories/models/category_model.dart';
import '../../categories/providers/category_provider.dart';
import '../../transactions/providers/transaction_provider.dart';
import '../models/budget_model.dart';
import '../providers/budget_provider.dart';
import '../services/budget_recommendation_service.dart';
import '../widgets/budget_vs_actual_chart.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  int selectedYear = DateTime.now().year;
  int selectedMonth = DateTime.now().month;

  final currencyFormat = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: '₫',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();

    final categoryProvider = context.read<CategoryProvider>();
    Future.microtask(() async {
      await categoryProvider.loadCategories();
      await loadBudgets();
    });
  }

  Future<void> loadBudgets() {
    return context.read<BudgetProvider>().loadBudgets(
      year: selectedYear,
      month: selectedMonth,
    );
  }

  Future<void> showMonthYearPicker() async {
    int tempMonth = selectedMonth;
    int tempYear = selectedYear;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Chọn kỳ ngân sách'),
              content: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      initialValue: tempMonth,
                      decoration: const InputDecoration(
                        labelText: 'Tháng',
                        prefixIcon: Icon(Icons.calendar_month_outlined),
                      ),
                      items: List.generate(12, (index) {
                        final month = index + 1;

                        return DropdownMenuItem<int>(
                          value: month,
                          child: Text('Tháng $month'),
                        );
                      }),
                      onChanged: (value) {
                        if (value == null) return;

                        setDialogState(() {
                          tempMonth = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      initialValue: tempYear,
                      decoration: const InputDecoration(
                        labelText: 'Năm',
                        prefixIcon: Icon(Icons.event_outlined),
                      ),
                      items: List.generate(7, (index) {
                        final year = DateTime.now().year - 3 + index;

                        return DropdownMenuItem<int>(
                          value: year,
                          child: Text(year.toString()),
                        );
                      }),
                      onChanged: (value) {
                        if (value == null) return;

                        setDialogState(() {
                          tempYear = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      selectedMonth = tempMonth;
                      selectedYear = tempYear;
                    });

                    Navigator.pop(dialogContext);
                    loadBudgets();
                  },
                  child: const Text('Áp dụng'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showRecommendations() async {
    final transactionProvider = context.read<TransactionProvider>();

    await transactionProvider.loadTransactions();

    final transactions = transactionProvider.transactions;
    final categorySpending = <String, List<num>>{};

    for (final t in transactions) {
      if (t.type == 'EXPENSE') {
        categorySpending.putIfAbsent(t.categoryName, () => []);
        categorySpending[t.categoryName]!.add(t.amount);
      }
    }

    final categories = categorySpending.entries.map((e) {
      final amounts = e.value;
      final avg = amounts.reduce((a, b) => a + b) / amounts.length;
      final maxV = amounts.reduce((a, b) => a > b ? a : b);
      return {
        'categoryName': e.key,
        'averageSpending': avg.toDouble(),
        'maxSpending': maxV.toDouble(),
      };
    }).toList();

    final totalIncome =
        transactions
            .where((t) => t.type == 'INCOME')
            .fold<num>(0, (sum, t) => sum + t.amount)
            .toDouble();

    final service = BudgetRecommendationService();
    final recommendations = await service.getRecommendations(
      totalIncome: totalIncome,
      categories: categories,
    );

    if (!mounted) return;

    if (recommendations.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không có gợi ý ngân sách nào')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.auto_awesome, color: Colors.amber, size: 24),
            const SizedBox(width: 8),
            const Text('Gợi ý ngân sách'),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: ListView(
            shrinkWrap: true,
            children: recommendations.map((rec) {
              final suggested = rec['suggestedLimit'] as num;
              return ListTile(
                title: Text(rec['categoryName'] as String),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Gợi ý: ${currencyFormat.format(suggested)}'),
                    Text(
                      rec['reason'] as String? ?? '',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                leading: const Icon(Icons.lightbulb_outline, color: Colors.amber),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đóng'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              final budgetProvider = context.read<BudgetProvider>();
              final catProvider = context.read<CategoryProvider>();
              int applied = 0;
              for (final rec in recommendations) {
                final catName = rec['categoryName'] as String;
                final suggested = rec['suggestedLimit'] as num;
                final cat = catProvider.categories.where((c) => c.name == catName).firstOrNull;
                if (cat != null) {
                  final existing = budgetProvider.budgets.where((b) => b.categoryId == cat.id).firstOrNull;
                  if (existing != null) {
                    await budgetProvider.updateBudget(id: existing.id, limitAmount: suggested, year: selectedYear, month: selectedMonth, categoryId: cat.id);
                  } else {
                    await budgetProvider.createBudget(limitAmount: suggested, year: selectedYear, month: selectedMonth, categoryId: cat.id);
                  }
                  applied++;
                }
              }
              if (ctx.mounted) Navigator.pop(ctx);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Đã áp dụng $applied gợi ý ngân sách')),
              );
            },
            icon: const Icon(Icons.check),
            label: const Text('Áp dụng tất cả'),
          ),
        ],
      ),
    );
  }

  Future<void> showBudgetDialog({BudgetModel? budget}) async {
    final limitAmountController = TextEditingController(
      text: budget?.limitAmount.toString() ?? '',
    );

    int? selectedCategoryId = budget?.categoryId;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final categories = context.watch<CategoryProvider>().categories;

            final expenseCategories = categories
                .where((category) => category.type == 'EXPENSE')
                .toList();

            final validSelectedCategoryId =
                expenseCategories.any(
                  (category) => category.id == selectedCategoryId,
                )
                ? selectedCategoryId
                : null;

            return AlertDialog(
              title: Text(budget == null ? 'Thêm ngân sách' : 'Sửa ngân sách'),
              content: SizedBox(
                width: 460,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_month,
                              color: Color(0xFF2563EB),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Kỳ ngân sách: Tháng $selectedMonth/$selectedYear',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1D4ED8),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: limitAmountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Hạn mức ngân sách',
                          hintText: 'Ví dụ: 2000000',
                          prefixIcon: Icon(Icons.savings_outlined),
                        ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        initialValue: validSelectedCategoryId,
                        decoration: const InputDecoration(
                          labelText: 'Danh mục chi tiêu',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: expenseCategories.map((CategoryModel category) {
                          return DropdownMenuItem<int>(
                            value: category.id,
                            child: Text(category.name),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            selectedCategoryId = value;
                          });
                        },
                      ),
                      if (expenseCategories.isEmpty) ...[
                        const SizedBox(height: 12),
                        const Text(
                          'Bạn cần tạo ít nhất một danh mục Chi tiêu trước.',
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final limitAmount = num.tryParse(
                      limitAmountController.text.trim().replaceAll('.', ''),
                    );

                    if (limitAmount == null || limitAmount <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Hạn mức ngân sách không hợp lệ'),
                        ),
                      );
                      return;
                    }

                    if (selectedCategoryId == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Vui lòng chọn danh mục')),
                      );
                      return;
                    }

                    final provider = context.read<BudgetProvider>();

                    final success = budget == null
                        ? await provider.createBudget(
                            limitAmount: limitAmount,
                            year: selectedYear,
                            month: selectedMonth,
                            categoryId: selectedCategoryId!,
                          )
                        : await provider.updateBudget(
                            id: budget.id,
                            limitAmount: limitAmount,
                            year: selectedYear,
                            month: selectedMonth,
                            categoryId: selectedCategoryId!,
                          );

                    if (!mounted) return;

                    if (success) {
                      // ignore: use_build_context_synchronously
                      Navigator.pop(dialogContext);
                      // ignore: use_build_context_synchronously
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            budget == null
                                ? 'Thêm ngân sách thành công'
                                : 'Cập nhật ngân sách thành công',
                          ),
                        ),
                      );
                    } else {
                      // ignore: use_build_context_synchronously
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            provider.errorMessage ?? 'Có lỗi xảy ra',
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('Lưu'),
                ),
              ],
            );
          },
        );
      },
    );

    limitAmountController.dispose();
  }

  Future<void> confirmDelete(BudgetModel budget) async {
    final provider = context.read<BudgetProvider>();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Xóa ngân sách'),
          content: Text(
            'Bạn có chắc muốn xóa ngân sách "${budget.categoryName}" không?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Xóa'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    final success = await provider.deleteBudget(
      id: budget.id,
      year: selectedYear,
      month: selectedMonth,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Xóa ngân sách thành công'
              : provider.errorMessage ?? 'Xóa thất bại',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BudgetProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ngân sách'),
        actions: [
          IconButton(
            onPressed: _showRecommendations,
            icon: const Icon(Icons.auto_awesome_outlined),
            tooltip: 'Gợi ý ngân sách',
          ),
          IconButton(onPressed: loadBudgets, icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: AddButton(onPressed: () => showBudgetDialog(), label: 'Thêm'),
      body: RefreshIndicator(
        onRefresh: loadBudgets,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildPeriodCard(),
            const BudgetVsActualChart(),
            const SizedBox(height: 16),
            if (provider.isLoading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (provider.errorMessage != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    provider.errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              )
            else if (provider.budgets.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(18),
                  child: Text('Chưa có ngân sách nào cho kỳ này'),
                ),
              )
            else
              ...provider.budgets.map((budget) {
                return _budgetCard(budget);
              }),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 560;

            final periodInfo = Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.calendar_month,
                    color: Color(0xFF2563EB),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kỳ ngân sách',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tháng $selectedMonth/$selectedYear',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );

            final button = ElevatedButton.icon(
              onPressed: showMonthYearPicker,
              icon: const Icon(Icons.tune),
              label: const Text('Đổi tháng'),
            );

            if (isWide) {
              return Row(
                children: [
                  Expanded(child: periodInfo),
                  button,
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [periodInfo, const SizedBox(height: 14), button],
            );
          },
        ),
      ),
    );
  }

  Widget _budgetCard(BudgetModel budget) {
    final progress = (budget.usedPercentage / 100).clamp(0.0, 1.0);
    final isExceeded = budget.exceeded;

    final statusColor = isExceeded
        ? const Color(0xFFDC2626)
        : const Color(0xFF16A34A);

    final statusText = isExceeded ? 'Đã vượt ngân sách' : 'Trong hạn mức';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 560;

                  final titleBlock = Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: statusColor.withValues(alpha: 0.12),
                        child: Icon(
                          isExceeded
                              ? Icons.warning_amber
                              : Icons.account_balance_wallet,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          budget.categoryName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  );

                  final actions = Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => showBudgetDialog(budget: budget),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        onPressed: () => confirmDelete(budget),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  );

                  if (isWide) {
                    return Row(
                      children: [
                        Expanded(child: titleBlock),
                        actions,
                      ],
                    );
                  }

                  return Column(
                    children: [
                      titleBlock,
                      const SizedBox(height: 8),
                      Align(alignment: Alignment.centerRight, child: actions),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                borderRadius: BorderRadius.circular(999),
              ),
              const SizedBox(height: 14),
              _buildBudgetInfoGrid(budget),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$statusText • Đã dùng ${budget.usedPercentage.toStringAsFixed(2)}%',
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBudgetInfoGrid(BudgetModel budget) {
    final items = [
      _BudgetInfoItem(
        label: 'Hạn mức',
        value: currencyFormat.format(budget.limitAmount),
      ),
      _BudgetInfoItem(
        label: 'Đã dùng',
        value: currencyFormat.format(budget.spentAmount),
      ),
      _BudgetInfoItem(
        label: 'Còn lại',
        value: currencyFormat.format(budget.remainingAmount),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 620;

        if (isWide) {
          return Row(
            children: items.map((item) {
              return Expanded(child: _budgetInfoBox(item));
            }).toList(),
          );
        }

        return Column(
          children: items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _budgetInfoBox(item),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _budgetInfoBox(_BudgetInfoItem item) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.label, style: const TextStyle(color: Color(0xFF64748B))),
          const SizedBox(height: 6),
          Text(item.value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _BudgetInfoItem {
  final String label;
  final String value;

  const _BudgetInfoItem({required this.label, required this.value});
}
