import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../bank_accounts/providers/bank_account_provider.dart';
import '../../categories/models/category_model.dart';
import '../../categories/providers/category_provider.dart';
import '../../../shared/themes/app_theme.dart';
import '../../../shared/widgets/add_button.dart';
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
    locale: 'vi_VN', symbol: '₫', decimalDigits: 0,
  );

  final AiService aiService = AiService();
  final searchController = TextEditingController();
  final _scrollController = ScrollController();

  // Selection mode for bulk delete
  bool _selectionMode = false;
  final Set<int> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    final categoryProvider = context.read<CategoryProvider>();
    final transactionProvider = context.read<TransactionProvider>();
    Future.microtask(() async {
      await categoryProvider.loadCategories();
      await transactionProvider.loadTransactions();
    });

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<TransactionProvider>().loadMore();
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> refreshTransactions() {
    _selectionMode = false;
    _selectedIds.clear();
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
              title: Text('Chọn kỳ giao dịch',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              content: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      initialValue: tempMonth,
                      decoration: const InputDecoration(labelText: 'Tháng', prefixIcon: Icon(Icons.calendar_month_outlined)),
                      items: List.generate(12, (index) => DropdownMenuItem(value: index + 1, child: Text('Tháng ${index + 1}'))),
                      onChanged: (value) { if (value != null) setDialogState(() => tempMonth = value); },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      initialValue: tempYear,
                      decoration: const InputDecoration(labelText: 'Năm', prefixIcon: Icon(Icons.event_outlined)),
                      items: List.generate(7, (index) => DropdownMenuItem(value: DateTime.now().year - 3 + index, child: Text('${DateTime.now().year - 3 + index}'))),
                      onChanged: (value) { if (value != null) setDialogState(() => tempYear = value); },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Hủy')),
                ElevatedButton(
                  onPressed: () { setState(() { selectedMonth = tempMonth; selectedYear = tempYear; }); Navigator.pop(dialogContext); },
                  child: const Text('Áp dụng'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String getDefaultTransactionDate() {
    final now = DateTime.now();
    if (now.year == selectedYear && now.month == selectedMonth) return DateFormat('yyyy-MM-dd').format(now);
    return DateFormat('yyyy-MM-dd').format(DateTime(selectedYear, selectedMonth, 1));
  }

  Future<void> showTransactionDialog({TransactionModel? transaction}) async {
    final amountController = TextEditingController(text: transaction?.amount.toString() ?? '');
    final descriptionController = TextEditingController(text: transaction?.description ?? '');
    final dateController = TextEditingController(text: transaction?.transactionDate ?? getDefaultTransactionDate());

    int? selectedCategoryId = transaction?.categoryId;
    int? selectedBankAccountId = transaction?.bankAccountId;
    String selectedCurrency = transaction?.currency ?? 'VND';
    const currencies = ['VND', 'USD', 'EUR', 'GBP', 'JPY', 'KRW', 'CNY', 'SGD', 'THB', 'AUD'];
    bool useAI = transaction == null && selectedCategoryId == null;

    final bankAccountProvider = context.read<BankAccountProvider>();
    if (bankAccountProvider.accounts.isEmpty) bankAccountProvider.load();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final categories = context.watch<CategoryProvider>().categories;
            final validSelectedCategoryId = categories.any((c) => c.id == selectedCategoryId) ? selectedCategoryId : null;
            final bankAccounts = context.watch<BankAccountProvider>().accounts;
            final validSelectedBankAccountId = bankAccounts.any((a) => a.id == selectedBankAccountId) ? selectedBankAccountId : null;

            return AlertDialog(
              title: Text(transaction == null ? 'Thêm giao dịch' : 'Sửa giao dịch'),
              content: SizedBox(
                width: 480,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: double.infinity, padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(16)),
                        child: Row(children: [
                          const Icon(Icons.calendar_month, color: Color(0xFF2563EB)),
                          const SizedBox(width: 10),
                          Expanded(child: Text('Kỳ: Tháng $selectedMonth/$selectedYear',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8)))),
                        ]),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Số tiền', hintText: 'Ví dụ: 45000', prefixIcon: Icon(Icons.payments_outlined)),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: descriptionController,
                        decoration: const InputDecoration(labelText: 'Mô tả', hintText: 'Ví dụ: trà sữa 45k', prefixIcon: Icon(Icons.notes_outlined)),
                      ),
                      if (transaction == null) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final desc = descriptionController.text.trim();
                              final messenger = ScaffoldMessenger.of(context);
                              if (desc.isEmpty) {
                                messenger.showSnackBar(
                                  const SnackBar(content: Text('Nhập mô tả trước khi dùng AI')));
                                return;
                              }
                              try {
                                final catProvider = context.read<CategoryProvider>();
                                final result = await aiService.classifyTransaction(description: desc);
                                if (result.predictedCategory.isEmpty) {
                                  if (context.mounted) {
                                    messenger.showSnackBar(
                                      const SnackBar(content: Text('AI hiện không khả dụng. Vui lòng thử lại sau.')));
                                  }
                                  return;
                                }
                                CategoryModel? matched;
                                for (final cat in catProvider.categories) {
                                  if (result.predictedCategory == cat.name ||
                                      cat.name.contains(result.predictedCategory) ||
                                      result.predictedCategory.contains(cat.name)) {
                                    matched = cat; break;
                                  }
                                }
                                if (matched != null) {
                                  setDialogState(() { selectedCategoryId = matched!.id; useAI = false; });
                                  if (context.mounted) {
                                    messenger.showSnackBar(SnackBar(
                                      content: Text('AI gợi ý "${matched.name}" (${(result.confidence * 100).toStringAsFixed(0)}%)')));
                                  }
                                } else {
                                  if (context.mounted) {
                                    messenger.showSnackBar(SnackBar(
                                      content: Text('AI gợi ý "${result.predictedCategory}" nhưng chưa có danh mục này. Hãy tạo danh mục trước.')));
                                  }
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  messenger.showSnackBar(SnackBar(
                                    content: Text('Lỗi AI: ${e.toString().replaceFirst("Exception: ", "")}')));
                                }
                              }
                            },
                            icon: const Icon(Icons.auto_awesome), label: const Text('Gợi ý AI'),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      TextField(
                        controller: dateController, readOnly: true,
                        decoration: const InputDecoration(labelText: 'Ngày giao dịch', prefixIcon: Icon(Icons.calendar_month_outlined)),
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: DateTime.tryParse(dateController.text) ?? DateTime(selectedYear, selectedMonth, 1),
                            firstDate: DateTime(2020), lastDate: DateTime(2035),
                          );
                          if (date != null) dateController.text = DateFormat('yyyy-MM-dd').format(date);
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        initialValue: useAI ? null : validSelectedCategoryId,
                        decoration: InputDecoration(
                          labelText: useAI ? 'Danh mục (AI tự chọn)' : 'Danh mục',
                          prefixIcon: Icon(useAI ? Icons.auto_awesome : Icons.category_outlined),
                          hintText: useAI ? 'Bỏ qua để AI tự phân loại' : null,
                        ),
                        items: [
                          if (transaction == null)
                            const DropdownMenuItem<int>(value: null, child: Text('Để AI tự phân loại')),
                          ...categories.map((cat) => DropdownMenuItem(
                            value: cat.id,
                            child: Text('${cat.name} - ${cat.type == "EXPENSE" ? "Chi" : "Thu"}'),
                          )),
                        ],
                        onChanged: (v) { setDialogState(() { selectedCategoryId = v; useAI = false; }); },
                      ),
                      if (categories.isEmpty) ...[
                        const SizedBox(height: 12),
                        const Text('Bạn cần tạo danh mục trước.', style: TextStyle(color: Colors.red)),
                      ],
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int?>(
                        initialValue: validSelectedBankAccountId,
                        decoration: const InputDecoration(labelText: 'Tài khoản (không bắt buộc)', prefixIcon: Icon(Icons.account_balance_outlined)),
                        items: [
                          const DropdownMenuItem<int?>(value: null, child: Text('Không chọn')),
                          ...bankAccounts.map((acc) => DropdownMenuItem(value: acc.id, child: Text('${acc.bankName} - ${acc.accountNumber}'))),
                        ],
                        onChanged: (v) => setDialogState(() => selectedBankAccountId = v),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: selectedCurrency,
                        decoration: const InputDecoration(labelText: 'Loại tiền', prefixIcon: Icon(Icons.attach_money)),
                        items: currencies.map((c) => DropdownMenuItem(value: c, child: Text('$c (${_currencySymbol(c)})'))).toList(),
                        onChanged: (v) => setDialogState(() => selectedCurrency = v ?? 'VND'),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Hủy')),
                ElevatedButton(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final amount = num.tryParse(amountController.text.trim().replaceAll('.', ''));
                    final description = descriptionController.text.trim();
                    final transactionDate = dateController.text.trim();

                    if (amount == null || amount <= 0) {
                      messenger.showSnackBar(const SnackBar(content: Text('Số tiền không hợp lệ'))); return;
                    }

                    final provider = context.read<TransactionProvider>();
                    final success = transaction == null
                        ? await provider.createTransaction(
                            amount: amount, description: description, transactionDate: transactionDate,
                            categoryId: selectedCategoryId, bankAccountId: selectedBankAccountId, currency: selectedCurrency,
                          )
                        : await provider.updateTransaction(
                            id: transaction.id, amount: amount, description: description, transactionDate: transactionDate,
                            categoryId: selectedCategoryId!, bankAccountId: selectedBankAccountId, currency: selectedCurrency,
                          );

                    if (!context.mounted) return;
                    if (success) {
                      if (dialogContext.mounted) Navigator.pop(dialogContext);
                      messenger.showSnackBar(SnackBar(
                        content: Text(transaction == null ? 'Thêm giao dịch thành công' : 'Cập nhật thành công')));

                      if (transaction != null && selectedCategoryId != null && selectedCategoryId != transaction.categoryId) {
                        final cat = context.read<CategoryProvider>().categories.where((c) => c.id == selectedCategoryId).firstOrNull;
                        if (cat != null) {
                          aiService.retrainClassifier(
                            description: descriptionController.text.trim(),
                            category: cat.name,
                            type: cat.type,
                          );
                        }
                      }
                    } else {
                      messenger.showSnackBar(SnackBar(content: Text(provider.errorMessage ?? 'Có lỗi')));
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
    final provider = context.read<TransactionProvider>();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa giao dịch'),
        content: Text('Xóa "${transaction.description ?? transaction.categoryName}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Xóa')),
        ],
      ),
    );
    if (confirm != true) return;
    final success = await provider.deleteTransaction(transaction.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(success ? 'Xóa thành công' : provider.errorMessage ?? 'Xóa thất bại'),
      action: success ? SnackBarAction(label: 'Hoàn tác', onPressed: () {}) : null,
    ));
  }

  Future<void> confirmBulkDelete() async {
    if (_selectedIds.isEmpty) return;
    final provider = context.read<TransactionProvider>();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa nhiều giao dịch'),
        content: Text('Xóa ${_selectedIds.length} giao dịch đã chọn?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Xóa tất cả')),
        ],
      ),
    );
    if (confirm != true) return;
    final success = await provider.deleteTransactions(_selectedIds.toList());
    if (!mounted) return;
    setState(() {
      _selectionMode = false;
      _selectedIds.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(success ? 'Xóa ${_selectedIds.length} giao dịch thành công' : provider.errorMessage ?? 'Xóa thất bại'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    provider.searchQuery = searchController.text.toLowerCase().trim();
    provider.applyFilters();
    final filtered = provider.transactions;
    final allMonth = provider.allTransactions.where((t) {
      final d = DateTime.tryParse(t.transactionDate);
      return d != null && d.year == selectedYear && d.month == selectedMonth;
    }).toList();

    final totalExpense = allMonth.where((t) => t.type == 'EXPENSE').fold<num>(0, (s, t) => s + t.amount);
    final totalIncome = allMonth.where((t) => t.type == 'INCOME').fold<num>(0, (s, t) => s + t.amount);
    final balance = totalIncome - totalExpense;

    return Scaffold(
      appBar: AppBar(
        title: Text(_selectionMode ? 'Đã chọn ${_selectedIds.length}' : 'Giao dịch'),
        actions: [
          if (_selectionMode)
            IconButton(onPressed: () => setState(() { _selectionMode = false; _selectedIds.clear(); }), icon: const Icon(Icons.close))
          else ...[
            IconButton(
              icon: const Icon(Icons.checklist),
              tooltip: 'Chọn nhiều',
              onPressed: () => setState(() => _selectionMode = true),
            ),
            IconButton(onPressed: refreshTransactions, icon: const Icon(Icons.refresh)),
          ],
        ],
      ),
      floatingActionButton: _selectionMode
          ? FloatingActionButton.extended(
              onPressed: confirmBulkDelete,
              icon: const Icon(Icons.delete_sweep),
              label: Text('Xóa (${_selectedIds.length})'),
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            )
          : AddButton(onPressed: () => showTransactionDialog(), label: 'Thêm'),
      body: RefreshIndicator(
        onRefresh: refreshTransactions,
        child: ListView(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          children: [
            _buildPeriodCard(),
            const SizedBox(height: 12),
            _buildSummaryCard(totalIncome, totalExpense, balance),
            const SizedBox(height: 12),
            _buildSearchFilterCard(provider),
            const SizedBox(height: 12),
            if (provider.isLoading)
              const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
            else if (provider.errorMessage != null)
              Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(provider.errorMessage!, style: const TextStyle(color: Colors.red))))
            else if (filtered.isEmpty)
              const Card(child: Padding(padding: EdgeInsets.all(18), child: Text('Không tìm thấy giao dịch')))
            else
              ...filtered.map((t) => _buildTransactionCard(t)),
            if (provider.isLoadingMore)
              const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
            if (!provider.hasMore && filtered.isNotEmpty)
              Padding(padding: const EdgeInsets.all(16), child: Center(child: Text('Đã hiển thị tất cả', style: TextStyle(color: Colors.grey[600])))),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(num totalIncome, num totalExpense, num balance) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 420) {
              return Row(
                children: [
                  Expanded(child: _summaryItem(Icons.arrow_upward, 'Thu nhập', totalIncome, AppColors.success)),
                  Container(width: 1, height: 40, color: Colors.grey.withValues(alpha: 0.3)),
                  Expanded(child: _summaryItem(Icons.arrow_downward, 'Chi tiêu', totalExpense, AppColors.error)),
                  Container(width: 1, height: 40, color: Colors.grey.withValues(alpha: 0.3)),
                  Expanded(child: _summaryItem(Icons.account_balance_wallet, 'Còn lại', balance, balance >= 0 ? AppColors.success : AppColors.error)),
                ],
              );
            }
            return Column(
              children: [
                Row(children: [
                  Expanded(child: _summaryItem(Icons.arrow_upward, 'Thu nhập', totalIncome, AppColors.success)),
                  Container(width: 1, height: 40, color: Colors.grey.withValues(alpha: 0.3)),
                  Expanded(child: _summaryItem(Icons.arrow_downward, 'Chi tiêu', totalExpense, AppColors.error)),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: _summaryItem(Icons.account_balance_wallet, 'Còn lại', balance, balance >= 0 ? AppColors.success : AppColors.error)),
                ]),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _summaryItem(IconData icon, String label, num amount, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        Text(currencyFormat.format(amount), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color)),
      ],
    );
  }

  Widget _buildPeriodCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 500;
            final info = Row(
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.calendar_month, color: AppColors.accent),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Kỳ giao dịch', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: 4),
                    Text('Tháng $selectedMonth/$selectedYear', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                )),
              ],
            );
            final button = ElevatedButton.icon(onPressed: showMonthYearPicker, icon: const Icon(Icons.tune), label: const Text('Đổi tháng'));
            if (isWide) {
              return Row(children: [Expanded(child: info), button]);
            }
            return Column(children: [info, const SizedBox(height: 12), button]);
          },
        ),
      ),
    );
  }

  Widget _buildSearchFilterCard(TransactionProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search), labelText: 'Tìm kiếm', hintText: 'Tên, danh mục, số tiền...',
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _filterChip('Tất cả', null, provider.filterType),
                  _filterChip('Chi tiêu', 'EXPENSE', provider.filterType),
                  _filterChip('Thu nhập', 'INCOME', provider.filterType),
                  const SizedBox(width: 8),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.sort),
                    tooltip: 'Sắp xếp',
                    onSelected: (v) => provider.sortByField(v),
                    itemBuilder: (_) => [
                      CheckedPopupMenuItem(value: 'date', checked: provider.sortBy == 'date',
                          child: Text('Ngày ${provider.sortBy == 'date' && !provider.sortAscending ? '(mới nhất)' : '(cũ nhất)'}')),
                      CheckedPopupMenuItem(value: 'amount', checked: provider.sortBy == 'amount',
                          child: Text('Số tiền ${provider.sortBy == 'amount' && provider.sortAscending ? '(tăng)' : '(giảm)'}')),
                      CheckedPopupMenuItem(value: 'category', checked: provider.sortBy == 'category',
                          child: Text('Danh mục (A-Z)')),
                    ],
                  ),
                  if (provider.categories.isNotEmpty)
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.filter_list),
                      tooltip: 'Lọc danh mục',
                      onSelected: (v) => provider.filterByCategory(v == 'all' ? null : v),
                      itemBuilder: (_) => [
                        CheckedPopupMenuItem(value: 'all', checked: provider.filterCategory == null, child: const Text('Tất cả danh mục')),
                        ...provider.categories.map((c) => CheckedPopupMenuItem(value: c, checked: provider.filterCategory == c, child: Text(c))),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('${provider.transactions.length} giao dịch', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, String? value, String? current) {
    final selected = current == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) {
          final p = context.read<TransactionProvider>();
          p.filterType = value;
          p.applyFilters();
          setState(() {});
        },
      ),
    );
  }

  Widget _buildTransactionCard(TransactionModel transaction) {
    final isExpense = transaction.type == 'EXPENSE';
    final color = isExpense ? AppColors.error : AppColors.success;
    final title = transaction.description?.isNotEmpty == true ? transaction.description! : transaction.categoryName;
    final isSelected = _selectedIds.contains(transaction.id);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  if (_selectionMode)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: GestureDetector(
                        onTap: () => setState(() {
                          if (isSelected) { _selectedIds.remove(transaction.id); } else { _selectedIds.add(transaction.id); }
                        }),
                        child: Icon(
                          isSelected ? Icons.check_box : Icons.check_box_outline_blank,
                          color: isSelected ? AppColors.accent : Colors.grey,
                        ),
                      ),
                    ),
                  CircleAvatar(
                    backgroundColor: color.withValues(alpha: 0.12),
                    child: Icon(isExpense ? Icons.arrow_downward : Icons.arrow_upward, color: color),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('${transaction.categoryName}${transaction.bankAccountName != null ? ' • ${transaction.bankAccountName}' : ''} • ${transaction.transactionDate}',
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    flex: 2,
                    child: Text(currencyFormat.format(transaction.amount),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.bold, color: color)),
                    ),
                ],
              ),
              if (!_selectionMode) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  alignment: WrapAlignment.end,
                  children: [
                    TextButton.icon(onPressed: () => showTransactionDialog(transaction: transaction),
                        icon: const Icon(Icons.edit_outlined), label: const Text('Sửa'), style: TextButton.styleFrom(foregroundColor: Colors.blue)),
                    TextButton.icon(onPressed: () => confirmDelete(transaction),
                        icon: const Icon(Icons.delete_outline), label: const Text('Xóa'), style: TextButton.styleFrom(foregroundColor: Colors.red)),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _currencySymbol(String c) {
    switch (c) { case 'USD': return '\$'; case 'EUR': return '€'; case 'GBP': return '£';
      case 'JPY': return '¥'; case 'KRW': return '₩'; case 'CNY': return '¥';
      case 'SGD': return 'S\$'; case 'THB': return '฿'; case 'AUD': return 'A\$'; default: return '₫';
    }
  }
}
