import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../shared/themes/app_theme.dart';
import '../providers/bank_connection_provider.dart';
import '../providers/sepay_provider.dart';

class BankIntegrationScreen extends StatefulWidget {
  const BankIntegrationScreen({super.key});

  @override
  State<BankIntegrationScreen> createState() => _BankIntegrationScreenState();
}

class _BankIntegrationScreenState extends State<BankIntegrationScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<BankConnectionProvider>().load();
        context.read<SePayProvider>().loadConfig();
      }
    });
  }

  final _banks = [
    {'code': 'VCB', 'name': 'Vietcombank'},
    {'code': 'TCB', 'name': 'Techcombank'},
    {'code': 'ACB', 'name': 'ACB'},
    {'code': 'MB', 'name': 'MB Bank'},
    {'code': 'VIB', 'name': 'VIB'},
    {'code': 'TPB', 'name': 'TPBank'},
  ];

  void _showSePayDialog() {
    final tokenCtrl = TextEditingController();
    final accountCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kết nối SePay'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Nhập API Token từ SePay để đồng bộ giao dịch ngân hàng thực tế.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: tokenCtrl,
                decoration: const InputDecoration(
                  labelText: 'API Token',
                  hintText: 'Paste API token từ my.sepay.vn',
                  prefixIcon: Icon(Icons.key),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: accountCtrl,
                decoration: const InputDecoration(
                  labelText: 'Số tài khoản (không bắt buộc)',
                  prefixIcon: Icon(Icons.pin),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () async {
              if (tokenCtrl.text.trim().isEmpty) return;
              final ok = await context.read<SePayProvider>().saveConfig(
                    tokenCtrl.text.trim(),
                    bankAccountNumber: accountCtrl.text.trim().isEmpty
                        ? null
                        : accountCtrl.text.trim(),
                  );
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              if (ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Kết nối SePay thành công!')),
                );
              }
            },
            child: const Text('Kết nối'),
          ),
        ],
      ),
    );
  }

  void _showConnectDialog() {
    String? selectedBank;
    final accountCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Kết nối ngân hàng (Demo)'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                      labelText: 'Chọn ngân hàng',
                      prefixIcon: Icon(Icons.account_balance)),
                  items: _banks.map<DropdownMenuItem<String>>((b) =>
                      DropdownMenuItem<String>(
                          value: b['code'] as String,
                          child: Text(b['name'] as String))).toList(),
                  onChanged: (v) => setDialogState(() => selectedBank = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: accountCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Số tài khoản',
                      prefixIcon: Icon(Icons.pin)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Hủy')),
            ElevatedButton(
              onPressed: () async {
                if (selectedBank == null || accountCtrl.text.isEmpty) return;
                final bank = _banks.firstWhere(
                    (b) => b['code'] == selectedBank) as Map<String, dynamic>;
                await context.read<BankConnectionProvider>().create({
                  'bankCode': selectedBank,
                  'bankName': bank['name'],
                  'accountNumber': accountCtrl.text,
                  'accountName': accountCtrl.text,
                });
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Kết nối ngân hàng thành công')),
                );
              },
              child: const Text('Kết nối'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSePaySection(SePayProvider sep) {
    return Card(
      margin: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: sep.apiToken != null ? Colors.green.shade200 : AppColors.outline,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.api, color: AppColors.accent),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'SePay - API Ngân hàng thực tế',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (sep.apiToken == null) ...[
              const Text(
                'Kết nối SePay để đồng bộ giao dịch thực tế từ tài khoản ngân hàng của bạn.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _showSePayDialog,
                  icon: const Icon(Icons.link),
                  label: const Text('Kết nối SePay'),
                ),
              ),
            ] else ...[
              Row(
                children: [
                  Icon(Icons.check_circle, size: 16, color: Colors.green.shade600),
                  const SizedBox(width: 6),
                  const Text('Đã kết nối',
                      style: TextStyle(color: Colors.green, fontSize: 13)),
                ],
              ),
              if (sep.bankAccountNumber != null && sep.bankAccountNumber!.isNotEmpty)
                Text('TK: ${sep.bankAccountNumber}',
                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: sep.loading
                          ? null
                          : () => sep.syncTransactions(),
                      icon: sep.loading
                          ? const SizedBox(
                              width: 16, height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.sync, size: 18),
                      label: const Text('Đồng bộ giao dịch', style: TextStyle(fontSize: 13)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => sep.deleteConfig(),
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    tooltip: 'Ngắt kết nối',
                  ),
                ],
              ),
              if (sep.lastSyncMessage != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, size: 16, color: Colors.green.shade600),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(sep.lastSyncMessage!,
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tích hợp ngân hàng'),
        actions: [
          Consumer<SePayProvider>(
            builder: (_, sep, __) =>
                sep.apiToken == null ? const SizedBox() : const SizedBox(),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showConnectDialog,
            tooltip: 'Kết nối ngân hàng (Demo)',
          ),
        ],
      ),
      body: Consumer2<BankConnectionProvider, SePayProvider>(
        builder: (context, bc, sep, _) {
          return ListView(
            children: [
              _buildSePaySection(sep),
              if (sep.error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error, color: Colors.red, size: 18),
                        const SizedBox(width: 8),
                        Expanded(child: Text(sep.error!,
                            style: const TextStyle(fontSize: 12, color: Colors.red))),
                      ],
                    ),
                  ),
                ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text('Kết nối ngân hàng (Demo)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              ),
              if (bc.loading)
                const Center(child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ))
              else if (bc.error != null)
                Center(child: Text('Lỗi: ${bc.error}'))
              else if (bc.connections.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Icon(Icons.account_balance,
                            size: 48, color: Colors.grey.shade300),
                        const SizedBox(height: 8),
                        const Text('Chưa kết nối ngân hàng demo nào'),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _showConnectDialog,
                          icon: const Icon(Icons.add),
                          label: const Text('Kết nối ngân hàng'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...bc.connections.map((c) => Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Icon(Icons.account_balance,
                              color: Colors.blue.shade700),
                        ),
                        title: Text(c.bankName),
                        subtitle: Text(
                          '${c.accountNumber}\n${c.lastSync != null ? "Đồng bộ: ${c.lastSync}" : "Chưa đồng bộ"}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.sync, color: Colors.green),
                              onPressed: () async {
                                final msg = await bc.sync(c.id);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(msg)));
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.red),
                              onPressed: () => bc.delete(c.id),
                            ),
                          ],
                        ),
                      ),
                    )),
            ],
          );
        },
      ),
    );
  }
}
