import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformException;

import '../../design_system/gleam_surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import '../platform/android_local_ocr.dart';

class OcrProbePage extends StatefulWidget {
  const OcrProbePage({
    super.key,
    this.pickImage = _pickImage,
    this.recognize = _recognize,
  });

  final Future<XFile?> Function() pickImage;
  final Future<OcrResult> Function(Uint8List) recognize;

  static Future<XFile?> _pickImage() => openFile(
    acceptedTypeGroups: const [
      XTypeGroup(mimeTypes: ['image/*']),
    ],
  );

  static Future<OcrResult> _recognize(Uint8List bytes) =>
      const AndroidLocalOcr().recognizeItalian(bytes);

  @override
  State<OcrProbePage> createState() => _OcrProbePageState();
}

enum _ProbeError { invalidImage, unavailable, failed }

class _OcrProbePageState extends State<OcrProbePage> {
  static const _maxImageBytes = 20 * 1024 * 1024;

  String? _text;
  _ProbeError? _error;
  bool _busy = false;

  Future<void> _runProbe() async {
    setState(() => _busy = true);
    try {
      final image = await widget.pickImage();
      if (image == null || !mounted) return;

      setState(() {
        _text = null;
        _error = null;
      });
      final length = await image.length();
      if (length == 0 || length > _maxImageBytes) {
        if (mounted) setState(() => _error = _ProbeError.invalidImage);
        return;
      }

      final result = await widget.recognize(await image.readAsBytes());
      if (mounted) {
        setState(
          () => _text = result.lines.map((line) => line.text).join('\n'),
        );
      }
    } on PlatformException catch (error) {
      if (mounted) {
        setState(() {
          _text = null;
          _error = switch (error.code) {
            'invalid_image' => _ProbeError.invalidImage,
            'native_library_unavailable' => _ProbeError.unavailable,
            _ => _ProbeError.failed,
          };
        });
      }
    } on Exception {
      if (mounted) {
        setState(() {
          _text = null;
          _error = _ProbeError.failed;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final text = _text;
    return GleamSubpage(
      title: strings.ocrProbeTitle,
      icon: Icons.document_scanner_outlined,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(strings.ocrProbeInstruction),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _busy ? null : _runProbe,
            icon: const Icon(Icons.image_outlined),
            label: Text(strings.ocrProbeChooseImage),
          ),
          if (_busy)
            LinearProgressIndicator(semanticsLabel: strings.ocrProbeReading)
          else if (_error case final error?)
            Text(switch (error) {
              _ProbeError.invalidImage => strings.ocrProbeInvalidImage,
              _ProbeError.unavailable => strings.ocrProbeUnavailable,
              _ProbeError.failed => strings.ocrProbeFailed,
            })
          else if (text != null) ...[
            const SizedBox(height: 16),
            Text(
              strings.ocrProbeResult,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (text.isEmpty)
              Text(strings.ocrProbeNoText)
            else
              SelectableText(text),
          ],
        ],
      ),
    );
  }
}
