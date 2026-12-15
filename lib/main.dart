import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/gleamlist_app.dart';

void main() => runApp(
  const ProviderScope(
    child: GleamlistApp(
      enableOcrProbe: bool.fromEnvironment('GLEAMLIST_OCR_PROBE'),
      enableStartupUpdates: true,
    ),
  ),
);
