import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category_model.dart';
import '../providers/category_provider.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<CategoryProvider>().loadCategories();
    });
  }

  Future<void> showCategoryDialog({CategoryModel? category}) async {
    final nameController = TextEditingController(text: category?.name ?? '');
    String selectedType = category?.type ?? 'EXPENSE';

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(category == null ? 'Thêm danh mục' : 'Sửa danh mục'),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Tên danh mục',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: selectedType,
                      decoration: const InputDecoration(
                        labelText: 'Loại',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'EXPENSE',
                          child: Text('Chi tiêu'),
                        ),
                        DropdownMenuItem(
                          value: 'INCOME',
                          child: Text('Thu nhập'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;

                        setDialogState(() {
                          selectedType = value;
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
                  onPressed: () async {
                    final name = nameController.text.trim();

                    if (name.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Tên danh mục không được để trống'),
                        ),
                      );
                      return;
                    }

                    final provider = context.read<CategoryProvider>();

                    final success = category == null
                        ? await provider.createCategory(
                            name: name,
                            type: selectedType,
                          )
                        : await provider.updateCategory(
                            id: category.id,
                            name: name,
                            type: selectedType,
                          );

                    if (!mounted) return;

                    if (success) {
                      Navigator.pop(dialogContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            category == null
                                ? 'Thêm danh mục thành công'
                                : 'Cập nhật danh mục thành công',
                          ),
                        ),
                      );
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

    nameController.dispose();
  }

  Future<void> confirmDelete(CategoryModel category) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Xóa danh mục'),
          content: Text('Bạn có chắc muốn xóa "${category.name}" không?'),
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

    final provider = context.read<CategoryProvider>();
    final success = await provider.deleteCategory(category.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Xóa danh mục thành công'
              : provider.errorMessage ?? 'Xóa thất bại',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CategoryProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý danh mục')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showCategoryDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Thêm'),
      ),
      body: RefreshIndicator(
        onRefresh: provider.loadCategories,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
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
            else if (provider.categories.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Chưa có danh mục nào'),
                ),
              )
            else
              ...provider.categories.map((category) {
                final isExpense = category.type == 'EXPENSE';

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Icon(
                        isExpense ? Icons.arrow_downward : Icons.arrow_upward,
                      ),
                    ),
                    title: Text(category.name),
                    subtitle: Text(isExpense ? 'Chi tiêu' : 'Thu nhập'),
                    trailing: Wrap(
                      spacing: 8,
                      children: [
                        IconButton(
                          onPressed: () =>
                              showCategoryDialog(category: category),
                          icon: const Icon(Icons.edit),
                        ),
                        IconButton(
                          onPressed: () => confirmDelete(category),
                          icon: const Icon(Icons.delete),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
