import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gleamlist/classification/shopping_lexicon.dart';
import 'package:gleamlist/ocr/application/amazon_import_service.dart';
import 'package:gleamlist/ocr/domain/ocr_geometry.dart';
import 'package:gleamlist/ocr/domain/plain_list_rows.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

const _products = [
  'Rio azzurro',
  'Smac gel candeggina',
  'Ace gentile',
  'Quasar vetri',
];

OcrLine _line(String text, int left, int top, {int height = 37}) => (
  text: text,
  confidence: 96,
  box: (
    left: left,
    top: top,
    right: left + text.length * 22,
    bottom: top + height,
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.danilo.gleamlist/ocr');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final whatsapp = File('Documenti/screen_lista_w.jpg');
  final amazon = File('Documenti/screen_amazon_esempio.jpg');
  final rows = [
    for (final (index, product) in _products.indexed)
      _line(product, 87, 52 + index * 57),
    _line('09:56', 582, 251, height: 28),
  ];

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('plain list keeps product rows and ignores WhatsApp timestamps', () {
    expect(readPlainListRows(rows.reversed.toList()), _products);
    expect(
      readPlainListRows([
        _line('1. Latte 1 L', 82, 52),
        _line('• Pane 09:56', 82, 109),
      ]),
      ['Latte 1 L', 'Pane'],
    );
    expect(readPlainListRows([_line('Pane 09:56', 82, 52)]), ['Pane']);
    expect(readPlainListRows([_line('WhatsApp', 82, 52), rows.last]), isEmpty);
    expect(readPlainListRows([rows.last]), isEmpty);
  });

  test(
    'screenshot without Amazon anchors imports the four WhatsApp products',
    () async {
      final calls = <String>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return {
          'width': 726,
          'height': 328,
          'lines': [
            for (final line in rows)
              {
                'text': line.text,
                'confidence': line.confidence,
                'box': [
                  line.box.left,
                  line.box.top,
                  line.box.right,
                  line.box.bottom,
                ],
              },
          ],
        };
      });
      final bytes = whatsapp.existsSync()
          ? await whatsapp.readAsBytes()
          : img.encodePng(img.Image(width: 726, height: 328));
      final lexicon = ShoppingLexicon.fromJson(
        File('assets/locales/it/shopping.json').readAsStringSync(),
      );
      final payload = await AmazonImportService(
        Future.value(lexicon),
      ).read([XFile.fromData(bytes)]);
      expect(calls, ['recognizeItalian']);
      expect(payload.rows, _products);
      expect(payload.issues, isEmpty);
    },
  );

  test(
    'Amazon geometry continues to use only the Amazon OCR and retry',
    () async {
      final calls = <String>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return <Object?>[];
      });
      final result = await scanShoppingScreenshot(await amazon.readAsBytes());
      expect(calls, ['recognizeRegions', 'recognizeRegions']);
      expect(result.rows, hasLength(30));
      expect(result.issues, isNot(contains(ImportIssueKind.noRows)));
    },
    skip: !amazon.existsSync(),
  );
}
