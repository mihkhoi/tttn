import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';

Future<String?> downloadBackupFile(String jsonStr, String filename) async {
  final bytes = Uint8List.fromList(utf8.encode(jsonStr));
  return await FilePicker.platform.saveFile(
    dialogTitle: 'Chọn nơi lưu file sao lưu',
    fileName: filename,
    bytes: bytes,
  );
}
