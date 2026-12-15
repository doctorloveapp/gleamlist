import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gleamlist/classification/shopping_lexicon.dart';
import 'package:gleamlist/ocr/domain/amazon_rows.dart';
import 'package:gleamlist/ocr/domain/checkbox_detection.dart';
import 'package:gleamlist/ocr/domain/ocr_geometry.dart';
import 'package:gleamlist/ocr/domain/screenshot_overlap.dart';
import 'package:gleamlist/persistence/app_database.dart';
import 'package:gleamlist/persistence/drift_ocr_repository.dart';
import 'package:gleamlist/persistence/drift_shopping_repository.dart';

const products = [
  'Aglio',
  'Banane',
  'Brillantante',
  'Burro',
  'Carote',
  'Cipolla',
  'Farina',
  'Latte',
  'Lattuga',
  'Lievito',
  'Maiale',
  'Mozzarelle',
  'Mozzarelle',
  'Olio di semi',
  'Pane',
  'Panna',
  'Pellicola',
  'Penne rigate',
  'Piadine',
  'Piselli',
  'Prosciutto',
  'Riso',
  'Sale',
  'Salmone affumicato',
  'Salmone fresco',
  'Spaghetti',
  'Tovaglioli',
  'Uova',
  'Vino',
  'Zucchero',
];

OcrLine line(String text, int x, int center, [double confidence = 98]) => (
  text: text,
  confidence: confidence,
  box: (
    left: x,
    right: x + text.length * 22,
    top: center - 21,
    bottom: center + 21,
  ),
);

void main() {
  test(
    'reference photo has 30 structural anchors, with controls outside the rows',
    () async {
      final geometry = inspectScreenshot(
        await File('Documenti/screen_amazon_esempio.jpg').readAsBytes(),
      );
      expect(geometry.width, 1080);
      expect(geometry.boxes, hasLength(30));
      // Text and coordinates transcribed from the reference, not from an OCR run.
      final annotations = [
        line('Spesa', 470, 289),
        line('Aggiungi elemento', 103, 499),
        for (final (index, product) in products.indexed)
          line(product, 172, 676 + index * 156),
        line('Olio di semi', 172, 676 + 13 * 156, 80),
      ];
      final result = matchAmazonRows(
        geometry.boxes,
        annotations,
      ).map((row) => row?.text).toList();
      expect(result, products);
      expect(result.where((row) => row == 'Mozzarelle'), hasLength(2));
      expect(result.where((row) => row == 'Sale'), hasLength(1));
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final lexicon = Future.value(
        ShoppingLexicon.fromJson(
          File('assets/locales/it/shopping.json').readAsStringSync(),
        ),
      );
      final shopping = DriftShoppingRepository(db, lexicon);
      final importer = DriftOcrRepository(db, shopping, lexicon);
      final imported = await importer.commit(
        await importer.begin(),
        ImportPayload(result.whereType<String>().toList(), []),
      );
      expect(imported.recognized, 30);
      expect(imported.added, 29);
      expect(
        (await shopping.read()).active.where(
          (item) => item.name == 'Mozzarelle',
        ),
        hasLength(1),
      );
      final regions = amazonRegions(
        geometry.boxes,
        geometry.width,
        geometry.height,
      );
      expect(regions.length, greaterThan(1));
      for (var index = 1; index < regions.length; index++) {
        expect(regions[index].top, lessThan(regions[index - 1].bottom));
      }
    },
  );

  test(
    'unmatched boxes are marked unreadable and retries require confirmation',
    () {
      const box = (left: 50, top: 640, right: 122, bottom: 712);
      expect(matchAmazonRows([box], [line('Spesa', 470, 289)]).single, isNull);
      expect(
        acceptRetriedRow(
          (text: 'Sale', confidence: 40),
          (text: 'Sole', confidence: 99),
        ),
        isNull,
      );
      expect(
        acceptRetriedRow(
          (text: 'Sale', confidence: 40),
          (text: 'Sale', confidence: 55),
        )?.text,
        'Sale',
      );
      final row = matchAmazonRows(
        [box],
        [line('Olio extravergine', 172, 675), line('di oliva', 173, 719)],
      ).single;
      expect(row?.text, 'Olio extravergine di oliva');
    },
  );

  test(
    'ordered and reversed overlaps preserve variations and real repetitions',
    () {
      final lexicon = ShoppingLexicon.fromJson(
        File('assets/locales/it/shopping.json').readAsStringSync(),
      );
      final first = ['Latte intero', 'Mozzarelle', 'Mozzarelle', 'Sale'];
      final second = [
        'Mozzarelle',
        'Mozzarelle',
        'Sale',
        'Latte senza lattosio',
      ];
      for (final screenshots in [
        [first, second],
        [second, first],
      ]) {
        expect(mergeScreenshotRows(screenshots, lexicon), [
          ...first,
          second.last,
        ]);
      }
      expect(
        mergeScreenshotRows([
          ['Pane', 'Sale'],
          ['Sale', 'Vino'],
        ], lexicon),
        ['Pane', 'Sale', 'Sale', 'Vino'],
      );
      expect(
        mergeScreenshotRows([
          ['Pane', '500 g Sale', 'Vino'],
          ['1 kg Sale', 'Vino', 'Pasta'],
        ], lexicon),
        ['Pane', '500 g Sale', 'Vino', '1 kg Sale', 'Vino', 'Pasta'],
      );
    },
  );
}
