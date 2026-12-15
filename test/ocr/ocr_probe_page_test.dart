import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_test/flutter_test.dart';
import 'package:gleamlist/l10n/generated/app_localizations.dart';
import 'package:gleamlist/ocr/platform/android_local_ocr.dart';
import 'package:gleamlist/ocr/presentation/ocr_probe_page.dart';

void main() {
  testWidgets(
    'choosing a screenshot shows the raw text and keeps duplicate lines',
    (tester) async {
      var pickerCalls = 0;
      var recognitionCalls = 0;
      await _showProbe(
        tester,
        OcrProbePage(
          pickImage: () async => ++pickerCalls == 1 ? _image : null,
          recognize: (bytes) async {
            recognitionCalls++;
            expect(bytes, [1, 2, 3]);
            return (width: 100, height: 100, lines: [_line, _line]);
          },
        ),
      );

      await tester.tap(find.text('Scegli screenshot'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<SelectableText>(find.byType(SelectableText)).data,
        'Aglio\nAglio',
      );

      await tester.tap(find.text('Scegli screenshot'));
      await tester.pumpAndSettle();
      expect(recognitionCalls, 1);
      expect(find.byType(SelectableText), findsOneWidget);
    },
  );

  testWidgets('a native failure is localized and the user can retry', (
    tester,
  ) async {
    var attempts = 0;
    await _showProbe(
      tester,
      OcrProbePage(
        pickImage: () async => _image,
        recognize: (_) async {
          if (++attempts == 1) {
            throw PlatformException(code: 'native_library_unavailable');
          }
          return (width: 100, height: 100, lines: <OcrLine>[]);
        },
      ),
    );

    await tester.tap(find.text('Scegli screenshot'));
    await tester.pumpAndSettle();
    expect(
      find.text('Il motore OCR non è disponibile su questo dispositivo.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Scegli screenshot'));
    await tester.pumpAndSettle();
    expect(find.text('Non è stato riconosciuto alcun testo.'), findsOneWidget);
  });
}

Future<void> _showProbe(WidgetTester tester, OcrProbePage page) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('it'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: page,
    ),
  );
  await tester.pumpAndSettle();
}

final _image = XFile.fromData(Uint8List.fromList([1, 2, 3]));
const OcrLine _line = (
  text: 'Aglio',
  confidence: 90.0,
  box: (left: 0, top: 0, right: 12, bottom: 12),
);
