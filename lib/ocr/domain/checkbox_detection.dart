import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'ocr_geometry.dart';

typedef ScreenshotGeometry = ({
  Uint8List bytes,
  int width,
  int height,
  List<OcrBox> boxes,
});

ScreenshotGeometry inspectScreenshot(Uint8List bytes) {
  if (bytes.length < 8) throw const FormatException('Incomplete screenshot');
  final decoder = img.findDecoderForData(bytes);
  final info = decoder?.startDecode(bytes);
  if (info == null || info.width * info.height > 32_000_000) {
    throw const FormatException('Unsupported screenshot');
  }
  final original = decoder?.decodeFrame(0);
  if (original == null) throw const FormatException('Invalid screenshot');
  final oriented = img.bakeOrientation(original);
  final transformed = (original.exif.imageIfd.orientation ?? 1) != 1;
  return (
    bytes: transformed ? img.encodePng(oriented, level: 1) : bytes,
    width: oriented.width,
    height: oriented.height,
    boxes: _checkboxes(oriented),
  );
}

List<OcrBox> _checkboxes(img.Image image) {
  final scale = math.max(1.0, image.width / 360);
  final width = (image.width * 0.18 / scale).floor();
  final height = (image.height / scale).floor();
  if (width < 12 || height < 12) return [];
  final mask = Uint8List(width * height);
  for (var y = 0; y < height; y++) {
    final sy = (y * scale).floor();
    final background = image
        .getPixel((image.width * 0.025).floor(), sy)
        .luminance;
    for (var x = 1; x < width; x++) {
      final pixel = image.getPixel((x * scale).floor(), sy);
      if ((background - pixel.luminance).abs() >= 38) mask[y * width + x] = 1;
    }
  }
  final found = <OcrBox>[];
  final stack = <int>[];
  for (var start = 0; start < mask.length; start++) {
    if (mask[start] == 0) continue;
    mask[start] = 0;
    stack.add(start);
    var left = width, right = 0, top = height, bottom = 0, area = 0;
    while (stack.isNotEmpty) {
      final p = stack.removeLast();
      final x = p % width, y = p ~/ width;
      left = math.min(left, x);
      right = math.max(right, x);
      top = math.min(top, y);
      bottom = math.max(bottom, y);
      area++;
      for (final neighbor in [
        if (x > 0) p - 1,
        if (x + 1 < width) p + 1,
        if (y > 0) p - width,
        if (y + 1 < height) p + width,
      ]) {
        if (mask[neighbor] == 0) continue;
        mask[neighbor] = 0;
        stack.add(neighbor);
      }
    }
    final side = right - left + 1;
    final tall = bottom - top + 1;
    final relativeWidth = side * scale / image.width;
    final relativeLeft = left * scale / image.width;
    if (relativeWidth < 0.032 ||
        relativeWidth > 0.095 ||
        relativeLeft < 0.028 ||
        relativeLeft > 0.13 ||
        tall < side * 0.79 ||
        tall > side * 1.24 ||
        top == 0 ||
        bottom + 1 == height ||
        right + 1 == width ||
        area < side * tall * 0.13) {
      continue;
    }
    // Both vertical sides must be present in the middle half, unlike text glyphs.
    final sy = ((top + tall * 0.5) * scale).floor();
    final sx = ((left + side * 0.5) * scale).floor();
    final mid = image.getPixel(sx, sy).luminance;
    final outside = image.getPixel((image.width * 0.025).floor(), sy).luminance;
    final l = image.getPixel(((left + 1) * scale).floor(), sy).luminance;
    final r = image.getPixel(((right - 1) * scale).floor(), sy).luminance;
    if ((outside - l).abs() < 30 || (outside - r).abs() < 30) continue;
    // An empty outline or a solid checkbox fill can both delimit a product row.
    if ((mid - outside).abs() > 25 &&
        (mid - l).abs() > 45 &&
        (mid - r).abs() > 45) {
      continue;
    }
    found.add((
      left: (left * scale).round(),
      top: (top * scale).round(),
      right: ((right + 1) * scale).round(),
      bottom: ((bottom + 1) * scale).round(),
    ));
  }
  if (found.length < 2) return found;
  final clusters =
      found
          .map(
            (box) => found
                .where(
                  (other) =>
                      (other.left - box.left).abs() <= image.width * .012 &&
                      (boxWidth(other) - boxWidth(box)).abs() <=
                          image.width * .016,
                )
                .toList(),
          )
          .toList()
        ..sort((a, b) => b.length.compareTo(a.length));
  return clusters.first..sort((a, b) => a.top.compareTo(b.top));
}
