import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../../../shared/utils/backup_export_helper.dart';
import '../providers/backup_provider.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  Future<void> _exportData(BackupProvider provider) async {
    final data = await provider.exportData();
    if (data == null) return;
    if (!mounted) return;

    try {
      final jsonStr = const JsonEncoder.withIndent('  ').convert(data);
      final filename =
          'smart_finance_backup_${DateTime.now().toIso8601String().substring(0, 10)}.json';
      final path = await downloadBackupFile(jsonStr, filename);

      if (!mounted) return;
      if (path != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Sao lưu thành công! File đã lưu tại: $path'),
        ));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Lỗi: ${e.toString().replaceFirst("Exception: ", "")}'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sao lưu & Phục hồi')),
      body: Consumer<BackupProvider>(
        builder: (context, backup, _) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Icon(Icons.cloud_sync, size: 60, color: Colors.blue.shade300),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed:
                        backup.loading ? null : () => _exportData(backup),
                    icon: backup.loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.download),
                    label: const Text('Xuất dữ liệu (Sao lưu)'),
                    style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16)),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed:
                        backup.loading ? null : () => _importConfirm(backup),
                    icon: const Icon(Icons.upload),
                    label: const Text('Phục hồi dữ liệu'),
                    style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.all(16)),
                  ),
                ),
                if (backup.message != null) ...[
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: backup.success
                          ? Colors.green.shade50
                          : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(backup.success
                            ? Icons.check_circle
                            : Icons.error,
                            color: backup.success ? Colors.green : Colors.red),
                        const SizedBox(width: 12),
                        Expanded(child: Text(backup.message!)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _importConfirm(BackupProvider provider) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('Vui lòng chọn file JSON sao lưu...')),
    );

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (result == null) return;

      final file = result.files.single;
      if (file.bytes == null) {
        if (context.mounted) {
          messenger.showSnackBar(
            const SnackBar(content: Text('Không thể đọc file')),
          );
        }
        return;
      }

      final content = utf8.decode(file.bytes!);
      final data = jsonDecode(content) as Map<String, dynamic>;
      await provider.importData(data);
    } catch (e) {
      if (context.mounted) {
        messenger.showSnackBar(
          SnackBar(
              content: Text(
                  'Lỗi: ${e.toString().replaceFirst("Exception: ", "")}')),
        );
      }
    }
  }
}
