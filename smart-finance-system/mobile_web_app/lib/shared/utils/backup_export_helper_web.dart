import 'dart:html' as html;

Future<String?> downloadBackupFile(String jsonStr, String filename) async {
  final blob = html.Blob(<String>[jsonStr], 'application/json');
  final url = html.Url.createObjectUrl(blob);
  final anchor = html.AnchorElement()
    ..href = url
    ..download = filename
    ..style.display = 'none';
  html.document.body!.children.add(anchor);
  anchor.click();
  html.document.body!.children.remove(anchor);
  html.Url.revokeObjectUrl(url);
  return null;
}
