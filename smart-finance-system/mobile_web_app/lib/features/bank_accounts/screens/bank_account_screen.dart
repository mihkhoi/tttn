import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../shared/themes/app_theme.dart';
import '../../../shared/widgets/add_button.dart';
import '../../bank_integration/screens/bank_integration_screen.dart';
import '../models/bank_account_model.dart';
import '../providers/bank_account_provider.dart';

class BankAccountScreen extends StatefulWidget {
  const BankAccountScreen({super.key});

  @override
  State<BankAccountScreen> createState() => _BankAccountScreenState();
}

class _BankAccountScreenState extends State<BankAccountScreen> {
  final currencyFormat = NumberFormat.currency(
    locale: 'vi_VN', symbol: '₫', decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    final provider = context.read<BankAccountProvider>();
    Future.microtask(() => provider.load());
  }

  Future<void> _showDialog({BankAccountModel? account}) async {
    final nameController = TextEditingController(text: account?.accountName ?? '');
    final numberController = TextEditingController(text: account?.accountNumber ?? '');
    final bankController = TextEditingController(text: account?.bankName ?? '');
    final balanceController = TextEditingController(
      text: account != null ? account.balance.toString() : '',
    );
    bool isDefault = account?.isDefault ?? false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(account == null ? 'Thêm tài khoản' : 'Sửa tài khoản'),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Tên tài khoản',
                      hintText: 'VD: Ví Momo, ATM Vietcombank',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: numberController,
                    decoration: const InputDecoration(
                      labelText: 'Số tài khoản',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: bankController,
                    decoration: const InputDecoration(
                      labelText: 'Ngân hàng',
                      hintText: 'VD: Vietcombank, Techcombank',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: balanceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Số dư',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  CheckboxListTile(
                    title: const Text('Tài khoản mặc định'),
                    value: isDefault,
                    onChanged: (v) => setDialogState(() => isDefault = v ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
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
                final provider = context.read<BankAccountProvider>();

                if (account == null) {
                  await provider.create(
                    accountName: nameController.text.trim(),
                    accountNumber: numberController.text.trim().isEmpty
                        ? null
                        : numberController.text.trim(),
                    bankName: bankController.text.trim().isEmpty
                        ? null
                        : bankController.text.trim(),
                    balance: num.tryParse(balanceController.text.replaceAll('.', '')) ?? 0,
                    isDefault: isDefault,
                  );
                } else {
                  await provider.update(
                    id: account.id,
                    accountName: nameController.text.trim(),
                    accountNumber: numberController.text.trim().isEmpty
                        ? null
                        : numberController.text.trim(),
                    bankName: bankController.text.trim().isEmpty
                        ? null
                        : bankController.text.trim(),
                    balance: num.tryParse(balanceController.text.replaceAll('.', '')) ?? 0,
                    isDefault: isDefault,
                  );
                }

                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Lưu'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BankAccountProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tài khoản ngân hàng'),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BankIntegrationScreen())),
            icon: const Icon(Icons.link),
            tooltip: 'Tích hợp ngân hàng',
          ),
          IconButton(
            onPressed: () => provider.load(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: AddButton(onPressed: () => _showDialog(), label: 'Thêm'),
      body: RefreshIndicator(
        onRefresh: () => provider.load(),
        child: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : provider.errorMessage != null
                ? Center(child: Text(provider.errorMessage!))
                : provider.accounts.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.account_balance, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text('Chưa có tài khoản nào',
                                style: TextStyle(color: Colors.grey, fontSize: 16)),
                            SizedBox(height: 8),
                            Text('Thêm tài khoản ngân hàng để theo dõi chi tiêu',
                                style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: provider.accounts.length,
                        itemBuilder: (context, index) {
                          final account = provider.accounts[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onLongPress: () => _showDialog(account: account),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 48,
                                          height: 48,
                                          decoration: BoxDecoration(
                                            color: AppColors.primary.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: const Icon(Icons.account_balance,
                                              color: AppColors.primary),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Text(
                                                    account.accountName,
                                                    style: const TextStyle(
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                  if (account.isDefault)
                                                    Container(
                                                      margin: const EdgeInsets.only(left: 8),
                                                      padding: const EdgeInsets.symmetric(
                                                          horizontal: 6, vertical: 2),
                                                      decoration: BoxDecoration(
                                                        color: Colors.blue.withValues(alpha: 0.1),
                                                        borderRadius: BorderRadius.circular(6),
                                                      ),
                                                      child: const Text(
                                                        'Mặc định',
                                                        style: TextStyle(
                                                          fontSize: 10,
                                                          color: Colors.blue,
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                              if (account.bankName != null)
                                                Text(
                                                  account.bankName!,
                                                  style: TextStyle(
                                                    color: AppColors.textSecondary,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline,
                                              color: Colors.red, size: 20),
                                          onPressed: () {
                                            showDialog(
                                              context: context,
                                              builder: (ctx) => AlertDialog(
                                                title: const Text('Xoá tài khoản?'),
                                                content: Text(
                                                    'Xoá "${account.accountName}"?'),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () => Navigator.pop(ctx),
                                                    child: const Text('Hủy'),
                                                  ),
                                                  ElevatedButton(
                                                    onPressed: () {
                                                      provider.delete(account.id);
                                                      Navigator.pop(ctx);
                                                    },
                                                    style: ElevatedButton.styleFrom(
                                                        backgroundColor: Colors.red),
                                                    child: const Text('Xoá',
                                                        style: TextStyle(
                                                            color: Colors.white)),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      currencyFormat.format(account.balance),
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    if (account.accountNumber != null)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Text(
                                          account.accountNumber!,
                                          style: TextStyle(
                                            color: AppColors.textDisabled,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}
