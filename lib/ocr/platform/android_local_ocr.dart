import 'package:flutter/services.dart';

import '../domain/ocr_geometry.dart';

export '../domain/ocr_geometry.dart' show OcrBox, OcrLine, OcrResult;

class AndroidLocalOcr {
  const AndroidLocalOcr();

  static const _channel = MethodChannel('com.danilo.gleamlist/ocr');

  Future<OcrResult> recognizeItalian(Uint8List image) async {
    final response = await _channel.invokeMapMethod<String, Object?>(
      'recognizeItalian',
      image,
    );
    final required =
        response ?? (throw const FormatException('Missing OCR result'));
    return (
      width: required['width'] as int,
      height: required['height'] as int,
      lines: List<OcrLine>.unmodifiable(
        (required['lines'] as List<Object?>).map(_readLine),
      ),
    );
  }

  Future<List<OcrLine>> recognizeRegions(
    Uint8List image,
    List<OcrBox> regions, {
    bool singleLine = false,
  }) async {
    final response = await _channel.invokeListMethod<Object?>(
      'recognizeRegions',
      {
        'image': image,
        'singleLine': singleLine,
        'regions': [
          for (final box in regions) [box.left, box.top, box.right, box.bottom],
        ],
      },
    );
    if (response == null) throw const FormatException('Missing OCR regions');
    return response.map(_readLine).toList();
  }

  OcrLine _readLine(Object? value) {
    final line = value as Map<Object?, Object?>;
    final box = (line['box'] as List<Object?>).cast<int>();
    return (
      text: line['text'] as String,
      confidence: line['confidence'] as double,
      box: (left: box[0], top: box[1], right: box[2], bottom: box[3]),
    );
  }
}
