import 'package:flutter/material.dart';

import '../../design_system/gleamlist_theme.dart';
import '../../design_system/group_shadow.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../persistence/app_database.dart';
import 'shopping_labels.dart';
import 'store_choices.dart';

class ShoppingRow extends StatefulWidget {
  const ShoppingRow({
    super.key,
    required this.item,
    required this.first,
    required this.last,
    required this.onEdit,
    required this.onCheck,
    required this.stores,
    required this.assignedStoreName,
    required this.onAssign,
  });

  final ShoppingItem item;
  final bool first;
  final bool last;
  final VoidCallback onEdit;
  final ValueChanged<bool> onCheck;
  final List<Store> stores;
  final String? assignedStoreName;
  final ValueChanged<String?> onAssign;

  @override
  State<ShoppingRow> createState() => _ShoppingRowState();
}

class _ShoppingRowState extends State<ShoppingRow>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final AnimationController _feedback = AnimationController(
    vsync: this,
    value: 1,
  );
  late final FocusNode _checkboxFocus = FocusNode()
    ..addListener(updateKeepAlive);
  ShoppingItem get item => widget.item;

  @override
  bool get wantKeepAlive => _checkboxFocus.hasFocus;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _feedback.value = 1;
    }
  }

  @override
  void didUpdateWidget(covariant ShoppingRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.item.checkedOrder == null) != (item.checkedOrder == null) ||
        oldWidget.item.storeId != item.storeId) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _feedback.value = 1;
      } else {
        _feedback.duration = GleamStyle.of(context).motion;
        _feedback.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _checkboxFocus.dispose();
    _feedback.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final strings = AppLocalizations.of(context);
    final style = GleamStyle.of(context);
    final checked = item.checkedOrder != null;
    final radius = BorderRadius.vertical(
      top: widget.first
          ? const Radius.circular(GleamStyle.groupRadius)
          : Radius.zero,
      bottom: widget.last
          ? const Radius.circular(GleamStyle.groupRadius)
          : Radius.zero,
    );
    final card = Material(
      color: style.department(item.departmentId),
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _feedback,
            builder: (_, child) {
              if (_feedback.isCompleted) return child!;
              final amount = 1 - Curves.easeOutCubic.transform(_feedback.value);
              return ColoredBox(
                color: style.action.withValues(alpha: .13 * amount),
                child: Transform.translate(
                  offset: Offset(0, 5 * amount),
                  child: Opacity(opacity: 1 - .18 * amount, child: child),
                ),
              );
            },
            child: LayoutBuilder(
              builder: (context, constraints) {
                final choices = item.storeId != null || widget.stores.isEmpty
                    ? null
                    : StoreChoices(
                        stores: widget.stores,
                        selected: item.storeId,
                        onAssign: widget.onAssign,
                      );
                final inline =
                    choices != null &&
                    constraints.maxWidth >= 342 &&
                    MediaQuery.textScalerOf(context).scale(16) <= 21;
                return ListTile(
                  minVerticalPadding: 8,
                  horizontalTitleGap: 5,
                  contentPadding: const EdgeInsets.only(left: 4, right: 12),
                  shape: RoundedRectangleBorder(borderRadius: radius),
                  onTap: widget.onEdit,
                  leading: Semantics(
                    label: checked ? strings.markNeeded : strings.markPurchased,
                    child: SizedBox.square(
                      dimension: 48,
                      child: Checkbox(
                        focusNode: _checkboxFocus,
                        value: checked,
                        onChanged: (value) {
                          if (value != null) widget.onCheck(value);
                        },
                      ),
                    ),
                  ),
                  title: Semantics(
                    label: strings.rowSemantics(
                      item.name,
                      strings.departmentName(item.departmentId),
                    ),
                    excludeSemantics: true,
                    child: Text(
                      item.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: checked ? style.secondary : style.ink,
                        fontWeight: checked ? FontWeight.w500 : FontWeight.w600,
                        decoration: checked ? TextDecoration.lineThrough : null,
                        height: 1.24,
                      ),
                    ),
                  ),
                  subtitle: _subtitle(
                    strings,
                    checked,
                    inline ? null : choices,
                  ),
                  trailing: inline
                      ? SizedBox(
                          width: widget.stores.length.clamp(1, 3) * 48.0,
                          child: choices,
                        )
                      : null,
                );
              },
            ),
          ),
          if (!widget.last)
            Divider(height: 1, thickness: 1, indent: 53, endIndent: 12),
        ],
      ),
    );
    return Padding(
      padding: EdgeInsets.only(top: widget.first ? 10 : 0),
      child: MediaQuery.highContrastOf(context)
          ? card
          : GroupShadow(
              first: widget.first,
              last: widget.last,
              radius: radius,
              child: card,
            ),
    );
  }

  Widget? _subtitle(AppLocalizations strings, bool checked, Widget? choices) {
    final quantity = strings.quantityLabel(item);
    final label = checked ? widget.assignedStoreName : null;
    final details = <Widget>[
      if (quantity != null) Text(quantity),
      if (label != null) Text(label),
      ?choices,
    ];
    if (details.isEmpty) return null;
    if (details.length == 1) return details.single;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: details,
    );
  }
}
