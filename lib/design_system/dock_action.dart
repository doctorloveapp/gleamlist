import 'package:flutter/material.dart';

import 'gleamlist_theme.dart';

class DockAction extends StatelessWidget {
  const DockAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.primary = false,
  });

  final String label;
  final Widget icon;
  final VoidCallback? onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final style = GleamStyle.of(context);
    final buttonStyle = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(48, 66)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      ),
      visualDensity: VisualDensity.standard,
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      ),
      textStyle: WidgetStatePropertyAll(
        Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
    final contents = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconTheme.merge(data: const IconThemeData(size: 21), child: icon),
        const SizedBox(height: 4),
        Text(label, textAlign: TextAlign.center),
      ],
    );
    return primary
        ? FilledButton(
            onPressed: onPressed,
            style: buttonStyle,
            child: contents,
          )
        : TextButton(
            onPressed: onPressed,
            style: buttonStyle.copyWith(
              backgroundColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.disabled)
                    ? null
                    : const Color(0xFFEAF2F8),
              ),
              foregroundColor: WidgetStateProperty.resolveWith(
                (states) =>
                    states.contains(WidgetState.disabled) ? null : style.action,
              ),
            ),
            child: contents,
          );
  }
}
