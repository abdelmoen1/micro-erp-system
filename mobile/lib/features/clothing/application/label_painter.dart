import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:barcode/barcode.dart';
import 'package:flutter/painting.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/money/fixed_point.dart';
import '../../sale/presentation/sale_widgets.dart' show shekel;

const _ink = Color(0xFF000000);
const _font = 'IBMPlexSansArabic';

/// One item to tag: its name (model, size and colour), price, barcode, and how many tags.
class LabelItem {
  const LabelItem({required this.name, required this.price, required this.barcode, this.copies = 1, this.regularPrice});

  final String name;
  final Money price;

  /// The price before a markdown, printed struck through beside [price].
  final Money? regularPrice;
  final String barcode;
  final int copies;

  LabelItem withCopies(int n) => LabelItem(name: name, price: price, barcode: barcode, copies: n, regularPrice: regularPrice);
}

/// The symbology for [code]: EAN-13 for a valid 13-digit code (what the shop's own codes are),
/// Code 128 for anything else a supplier printed.
Barcode symbologyFor(String code) {
  final ean = Barcode.ean13();
  return RegExp(r'^\d{13}$').hasMatch(code) && ean.isValid(code) ? ean : Barcode.code128();
}

/// Draws one tag [width] dots wide, black on white, right to left: the shop's name, the item, the
/// price, then the bars with their digits. The bars sit on whole dots so a thermal printer keeps
/// them sharp enough to scan. A dashed line at the bottom shows where to tear on a roll.
Future<ui.Image> paintLabel(LabelItem item, {required int width, String? storeName, bool tearLine = true}) async {
  final w = width.toDouble();
  final s = w / 384; // sized for a 58 mm roll, scaled for anything else
  final pad = 12 * s;
  final inner = w - pad * 2;

  TextPainter text(String value, double size, {FontWeight weight = FontWeight.w600, int lines = 1, TextDirection dir = TextDirection.rtl, TextDecoration? decoration}) =>
      TextPainter(
        text: TextSpan(
          text: value,
          style: TextStyle(fontFamily: _font, fontSize: size, fontWeight: weight, color: _ink, height: 1.25, decoration: decoration),
        ),
        textDirection: dir,
        maxLines: lines,
        ellipsis: '…',
        // Its own width, so it can be placed against the right edge or centred.
        textWidthBasis: TextWidthBasis.longestLine,
      )..layout(maxWidth: inner);

  final store = storeName == null || storeName.isEmpty ? null : text(storeName, 17 * s, weight: FontWeight.w500);
  final name = text(item.name, 25 * s, weight: FontWeight.w700, lines: 2);
  final price = text(shekel(item.price), 34 * s, weight: FontWeight.w700, dir: TextDirection.ltr);
  final regular = item.regularPrice == null
      ? null
      : text(shekel(item.regularPrice!), 20 * s, weight: FontWeight.w500, dir: TextDirection.ltr, decoration: TextDecoration.lineThrough);
  final digits = text(item.barcode, 18 * s, weight: FontWeight.w500, dir: TextDirection.ltr);

  // Bars on whole dots: find the narrowest bar (one module), then draw at an integer dot width each.
  final symbology = symbologyFor(item.barcode);
  final probe = symbology.make(item.barcode, width: 1000, height: 10).whereType<BarcodeBar>().toList();
  final module = probe.map((b) => b.width).reduce((a, b) => a < b ? a : b);
  final modules = (1000 / module).round();
  final dot = (inner / modules).floor().clamp(1, 6);
  final barsWidth = (modules * dot).toDouble();
  final barsHeight = 70 * s;

  final gap = 6 * s;
  var height = pad;
  height += (store?.height ?? 0) + (store == null ? 0 : 2 * s);
  height += name.height + gap + price.height + gap + barsHeight + 2 * s + digits.height + pad;
  if (tearLine) height += 6 * s;

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..drawColor(const Color(0xFFFFFFFF), BlendMode.src);
  var top = pad;
  void right(TextPainter p) {
    p.paint(canvas, Offset(w - pad - p.width, top));
    top += p.height;
  }

  if (store != null) {
    right(store);
    top += 2 * s;
  }
  right(name);
  top += gap;
  // Price on the start (right) side, the old price beside it.
  price.paint(canvas, Offset(w - pad - price.width, top));
  regular?.paint(canvas, Offset(w - pad - price.width - 10 * s - regular.width, top + (price.height - regular.height) / 2));
  top += price.height + gap;

  final left = ((w - barsWidth) / 2).floorToDouble();
  final paint = Paint()..color = _ink;
  for (final bar in symbology.make(item.barcode, width: barsWidth, height: barsHeight).whereType<BarcodeBar>()) {
    if (!bar.black) continue;
    canvas.drawRect(Rect.fromLTWH(left + bar.left.roundToDouble(), top, bar.width.roundToDouble(), barsHeight), paint);
  }
  top += barsHeight + 2 * s;
  digits.paint(canvas, Offset((w - digits.width) / 2, top));
  top += digits.height;

  if (tearLine) {
    final dash = Paint()
      ..color = _ink
      ..strokeWidth = 1.5 * s;
    final y = height - 3 * s;
    for (var x = 0.0; x < w; x += 12 * s) {
      canvas.drawLine(Offset(x, y), Offset(x + 6 * s, y), dash);
    }
  }

  return recorder.endRecording().toImage(width, height.ceil());
}

/// Every tag of [items] (each as many times as its copies), for a roll printer.
Future<List<ui.Image>> paintLabels(List<LabelItem> items, {required int width, String? storeName}) async {
  final cache = <String, ui.Image>{};
  final out = <ui.Image>[];
  for (final item in items) {
    final key = '${item.barcode}|${item.name}|${item.price.toApi()}';
    final image = cache[key] ??= await paintLabel(item, width: width, storeName: storeName);
    for (var i = 0; i < item.copies; i++) {
      out.add(image);
    }
  }
  return out;
}

/// An A4 sheet of stickers (3 × 8, the common 70 × 37 mm sheet) with every tag of [items], for
/// Android's print screen (a Wi-Fi or USB printer, or a PDF to print elsewhere).
Future<Uint8List> labelSheetPdf(List<LabelItem> items, {String? storeName}) async {
  const columns = 3;
  const rows = 8;
  final cellW = PdfPageFormat.a4.width / columns;
  final cellH = PdfPageFormat.a4.height / rows;

  final pngs = <String, Uint8List>{};
  final tags = <Uint8List>[];
  for (final item in items) {
    final key = '${item.barcode}|${item.name}|${item.price.toApi()}';
    var png = pngs[key];
    if (png == null) {
      final image = await paintLabel(item, width: 560, storeName: storeName, tearLine: false);
      png = (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
      pngs[key] = png;
    }
    for (var i = 0; i < item.copies; i++) {
      tags.add(png);
    }
  }

  final doc = pw.Document();
  for (var start = 0; start < tags.length; start += columns * rows) {
    final page = tags.sublist(start, (start + columns * rows).clamp(0, tags.length));
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Wrap(
          children: [
            for (final png in page)
              pw.Container(
                width: cellW,
                height: cellH,
                padding: const pw.EdgeInsets.all(6),
                alignment: pw.Alignment.center,
                child: pw.Image(pw.MemoryImage(png), fit: pw.BoxFit.contain),
              ),
          ],
        ),
      ),
    );
  }
  return doc.save();
}
