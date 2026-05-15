import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../categories/models/category_model.dart';
import '../../categories/providers/category_provider.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import '../services/ai_service.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  int selectedYear = DateTime.now().year;
  int selectedMonth = DateTime.now().month;

  final currencyFormat = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: '₫',
    decimalDigits: 0,
  );

  final AiService aiService = AiService();
  final searchController = TextEditingController();

  String selectedTypeFilter = 'ALL';

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      await context.read<CategoryProvider>().loadCategories();
      await context.read<TransactionProvider>().loadTransactions();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> refreshTransactions() {
    return context.read<TransactionProvider>().loadTransactions();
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
              title: const Text('Chọn kỳ giao dịch'),
              content: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      value: tempMonth,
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
                      value: tempYear,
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

  CategoryModel? findBestMatchedCategory({
    required List<CategoryModel> categories,
    required String predictedCategory,
    required String predictedType,
  }) {
    final normalizedPredictedCategory = predictedCategory.toLowerCase().trim();

    final sameTypeCategories = categories
        .where((category) => category.type == predictedType)
        .toList();

    if (sameTypeCategories.isEmpty) {
      return null;
    }

    for (final category in sameTypeCategories) {
      if (category.name.toLowerCase().trim() == normalizedPredictedCategory) {
        return category;
      }
    }

    for (final category in sameTypeCategories) {
      final categoryName = category.name.toLowerCase().trim();

      if (categoryName.contains(normalizedPredictedCategory)) {
        return category;
      }
    }

    for (final category in sameTypeCategories) {
      final categoryName = category.name.toLowerCase().trim();

      if (normalizedPredictedCategory.contains(categoryName)) {
        return category;
      }
    }

    return null;
  }

  List<TransactionModel> getFilteredTransactions(
    List<TransactionModel> transactions,
  ) {
    final keyword = searchController.text.toLowerCase().trim();

    return transactions.where((transaction) {
      final transactionDate = DateTime.tryParse(transaction.transactionDate);

      final matchesMonthYear =
          transactionDate != null &&
          transactionDate.year == selectedYear &&
          transactionDate.month == selectedMonth;

      final description = transaction.description?.toLowerCase() ?? '';
      final categoryName = transaction.categoryName.toLowerCase();

      final matchesKeyword =
          keyword.isEmpty ||
          description.contains(keyword) ||
          categoryName.contains(keyword);

      final matchesType =
          selectedTypeFilter == 'ALL' || transaction.type == selectedTypeFilter;

      return matchesMonthYear && matchesKeyword && matchesType;
    }).toList();
  }

  String getDefaultTransactionDate() {
    final now = DateTime.now();

    if (now.year == selectedYear && now.month == selectedMonth) {
      return DateFormat('yyyy-MM-dd').format(now);
    }

    return DateFormat(
      'yyyy-MM-dd',
    ).format(DateTime(selectedYear, selectedMonth, 1));
  }

  Future<void> showTransactionDialog({TransactionModel? transaction}) async {
    final amountController = TextEditingController(
      text: transaction?.amount.toString() ?? '',
    );

    final descriptionController = TextEditingController(
      text: transaction?.description ?? '',
    );

    final dateController = TextEditingController(
      text: transaction?.transactionDate ?? getDefaultTransactionDate(),
    );

    int? selectedCategoryId = transaction?.categoryId;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final categories = context.watch<CategoryProvider>().categories;

            final validSelectedCategoryId =
                categories.any((category) => category.id == selectedCategoryId)
                ? selectedCategoryId
                : null;

            return AlertDialog(
              title: Text(
                transaction == null ? 'Thêm giao dịch' : 'Sửa giao dịch',
              ),
              content: SizedBox(
                width: 480,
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
                                'Kỳ giao dịch đang xem: Tháng $selectedMonth/$selectedYear',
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
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Số tiền',
                          hintText: 'Ví dụ: 45000',
                          prefixIcon: Icon(Icons.payments_outlined),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Mô tả',
                          hintText: 'Ví dụ: trà sữa 45k',
                          prefixIcon: Icon(Icons.notes_outlined),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final description = descriptionController.text
                                .trim();

                            if (description.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Nhập mô tả trước khi dùng AI'),
                                ),
                              );
                              return;
                            }

                            try {
                              final result = await aiService
                                  .classifyTransaction(
                                    description: description,
                                  );

                              final categories = context
                                  .read<CategoryProvider>()
                                  .categories;

                              final matchedCategory = findBestMatchedCategory(
                                categories: categories,
                                predictedCategory: result.predictedCategory,
                                predictedType: result.predictedType,
                              );

                              if (matchedCategory == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'AI gợi ý "${result.predictedCategory}" nhưng chưa tìm thấy danh mục phù hợp. Hãy tạo danh mục trước.',
                                    ),
                                  ),
                                );
                                return;
                              }

                              setDialogState(() {
                                selectedCategoryId = matchedCategory.id;
                              });

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'AI gợi ý: ${result.predictedCategory} '
                                    '→ chọn "${matchedCategory.name}" '
                                    '(${(result.confidence * 100).toStringAsFixed(0)}%)',
                                  ),
                                ),
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    e.toString().replaceFirst(
                                      'Exception: ',
                                      '',
                                    ),
                                  ),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.auto_awesome),
                          label: const Text('Gợi ý AI'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: dateController,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'Ngày giao dịch',
                          prefixIcon: Icon(Icons.calendar_month_outlined),
                        ),
                        onTap: () async {
                          final pickedDate = await showDatePicker(
                            context: context,
                            initialDate:
                                DateTime.tryParse(dateController.text) ??
                                DateTime(selectedYear, selectedMonth, 1),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                          );

                          if (pickedDate != null) {
                            dateController.text = DateFormat(
                              'yyyy-MM-dd',
                            ).format(pickedDate);
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        value: validSelectedCategoryId,
                        decoration: const InputDecoration(
                          labelText: 'Danh mục',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: categories.map((CategoryModel category) {
                          final isExpense = category.type == 'EXPENSE';

                          final label = isExpense
                              ? '${category.name} - Chi tiêu'
                              : '${category.name} - Thu nhập';

                          return DropdownMenuItem<int>(
                            value: category.id,
                            child: Text(label),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            selectedCategoryId = value;
                          });
                        },
                      ),
                      if (categories.isEmpty) ...[
                        const SizedBox(height: 12),
                        const Text(
                          'Bạn cần tạo danh mục trước khi thêm giao dịch.',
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
                    final amount = num.tryParse(amountController.text.trim());
                    final description = descriptionController.text.trim();
                    final transactionDate = dateController.text.trim();

                    if (amount == null || amount <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Số tiền không hợp lệ')),
                      );
                      return;
                    }

                    if (selectedCategoryId == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Vui lòng chọn danh mục')),
                      );
                      return;
                    }

                    final provider = context.read<TransactionProvider>();

                    final success = transaction == null
                        ? await provider.createTransaction(
                            amount: amount,
                            description: description,
                            transactionDate: transactionDate,
                            categoryId: selectedCategoryId!,
                          )
                        : await provider.updateTransaction(
                            id: transaction.id,
                            amount: amount,
                            description: description,
                            transactionDate: transactionDate,
                            categoryId: selectedCategoryId!,
                          );

                    if (!mounted) return;

                    if (success) {
                      Navigator.pop(dialogContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            transaction == null
                                ? 'Thêm giao dịch thành công'
                                : 'Cập nhật giao dịch thành công',
                          ),
                        ),
                      );
                      setState(() {});
                    } else {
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

    amountController.dispose();
    descriptionController.dispose();
    dateController.dispose();
  }

  Future<void> confirmDelete(TransactionModel transaction) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Xóa giao dịch'),
          content: Text(
            'Bạn có chắc muốn xóa giao dịch "${transaction.description ?? transaction.categoryName}" không?',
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

    final provider = context.read<TransactionProvider>();
    final success = await provider.deleteTransaction(transaction.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Xóa giao dịch thành công'
              : provider.errorMessage ?? 'Xóa thất bại',
        ),
      ),
    );

    if (success) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final filteredTransactions = getFilteredTransactions(provider.transactions);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý giao dịch'),
        actions: [
          IconButton(
            onPressed: refreshTransactions,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showTransactionDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Thêm'),
      ),
      body: RefreshIndicator(
        onRefresh: refreshTransactions,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildPeriodCard(),
            const SizedBox(height: 16),
            _buildFilterCard(
              total: provider.transactions.length,
              filtered: filteredTransactions.length,
            ),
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
            else if (filteredTransactions.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(18),
                  child: Text('Không tìm thấy giao dịch phù hợp'),
                ),
              )
            else
              ...filteredTransactions.map((transaction) {
                return _buildTransactionCard(transaction);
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
                    color: const Color(0xFF2563EB).withOpacity(0.12),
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
                        'Kỳ giao dịch',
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

  Widget _buildFilterCard({required int total, required int filtered}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                labelText: 'Tìm kiếm giao dịch',
                hintText: 'Ví dụ: trà sữa, lương, ăn uống...',
              ),
              onChanged: (_) {
                setState(() {});
              },
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'ALL',
                      label: Text('Tất cả'),
                      icon: Icon(Icons.list),
                    ),
                    ButtonSegment(
                      value: 'EXPENSE',
                      label: Text('Chi'),
                      icon: Icon(Icons.arrow_downward),
                    ),
                    ButtonSegment(
                      value: 'INCOME',
                      label: Text('Thu'),
                      icon: Icon(Icons.arrow_upward),
                    ),
                  ],
                  selected: {selectedTypeFilter},
                  onSelectionChanged: (values) {
                    setState(() {
                      selectedTypeFilter = values.first;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Hiển thị $filtered/$total giao dịch trong tháng $selectedMonth/$selectedYear',
                style: const TextStyle(color: Color(0xFF64748B)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionCard(TransactionModel transaction) {
    final isExpense = transaction.type == 'EXPENSE';
    final color = isExpense ? const Color(0xFFDC2626) : const Color(0xFF16A34A);

    final title = transaction.description?.isNotEmpty == true
        ? transaction.description!
        : transaction.categoryName;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color.withOpacity(0.12),
                    child: Icon(
                      isExpense ? Icons.arrow_downward : Icons.arrow_upward,
                      color: color,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${transaction.categoryName} • ${transaction.transactionDate}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    currencyFormat.format(transaction.amount),
                    style: TextStyle(fontWeight: FontWeight.bold, color: color),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () =>
                        showTransactionDialog(transaction: transaction),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Sửa'),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: () => confirmDelete(transaction),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Xóa'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
