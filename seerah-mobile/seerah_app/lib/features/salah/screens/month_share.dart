import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

/// Shares a drawn page as an image, or as a one-page PDF of that same image
/// so every language and theme stays intact.
Future<void> shareMonthCapture(Uint8List png, {required bool asPdf}) async {
  final dir = await getTemporaryDirectory();
  final stamp = DateTime.now().millisecondsSinceEpoch;
  if (!asPdf) {
    final file = File('${dir.path}/prayer-month-$stamp.png');
    await file.writeAsBytes(png, flush: true);
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
    return;
  }
  final bytes = await monthPdfBytes(png);
  final file = File('${dir.path}/prayer-month-$stamp.pdf');
  await file.writeAsBytes(bytes, flush: true);
  await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
}

/// A one-page PDF holding [png], on a portrait or landscape A4 to match it.
Future<Uint8List> monthPdfBytes(Uint8List png) async {
  final codec = await ui.instantiateImageCodec(png);
  final frame = await codec.getNextFrame();
  final portrait = frame.image.height >= frame.image.width;
  frame.image.dispose();
  codec.dispose();
  final doc = pw.Document();
  final image = pw.MemoryImage(png);
  doc.addPage(
    pw.Page(
      pageFormat: portrait ? PdfPageFormat.a4 : PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.all(18),
      build: (context) =>
          pw.Center(child: pw.Image(image, fit: pw.BoxFit.contain)),
    ),
  );
  return doc.save();
}
