import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:image_picker/image_picker.dart';

import '../../classification/shopping_lexicon.dart';
import '../domain/amazon_rows.dart';
import '../domain/checkbox_detection.dart';
import '../domain/ocr_geometry.dart';
import '../domain/plain_list_rows.dart';
import '../domain/screenshot_overlap.dart';
import '../platform/android_local_ocr.dart';

typedef ScreenshotRead = ({List<String?> rows, Set<ImportIssueKind> issues});

class AmazonImportService {
  AmazonImportService(
    this._lexicon, {
    Future<ScreenshotRead> Function(Uint8List)? scan,
  }) : _scan = scan ?? scanShoppingScreenshot;

  final Future<ShoppingLexicon> _lexicon;
  final Future<ScreenshotRead> Function(Uint8List) _scan;

  Future<ImportPayload> read(
    List<XFile> files, {
    void Function(int done, int total)? onProgress,
  }) async {
    final lexicon = await _lexicon;
    final screenshots = <List<String?>>[];
    final issues = <ImportIssue>[];
    final checksums = <Digest>{};
    for (final (index, file) in files.indexed) {
      try {
        final size = await file.length();
        if (size == 0 || size > 24 * 1024 * 1024) {
          throw const FormatException('Screenshot size');
        }
        final bytes = await file.readAsBytes();
        if (!checksums.add(sha256.convert(bytes))) continue;
        final read = await _scan(bytes);
        screenshots.add(read.rows);
        issues.addAll(
          read.issues.map((kind) => (screenshot: index + 1, kind: kind)),
        );
      } on Exception {
        issues.add((screenshot: index + 1, kind: ImportIssueKind.unreadable));
      } finally {
        onProgress?.call(index + 1, files.length);
      }
    }
    return ImportPayload(mergeScreenshotRows(screenshots, lexicon), issues);
  }
}

Future<ScreenshotRead> scanShoppingScreenshot(Uint8List bytes) async {
  final amazon = await scanAmazonScreenshot(bytes);
  // An Amazon list with unreadable rows still uses its own warnings and retry.
  if (!amazon.issues.contains(ImportIssueKind.noRows)) return amazon;
  final recognized = await const AndroidLocalOcr().recognizeItalian(bytes);
  final rows = readPlainListRows(recognized.lines);
  return rows.isEmpty ? amazon : (rows: rows, issues: <ImportIssueKind>{});
}

Future<ScreenshotRead> scanAmazonScreenshot(Uint8List bytes) async {
  final layout = await compute(inspectScreenshot, bytes);
  final (:width, :height, :boxes, bytes: image) = layout;
  if (boxes.isEmpty) {
    return (rows: <String?>[], issues: {ImportIssueKind.noRows});
  }
  const ocr = AndroidLocalOcr();
  final lines = await ocr.recognizeRegions(
    image,
    amazonRegions(boxes, width, height),
  );
  final first = matchAmazonRows(boxes, lines);
  final retryBoxes = [
    for (final (index, box) in boxes.indexed)
      if ((first[index]?.confidence ?? 0) < minimumOcrConfidence) box,
  ];
  final retry = retryBoxes.isEmpty
      ? <AmazonRow?>[]
      : matchAmazonRows(
          retryBoxes,
          await ocr.recognizeRegions(
            image,
            retryBoxes
                .map((box) => amazonRowRegion(box, width, height))
                .toList(),
            singleLine: true,
          ),
        );
  var cursor = 0;
  final issues = <ImportIssueKind>{};
  final rows = [
    for (final (index, box) in boxes.indexed)
      if ((first[index]?.confidence ?? 0) >= minimumOcrConfidence)
        first[index]!.text
      else if (acceptRetriedRow(first[index], retry[cursor++]) case final row?)
        row.text
      else
        _markUnread(issues, centerY(box) / height),
  ];
  return (rows: rows, issues: issues);
}

String? _markUnread(Set<ImportIssueKind> issues, double position) {
  issues.add(
    position < 1 / 3
        ? ImportIssueKind.top
        : position < 2 / 3
        ? ImportIssueKind.middle
        : ImportIssueKind.bottom,
  );
  return null;
}
