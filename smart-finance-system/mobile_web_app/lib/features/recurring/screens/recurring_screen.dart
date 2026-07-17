import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../shared/themes/app_theme.dart';
import '../../../shared/widgets/add_button.dart';
import '../../categories/providers/category_provider.dart';
import '../providers/recurring_provider.dart';

class RecurringScreen extends StatefulWidget {
  const RecurringScreen({super.key});

  @override
  State<RecurringScreen> createState() => _RecurringScreenState();
}

class _RecurringScreenState extends State<RecurringScreen> {
  final currencyFormat = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: '₫',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    final provider = context.read<RecurringProvider>();
    final categoryProvider = context.read<CategoryProvider>();
    Future.microtask(() async {
      await categoryProvider.loadCategories();
      await provider.load();
    });
  }

  String _frequencyLabel(String freq) {
    switch (freq) {
      case 'DAILY':
        return 'Hàng ngày';
      case 'WEEKLY':
        return 'Hàng tuần';
      case 'MONTHLY':
        return 'Hàng tháng';
      case 'YEARLY':
        return 'Hàng năm';
      default:
        return freq;
    }
  }

  Future<void> _showCreateDialog({
    int? editId,
    String? editDescription,
    String? editFrequency,
    String? editNextDate,
    String? editEndDate,
    int? editCategoryId,
    num? editAmount,
  }) async {
    final amountController = TextEditingController(text: editAmount?.toString() ?? '');
    final descriptionController = TextEditingController(text: editDescription ?? '');
    String selectedFrequency = editFrequency ?? 'MONTHLY';
    DateTime selectedNextDate = editNextDate != null ? DateTime.parse(editNextDate) : DateTime.now().add(const Duration(days: 1));
    DateTime? selectedEndDate = editEndDate != null ? DateTime.parse(editEndDate) : null;
    int? selectedCategoryId = editCategoryId;
    final isEditing = editId != null;

    final categories = context.read<CategoryProvider>().categories;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(isEditing ? 'Sửa giao dịch định kỳ' : 'Thêm giao dịch định kỳ'),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Số tiền',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Mô tả',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedFrequency,
                    decoration: const InputDecoration(
                      labelText: 'Tần suất',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'DAILY', child: Text('Hàng ngày')),
                      DropdownMenuItem(value: 'WEEKLY', child: Text('Hàng tuần')),
                      DropdownMenuItem(value: 'MONTHLY', child: Text('Hàng tháng')),
                      DropdownMenuItem(value: 'YEARLY', child: Text('Hàng năm')),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        setDialogState(() => selectedFrequency = v);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: selectedCategoryId,
                    decoration: const InputDecoration(
                      labelText: 'Danh mục',
                      border: OutlineInputBorder(),
                    ),
                    items: categories
                        .map((c) => DropdownMenuItem(
                              value: c.id,
                              child: Text(c.name),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setDialogState(() => selectedCategoryId = v);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    title: const Text('Ngày bắt đầu'),
                    subtitle: Text(
                      DateFormat('dd/MM/yyyy').format(selectedNextDate),
                    ),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: selectedNextDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        setDialogState(() => selectedNextDate = date);
                      }
                    },
                  ),
                  ListTile(
                    title: const Text('Ngày kết thúc (không bắt buộc)'),
                    subtitle: Text(
                      selectedEndDate != null
                          ? DateFormat('dd/MM/yyyy').format(selectedEndDate!)
                          : 'Không có',
                    ),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: selectedEndDate ?? selectedNextDate,
                        firstDate: selectedNextDate,
                        lastDate:
                            selectedNextDate.add(const Duration(days: 365 * 5)),
                      );
                      if (date != null) {
                        setDialogState(() => selectedEndDate = date);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (amountController.text.isEmpty || selectedCategoryId == null) {
                  return;
                }

                final provider = context.read<RecurringProvider>();
                if (isEditing) {
                  await provider.update(
                     id: editId,
                    amount: num.tryParse(amountController.text.replaceAll('.', '')) ?? 0,
                    description: descriptionController.text.trim(),
                    frequency: selectedFrequency,
                    nextDate: selectedNextDate.toIso8601String().substring(0, 10),
                    endDate: selectedEndDate
                        ?.toIso8601String()
                        .substring(0, 10),
                    categoryId: selectedCategoryId!,
                  );
                } else {
                  await provider.create(
                    amount: num.tryParse(amountController.text.replaceAll('.', '')) ?? 0,
                    description: descriptionController.text.trim(),
                    frequency: selectedFrequency,
                    nextDate: selectedNextDate.toIso8601String().substring(0, 10),
                    endDate: selectedEndDate
                        ?.toIso8601String()
                        .substring(0, 10),
                    categoryId: selectedCategoryId!,
                  );
                }

                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(isEditing ? 'Cập nhật' : 'Thêm'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecurringProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Giao dịch định kỳ'),
        actions: [
          IconButton(
            tooltip: 'Xử lý ngay',
            onPressed: () async {
              final prov = context.read<RecurringProvider>();
              final messenger = ScaffoldMessenger.of(context);
              final count = await prov.processNow();
              if (context.mounted) {
                messenger.showSnackBar(
                  SnackBar(content: Text('Đã xử lý $count giao dịch định kỳ')),
                );
              }
            },
            icon: const Icon(Icons.play_arrow),
          ),
          IconButton(
            onPressed: () => provider.load(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: AddButton(onPressed: _showCreateDialog, label: 'Thêm'),
      body: RefreshIndicator(
        onRefresh: () => provider.load(),
        child: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : provider.errorMessage != null
                ? Center(child: Text(provider.errorMessage!))
                : provider.items.isEmpty
                    ? const Center(child: Text('Chưa có giao dịch định kỳ nào'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: provider.items.length,
                        itemBuilder: (context, index) {
                          final item = provider.items[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          item.categoryName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: item.isActive
                                                  ? Colors.green.withValues(
                                                      alpha: 0.1)
                                                  : Colors.grey
                                                      .withValues(alpha: 0.1),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              item.isActive
                                                  ? 'Đang chạy'
                                                  : 'Tạm dừng',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: item.isActive
                                                    ? Colors.green
                                                    : Colors.grey,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          IconButton(
                                            icon: Icon(
                                              item.isActive
                                                  ? Icons.pause_circle_outline
                                                  : Icons.play_circle_outline,
                                              size: 20,
                                            ),
                                            onPressed: () => provider
                                                .toggleActive(item.id),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  if (item.description != null &&
                                      item.description!.isNotEmpty)
                                    Text(item.description!),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${currencyFormat.format(item.amount)} - ${_frequencyLabel(item.frequency)}',
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Lần tới: ${item.nextDate}',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                  ...() {
                                    final next = DateTime.tryParse(item.nextDate);
                                    if (next == null) return <Widget>[];
                                    final previews = <String>[];
                                    var d = next;
                                    final deltas = {'DAILY': 1, 'WEEKLY': 7, 'MONTHLY': 31, 'YEARLY': 365};
                                    final step = deltas[item.frequency] ?? 31;
                                    for (int i = 0; i < 3; i++) {
                                      d = d.add(Duration(days: step));
                                      if (item.endDate != null && d.isAfter(DateTime.parse(item.endDate!))) break;
                                      previews.add(DateFormat('dd/MM').format(d));
                                    }
                                    if (previews.isNotEmpty) {
                                      return [
                                        const SizedBox(height: 4),
                                        Text(
                                          'Sắp tới: ${previews.join(' → ')}',
                                          style: TextStyle(color: Colors.grey[500], fontSize: 11),
                                        ),
                                      ];
                                    }
                                    return <Widget>[];
                                  }(),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    alignment: WrapAlignment.end,
                                    children: [
                                      TextButton.icon(
                                        onPressed: () => _showCreateDialog(
                                          editId: item.id,
                                          editAmount: item.amount,
                                          editDescription: item.description,
                                          editFrequency: item.frequency,
                                          editNextDate: item.nextDate,
                                          editEndDate: item.endDate,
                                          editCategoryId: item.categoryId,
                                        ),
                                        icon: const Icon(Icons.edit_outlined, size: 16),
                                        label: const Text('Sửa', style: TextStyle(fontSize: 12)),
                                        style: TextButton.styleFrom(foregroundColor: Colors.blue),
                                      ),
                                      TextButton.icon(
                                        onPressed: () async {
                                           final provider = context.read<RecurringProvider>();
                                           final confirm = await showDialog<bool>(
                                             context: context,
                                             builder: (ctx) => AlertDialog(
                                               title: const Text('Xóa'),
                                               content: Text('Xóa giao dịch định kỳ "${item.categoryName}"?'),
                                               actions: [
                                                 TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
                                                 ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Xóa')),
                                               ],
                                             ),
                                           );
                                           if (confirm == true) {
                                             provider.delete(item.id);
                                           }
                                        },
                                        icon: const Icon(Icons.delete_outline, size: 16),
                                        label: const Text('Xóa', style: TextStyle(fontSize: 12)),
                                        style: TextButton.styleFrom(foregroundColor: Colors.red),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}
