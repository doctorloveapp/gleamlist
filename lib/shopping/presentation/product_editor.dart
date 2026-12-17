import 'package:flutter/material.dart';

import '../../classification/shopping_lexicon.dart';
import '../../design_system/glass.dart';
import '../../design_system/gleam_surfaces.dart';
import '../../design_system/gleamlist_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../persistence/app_database.dart';
import '../../persistence/drift_shopping_repository.dart';
import '../../settings/presentation/store_logo.dart';
import '../domain/department.dart';
import 'shopping_labels.dart';

class ProductEditor extends StatefulWidget {
  const ProductEditor({
    super.key,
    required this.repository,
    required this.onRemoved,
    this.item,
    this.stores = const [],
  });

  final DriftShoppingRepository repository;
  final VoidCallback onRemoved;
  final ShoppingItem? item;
  final List<Store> stores;

  @override
  State<ProductEditor> createState() => _ProductEditorState();
}

class _ProductEditorState extends State<ProductEditor> {
  final _form = GlobalKey<FormState>();
  final _focus = FocusNode();
  late final _name = TextEditingController(text: widget.item?.name);
  late final _quantity = TextEditingController();
  late ShoppingUnit? _unit = switch (widget.item?.unitId) {
    final id? => ShoppingUnit.values.byName(id),
    null => null,
  };
  DepartmentId? _department;
  late String? _storeId = widget.item?.storeId;
  bool _busy = false;
  bool _error = false;
  bool _rememberOcr = false;
  bool _quantityConflict = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_nameFocusChanged);
  }

  void _nameFocusChanged() {
    if (!_focus.hasFocus && !_busy) _parseName();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final value = widget.item?.quantityDecimal;
    if (value != null && !_initializedQuantity) {
      _quantity.text = AppLocalizations.of(context).displayDecimal(value);
    }
    _initializedQuantity = true;
  }

  bool _initializedQuantity = false;

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    final item = widget.item;
    await _run(() async {
      if (!await _parseName() || !mounted) return;
      final decimal = quantityDecimal(_quantity.text);
      final input = (name: _name.text, decimal: decimal, unit: _unit);
      if (!_form.currentState!.validate()) return;
      if (item == null) {
        final result = await widget.repository.addProduct(input);
        if (mounted) {
          Navigator.of(context).pop(result);
        }
      } else {
        await widget.repository.edit(
          item,
          input,
          _department,
          rememberOcr: _rememberOcr,
          assignment: _storeId == item.storeId ? null : (storeId: _storeId),
        );
        if (mounted) Navigator.of(context).pop();
      }
    });
  }

  Future<bool> _parseName() async {
    final raw = _name.text;
    if (raw == widget.item?.name) return true;
    final parsed = await widget.repository.parse(raw);
    if (!mounted || raw != _name.text) return false;
    final amount = _quantity.text.trim();
    final conflict =
        (parsed.decimal != null &&
            amount.isNotEmpty &&
            quantityDecimal(amount) != parsed.decimal) ||
        (parsed.unit != null && _unit != null && _unit != parsed.unit);
    setState(() {
      _quantityConflict = conflict;
      if (conflict || parsed.decimal == null) return;
      _name.text = parsed.name;
      if (amount.isEmpty) {
        _quantity.text = AppLocalizations.of(
          context,
        ).displayDecimal(parsed.decimal!);
      }
      _unit ??= parsed.unit;
    });
    return !conflict;
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = false;
    });
    try {
      await action();
    } on Exception {
      if (mounted) setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final item = widget.item;
    return Form(
      key: _form,
      child: GleamModal(
        title: item == null ? strings.addProduct : strings.editProduct,
        icon: item == null
            ? Icons.add_shopping_cart_outlined
            : Icons.edit_outlined,
        actions: [
          if (item != null)
            TextButton(
              onPressed: _busy
                  ? null
                  : () => _run(() async {
                      final removed = await widget.repository.remove(item.id);
                      if (context.mounted) {
                        if (removed) widget.onRemoved();
                        Navigator.of(context).pop();
                      }
                    }),
              child: Text(strings.remove),
            ),
          FilledButton.icon(
            onPressed: _busy ? null : _submit,
            icon: Icon(item == null ? Icons.add : Icons.check_rounded),
            label: Text(item == null ? strings.addProduct : strings.save),
          ),
        ],
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _name,
              focusNode: _focus,
              autofocus: item == null,
              readOnly: _busy,
              textInputAction: TextInputAction.done,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: item == null
                    ? strings.newProductHint
                    : strings.productName,
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? strings.requiredName
                  : null,
              onFieldSubmitted: (_) => _submit(),
            ),
            ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _quantity,
                readOnly: _busy,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: strings.quantity),
                validator: (value) =>
                    value != null &&
                        value.trim().isNotEmpty &&
                        quantityDecimal(value) == null
                    ? strings.quantityInvalid
                    : null,
              ),
              const SizedBox(height: 12),
              _selector<ShoppingUnit?>(
                label: strings.unit,
                icon: Icons.straighten_outlined,
                current: _unit,
                options: [null, ...ShoppingUnit.values],
                optionLabel: (value) =>
                    value == null ? strings.noUnit : strings.unitName(value),
                onSelected: (value) => setState(() => _unit = value),
              ),
              const SizedBox(height: 12),
              if (item != null)
                _selector<DepartmentId>(
                  label: strings.department,
                  icon: Icons.grid_view_rounded,
                  current: _department ?? item.departmentId,
                  options: DepartmentId.values,
                  optionLabel: strings.departmentName,
                  onSelected: (value) => setState(() => _department = value),
                ),
              if (item != null) ...[
                const SizedBox(height: 16),
                _storeChoices(strings),
              ],
              if (item?.ocrSourceKey != null)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(strings.rememberOcrCorrection),
                  value: _rememberOcr,
                  onChanged: _busy
                      ? null
                      : (value) =>
                            setState(() => _rememberOcr = value ?? false),
                ),
            ],
            if (_quantityConflict)
              Semantics(
                liveRegion: true,
                child: Text(strings.productQuantityConflict),
              ),
            if (_error)
              Semantics(liveRegion: true, child: Text(strings.shoppingError)),
          ],
        ),
      ),
    );
  }

  Widget _storeChoices(AppLocalizations strings) {
    final style = GleamStyle.of(context);
    Widget option(String? id, String label, Widget icon) {
      final selected = _storeId == id;
      return ChoiceChip(
        avatar: icon,
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        labelStyle: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
        selectedColor: const Color(0xFFD8EDF8),
        backgroundColor: const Color(0xFFF2F7FB),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        side: BorderSide(color: selected ? style.action : style.outline),
        visualDensity: VisualDensity.standard,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        onSelected: _busy ? null : (_) => setState(() => _storeId = id),
      );
    }

    return GlassPanel(
      blur: false,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.productStore,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final store in widget.stores)
                option(store.id, store.name, StoreLogo(store: store, size: 23)),
              option(
                null,
                strings.noStore,
                const Icon(Icons.storefront_outlined, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _selector<T>({
    required String label,
    required IconData icon,
    required T current,
    required List<T> options,
    required String Function(T) optionLabel,
    required ValueChanged<T> onSelected,
  }) => Semantics(
    button: true,
    child: InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: _busy
          ? null
          : () async {
              FocusScope.of(context).unfocus();
              final chosen = await showGleamSheet<({T value})>(
                context,
                (sheet) => GleamModal(
                  title: label,
                  icon: icon,
                  content: Column(
                    children: [
                      for (final option in options)
                        GleamTile(
                          title: optionLabel(option),
                          selected: option == current,
                          onTap: () => Navigator.pop(sheet, (value: option)),
                        ),
                    ],
                  ),
                ),
              );
              if (mounted && chosen != null) onSelected(chosen.value);
            },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: const Icon(Icons.expand_more),
        ),
        child: Text(optionLabel(current)),
      ),
    ),
  );
}
