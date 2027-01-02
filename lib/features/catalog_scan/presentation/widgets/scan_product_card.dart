import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/core/widgets/search_dropdown.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/catalog_labels.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/product_photo.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_state.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// The colour of a product that is done with.
Color doneColor(ThemeData theme) => theme.brightness == Brightness.dark
    ? Colors.green.shade300
    : Colors.green.shade800;

/// What the phone knows of the product in one's hand, field by field, to be
/// compared with its package, and the answers that make sense.
class ScanProductCard extends StatefulWidget {
  final ScanCard card;
  final List<StoreCategory> categories;

  /// The last category given, proposed for a product that has none.
  final int? categoryId;

  /// "It is right", with the category chosen for a product that had none, and
  /// whether its photo is to be taken again.
  final void Function(int? categoryId, {required bool takesPhoto}) onConfirm;

  /// Opens the form: to correct the product, or to add it.
  final VoidCallback onEdit;
  final VoidCallback onFinishLater;
  final VoidCallback onSkip;

  const ScanProductCard({
    super.key,
    required this.card,
    required this.categories,
    required this.categoryId,
    required this.onConfirm,
    required this.onEdit,
    required this.onFinishLater,
    required this.onSkip,
  });

  @override
  State<ScanProductCard> createState() => _ScanProductCardState();
}

class _ScanProductCardState extends State<ScanProductCard> {
  final _formKey = GlobalKey<FormState>();
  late int? _categoryId = widget.categoryId;

  CatalogProduct? get _product => widget.card.found.product;

  /// What is on the card may be right: it has a name.
  bool get _mayBeRight =>
      widget.card.awaitsAnswer && (_product?.name ?? '').isNotEmpty;

  bool get _asksCategory => _mayBeRight && _product?.storeCategoryId == null;

  Future<void> _confirm() async {
    if (!_formKey.currentState!.validate()) return;
    final asksPhoto =
        widget.card.found.photo == null &&
        (_product?.hasUncheckedPhoto ?? false);
    final takesPhoto = asksPhoto ? await _askPhoto(_product!) : false;
    if (takesPhoto == null || !mounted) return;
    widget.onConfirm(
      _asksCategory ? _categoryId : null,
      takesPhoto: takesPhoto,
    );
  }

  /// Whether the photo of Open Food Facts is to be taken again: yes when it
  /// cannot be shown (no internet); null when the question was left.
  Future<bool?> _askPhoto(CatalogProduct product) async {
    var isSeen = true;
    await precacheImage(
      NetworkImage(product.imageUrl!),
      context,
      onError: (_, _) => isSeen = false,
    ).timeout(const Duration(seconds: 3), onTimeout: () => isSeen = false);
    if (!mounted) return null;
    if (!isSeen) return true;
    return showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return AlertDialog(
          scrollable: true,
          title: Text(l10n.isPhotoRight),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ProductPhoto(url: product.imageUrl, size: 220),
              const SizedBox(height: 12),
              Text(l10n.isPhotoRightHelp, textAlign: TextAlign.center),
            ],
          ),
          actions: [
            EqualButtonRow(
              children: [
                FilledButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(l10n.keepPhoto),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(l10n.newPhoto),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  (IconData, Color, String) _standing(AppLocalizations l10n) {
    final colors = Theme.of(context).colorScheme;
    final done = doneColor(Theme.of(context));
    final product = _product;
    if (widget.card.isShopCode) {
      return (Icons.info_outline, colors.onSurfaceVariant, l10n.shopOwnCode);
    }
    if (product == null) {
      return (Icons.add_circle_outline, colors.onSurface, l10n.notInCatalog);
    }
    if (widget.card.found.checkedAt != null) {
      return (Icons.check_circle, done, l10n.alreadyChecked);
    }
    final says = productStatusText(l10n, product.status);
    return switch (product.status) {
      ProductStatus.verified => (
        Icons.check_circle,
        done,
        switch (product.verifiedAt) {
          final day? => productVerifiedText(l10n, day),
          null => says,
        },
      ),
      ProductStatus.removed => (Icons.block, colors.error, says),
      ProductStatus.imported || ProductStatus.toFinish => (
        Icons.help_outline,
        colors.onSurface,
        says,
      ),
    };
  }

  List<Widget> _answers(AppLocalizations l10n) {
    Widget first(String label, VoidCallback onPressed) =>
        FilledButton(onPressed: onPressed, child: Text(label));
    Widget other(String label, VoidCallback onPressed) =>
        TextButton(onPressed: onPressed, child: Text(label));

    final card = widget.card;
    final product = _product;
    return [
      if (product == null)
        first(
          card.isShopCode ? l10n.addWithoutBarcode : l10n.addToCatalog,
          widget.onEdit,
        )
      else ...[
        if (_mayBeRight) first(l10n.itIsRight, _confirm),
        (card.awaitsAnswer && !_mayBeRight ? first : other)(
          l10n.correctProduct,
          widget.onEdit,
        ),
      ],
      if (card.awaitsAnswer && product?.status != ProductStatus.toFinish)
        other(l10n.finishLater, widget.onFinishLater),
      if (card.awaitsAnswer || card.isShopCode)
        other(l10n.skipProduct, widget.onSkip),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final (icon, color, says) = _standing(l10n);
    final answers = _answers(l10n);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(icon, size: 20, color: color),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      says,
                      style: theme.textTheme.titleSmall?.copyWith(color: color),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(widget.card.barcode, style: theme.textTheme.bodyMedium),
              if (_product case final product?) ...[
                const SizedBox(height: 8),
                _details(l10n, product),
              ],
              if (_asksCategory) ...[
                const SizedBox(height: 16),
                SearchDropdown(
                  identifier: 'scan.category',
                  label: l10n.storeCategory,
                  chosen: _categoryId,
                  choices: {
                    for (final category in widget.categories)
                      category.id: category.nameIn(l10n.localeName),
                  },
                  onChosen: (id) => setState(() => _categoryId = id),
                  validator: (id) =>
                      id == null ? l10n.storeCategoryRequired : null,
                ),
              ],
              for (var i = 0; i < answers.length; i += 2) ...[
                SizedBox(height: i == 0 ? 16 : 12),
                EqualButtonRow(children: answers.skip(i).take(2).toList()),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _details(AppLocalizations l10n, CatalogProduct product) {
    final theme = Theme.of(context);
    final category = widget.categories
        .where((category) => category.id == product.storeCategoryId)
        .firstOrNull
        ?.nameIn(l10n.localeName);
    return Row(
      children: [
        ProductPhoto(
          photo: widget.card.found.photo,
          url: product.imageUrl,
          size: 88,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.name.isEmpty ? l10n.withoutName : product.name,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 2),
              Text(
                '${product.brand ?? l10n.withoutBrand} · '
                '${product.size ?? l10n.withoutSize}',
              ),
              if (category != null)
                Text(
                  category,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
