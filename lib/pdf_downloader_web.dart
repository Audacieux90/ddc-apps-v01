// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:typed_data';

Future<void> downloadOrSharePdf(
  Uint8List bytes,
  String fileName,
  String reportTitle,
) async {
  final blob = html.Blob([bytes], 'application/pdf');
  final url = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.AnchorElement(href: url)
    ..setAttribute('download', fileName)
    ..style.display = 'none';
  html.document.body?.children.add(anchor);
  anchor.click();
  anchor.remove();
  // Tunda pencabutan blob URL agar Safari iOS sempat menyelesaikan unduhan
  Future.delayed(
    const Duration(seconds: 2),
    () => html.Url.revokeObjectUrl(url),
  );
}
