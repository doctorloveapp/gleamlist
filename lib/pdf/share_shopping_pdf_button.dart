import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/providers.dart';
import '../design_system/dock_action.dart';
import '../l10n/generated/app_localizations.dart';
import 'shopping_pdf_export.dart';

class ShareShoppingPdfButton extends ConsumerStatefulWidget {
  const ShareShoppingPdfButton({super.key, required this.enabled});

  final bool enabled;

  @override
  ConsumerState<ShareShoppingPdfButton> createState() =>
      _ShareShoppingPdfButtonState();
}

class _ShareShoppingPdfButtonState
    extends ConsumerState<ShareShoppingPdfButton> {
  static const _channel = MethodChannel('com.danilo.gleamlist/pdf');
  bool _sharing = false;

  Future<void> _share() async {
    final strings = AppLocalizations.of(context);
    final date = DateTime.now();
    setState(() => _sharing = true);
    try {
      final list = await ref.read(shoppingRepositoryProvider).read();
      final pdf = await exportShoppingPdf(list, strings, date: date);
      if (!mounted) return;
      await _channel.invokeMethod<void>('share', {
        'name': pdf.filename,
        'bytes': pdf.bytes,
      });
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(strings.sharePdfError)));
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) => DockAction(
    onPressed: widget.enabled && !_sharing ? _share : null,
    icon: _sharing
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.picture_as_pdf_outlined),
    label: AppLocalizations.of(context).sharePdf,
  );
}
