import 'package:flutter/material.dart';

import '../models/shop.dart';
import '../theme/app_theme.dart';

/// Searchable shop picker for the Transfer screen: type on the
/// keyboard and the list filters to shops whose name contains
/// the typed word; tap one to pick it. Same Teacher styling as
/// AppTextField (light lavender fill, purple border on focus).
///
/// When the typed word matches no shop, a "No matching shop"
/// hint shows under the field. (Flutter's Autocomplete only
/// opens its options list when there is at least one option,
/// so the hint cannot live inside that list.)
///
/// [formVersion] is bumped by the TransferController on every
/// form reset, so the picker rebuilds with a fresh, empty field
/// instead of showing the previously picked shop.
class ShopPickerField extends StatefulWidget {
  final List<Shop> shops;
  final String? selectedShopId;
  final ValueChanged<String?> onSelected;
  final int formVersion;

  const ShopPickerField({
    super.key,
    required this.shops,
    required this.selectedShopId,
    required this.onSelected,
    required this.formVersion,
  });

  @override
  State<ShopPickerField> createState() => _ShopPickerFieldState();
}

class _ShopPickerFieldState extends State<ShopPickerField> {
  /// The text controller and focus node Autocomplete hands to
  /// the field view. Kept so the shown name can stay in sync
  /// with the selection and the no-match hint can follow the
  /// typed text.
  TextEditingController? _fieldController;
  FocusNode? _fieldFocusNode;
  bool _hasFocus = false;

  Shop? _selectedShop() {
    for (final shop in widget.shops) {
      if (shop.id == widget.selectedShopId) return shop;
    }
    return null;
  }

  /// True while the field is focused and the typed word matches
  /// no shop — the "No matching shop" hint shows then.
  bool get _showNoMatch {
    final query = _fieldController?.text.trim() ?? '';
    if (!_hasFocus || query.isEmpty) return false;
    final q = query.toLowerCase();
    return !widget.shops.any((s) => s.name.toLowerCase().contains(q));
  }

  void _onFieldChanged() {
    // Clearing the text also clears the selection, so the form
    // never submits a shop the field no longer shows.
    final controller = _fieldController;
    if (controller != null &&
        controller.text.isEmpty &&
        widget.selectedShopId != null) {
      widget.onSelected(null);
    }
    setState(() {});
  }

  void _onFocusChanged() {
    setState(() {
      _hasFocus = _fieldFocusNode?.hasFocus ?? false;
    });
  }

  @override
  void didUpdateWidget(ShopPickerField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Keep the shown name in sync with the selection (e.g. the
    // field must clear when the form is reset). Typing never
    // triggers this — only a selection change does.
    final controller = _fieldController;
    if (controller == null) return;
    final shown = _selectedShop()?.name ?? '';
    if (controller.text != shown) controller.text = shown;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Autocomplete<Shop>(
          key: ValueKey('shop-picker-${widget.formVersion}'),
          displayStringForOption: (shop) => shop.name,
          optionsBuilder: (value) {
            final query = value.text.trim().toLowerCase();
            if (query.isEmpty) return widget.shops;
            return widget.shops
                .where((s) => s.name.toLowerCase().contains(query));
          },
          onSelected: (shop) => widget.onSelected(shop.id),
          fieldViewBuilder:
              (context, textController, focusNode, onFieldSubmitted) {
            // First build: show the already-selected shop's name.
            if (_fieldController == null && textController.text.isEmpty) {
              final selected = _selectedShop();
              if (selected != null) textController.text = selected.name;
            }
            if (_fieldController != textController) {
              _fieldController?.removeListener(_onFieldChanged);
              _fieldController = textController;
              textController.addListener(_onFieldChanged);
            }
            if (_fieldFocusNode != focusNode) {
              _fieldFocusNode?.removeListener(_onFocusChanged);
              _fieldFocusNode = focusNode;
              _hasFocus = focusNode.hasFocus;
              focusNode.addListener(_onFocusChanged);
            }
            return TextField(
              controller: textController,
              focusNode: focusNode,
              onSubmitted: (_) => onFieldSubmitted(),
              decoration: InputDecoration(
                labelText: 'Shop',
                hintText: 'Type to find a shop',
                prefixIcon: const Icon(Icons.store, color: AppTheme.muted),
                suffixIcon: textController.text.isEmpty
                    ? null
                    : IconButton(
                        icon:
                            const Icon(Icons.clear, color: AppTheme.muted),
                        tooltip: 'Clear shop',
                        onPressed: () {
                          textController.clear();
                          widget.onSelected(null);
                        },
                      ),
                filled: true,
                fillColor: AppTheme.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                  borderSide: const BorderSide(color: AppTheme.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                  borderSide: const BorderSide(color: AppTheme.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                  borderSide: const BorderSide(
                    color: AppTheme.primary,
                    width: 1.5,
                  ),
                ),
              ),
            );
          },
          // The options view only ever opens with at least one
          // option (framework behaviour), so this only renders
          // the matching shops; no match is shown as the hint
          // under the field instead.
          optionsViewBuilder: (context, onSelected, options) {
            final list = options.toList();
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 4,
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radius),
                clipBehavior: Clip.antiAlias,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 240),
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final shop = list[index];
                      return ListTile(
                        leading: const Icon(
                          Icons.store,
                          color: AppTheme.primary,
                        ),
                        title: Text(
                          shop.name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.ink,
                          ),
                        ),
                        subtitle: shop.address.isEmpty
                            ? null
                            : Text(
                                shop.address,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.muted,
                                ),
                              ),
                        onTap: () => onSelected(shop),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
        if (_showNoMatch)
          const Padding(
            padding: EdgeInsets.only(top: 8, left: 4),
            child: Text(
              'No matching shop',
              style: TextStyle(color: AppTheme.muted),
            ),
          ),
      ],
    );
  }
}
