import 'dart:math' as math;

import '../../classification/shopping_lexicon.dart';
import 'ocr_geometry.dart';

const minimumOcrConfidence = 60.0;

List<OcrBox> amazonRegions(List<OcrBox> boxes, int width, int height) {
  if (boxes.isEmpty) return [];
  final side = boxWidth(boxes.first);
  final left =
      boxes.map((box) => box.right).reduce(math.min) + (side * .2).round();
  final top = math.max(0, boxes.first.top - side);
  final bottom = math.min(height, boxes.last.bottom + side);
  final tile = math.max(1600, side * 12);
  final overlap = math.max(200, side * 3);
  return [
    for (var y = top; y < bottom; y += tile - overlap)
      (left: left, top: y, right: width, bottom: math.min(y + tile, bottom)),
  ];
}

OcrBox amazonRowRegion(OcrBox box, int width, int height) {
  final side = boxHeight(box);
  return (
    left: box.right + (boxWidth(box) * .2).round(),
    top: math.max(0, box.top - (side * .2).round()),
    right: width,
    bottom: math.min(height, box.bottom + (side * .25).round()),
  );
}

typedef AmazonRow = ({String text, double confidence});

List<AmazonRow?> matchAmazonRows(List<OcrBox> boxes, List<OcrLine> lines) {
  final ordered =
      lines
          .where((line) => RegExp(r'\p{L}', unicode: true).hasMatch(line.text))
          .toList()
        ..sort((a, b) => b.confidence.compareTo(a.confidence));
  final unique = <OcrLine>[];
  for (final line in ordered) {
    if (!unique.any((previous) => _samePosition(line.box, previous.box))) {
      unique.add(line);
    }
  }
  unique.sort((a, b) => a.box.top.compareTo(b.box.top));

  return [
    for (final (index, box) in boxes.indexed)
      _match(box, index + 1 == boxes.length ? null : boxes[index + 1], unique),
  ];
}

bool _samePosition(OcrBox a, OcrBox b) {
  final width = math.min(a.right, b.right) - math.max(a.left, b.left);
  final height = math.min(a.bottom, b.bottom) - math.max(a.top, b.top);
  return width >= math.min(boxWidth(a), boxWidth(b)) * .65 &&
      height >= math.min(boxHeight(a), boxHeight(b)) * .65;
}

AmazonRow? _match(OcrBox box, OcrBox? next, List<OcrLine> lines) {
  final side = boxHeight(box);
  final left = box.right + boxWidth(box) * .15;
  final right = box.right + boxWidth(box) * 2.4;
  final candidates =
      lines
          .where(
            (line) =>
                line.box.left >= left &&
                line.box.left <= right &&
                (centerY(line.box) - centerY(box)).abs() <= side * .56,
          )
          .toList()
        ..sort(
          (a, b) => (centerY(a.box) - centerY(box)).abs().compareTo(
            (centerY(b.box) - centerY(box)).abs(),
          ),
        );
  if (candidates.isEmpty) return null;
  final main = candidates.first;
  final continuation = lines
      .where(
        (line) =>
            (line.box.left - main.box.left).abs() <= boxWidth(box) * .35 &&
            centerY(line.box) > centerY(box) + side * .56 &&
            line.box.top <= main.box.bottom + side * .30 &&
            (next == null ||
                centerY(line.box) < centerY(next) - boxHeight(next) * .58),
      )
      .take(1);
  return (
    text: [
      main.text,
      ...continuation.map((line) => line.text),
    ].map((s) => s.trim()).join(' '),
    confidence: continuation.fold(
      main.confidence,
      (value, line) => math.min(value, line.confidence),
    ),
  );
}

AmazonRow? acceptRetriedRow(AmazonRow? first, AmazonRow? retry) {
  if (first != null && first.confidence >= minimumOcrConfidence) return first;
  if (retry == null) return null;
  if (first == null) {
    return retry.confidence >= minimumOcrConfidence ? retry : null;
  }
  return productKey(first.text) == productKey(retry.text) ? retry : null;
}
