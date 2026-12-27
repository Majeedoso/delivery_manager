import 'dart:io';

import 'package:delivery_manager/core/theme/theme.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/unsaved_changes_dialog.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_bloc.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_event.dart';
import 'package:delivery_manager/features/catalog/presentation/controller/catalog_state.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/product_photo_field.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Adds a product to the shops' catalog, or edits one: a photo, a name, how
/// it is sold, its category and its barcode; never a price, each shop sets
/// its own. It closes with the product saved.
class CatalogProductScreen extends StatefulWidget {
  /// The product to edit; null for a new one.
  final CatalogProduct? product;

  /// The categories to choose from.
  final List<StoreCategory> categories;

  const CatalogProductScreen({
    super.key,
    this.product,
    this.categories = const [],
  });

  @override
  State<CatalogProductScreen> createState() => _CatalogProductScreenState();
}

class _CatalogProductScreenState extends State<CatalogProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.product?.name);
  late final _barcode = TextEditingController(text: widget.product?.barcode);
  late SaleUnit _unit = widget.product?.unit ?? SaleUnit.piece;
  late int? _categoryId = widget.product?.storeCategoryId;
  File? _photo;
  bool _photoRemoved = false;

  /// The photo the product has, until it is removed.
  String? get _photoUrl => _photoRemoved ? null : widget.product?.imageUrl;

  bool get _hasChanges {
    final product = widget.product;
    return _name.text.trim() != (product?.name ?? '') ||
        _barcode.text != (product?.barcode ?? '') ||
        _unit != (product?.unit ?? SaleUnit.piece) ||
        _categoryId != product?.storeCategoryId ||
        _photo != null ||
        _photoUrl != product?.imageUrl;
  }

  @override
  void initState() {
    super.initState();
    // Leaving asks first as soon as something is typed
    _name.addListener(() => setState(() {}));
    _barcode.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _barcode.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<CatalogBloc>().add(
      SaveCatalogProductEvent(
        CatalogDraft(
          id: widget.product?.id,
          name: _name.text.trim(),
          unit: _unit,
          barcode: _barcode.text,
          storeCategoryId: _categoryId!,
          photo: _photo,
          withoutPhoto: _photo == null && _photoUrl != widget.product?.imageUrl,
        ),
      ),
    );
  }

  Future<void> _askBeforeLeaving() async {
    final discard = await UnsavedChangesDialog.show(context, onSave: _save);
    if (mounted && discard == true) Navigator.of(context).pop();
  }

  void _onState(BuildContext context, CatalogState state) {
    if (state.actionFailure case final failure?) {
      ErrorSnackBar.show(context, failure);
    }
    if (state.saved case final saved?) {
      ErrorSnackBar.showConfirmation(
        context,
        AppLocalizations.of(context)!.productSaved,
      );
      Navigator.of(context).pop(saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _askBeforeLeaving();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.product == null ? l10n.addProduct : l10n.editProduct,
          ),
          backgroundColor: isDark ? Colors.black : ThemeColors.brandOrange,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: BlocConsumer<CatalogBloc, CatalogState>(
          listener: _onState,
          builder: (context, state) => Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(key: _formKey, child: _fields(l10n)),
              ),
              if (state.isSaving)
                Positioned.fill(
                  child: MaterialTheme.getFullPageLoadingOverlay(context),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fields(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProductPhotoField(
          photo: _photo,
          url: _photoUrl,
          onChanged: (photo) => setState(() {
            _photo = photo;
            _photoRemoved = photo == null;
          }),
        ),
        const SizedBox(height: 16),
        TextFormField(
          key: const ValueKey('catalogProduct.name'),
          controller: _name,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: l10n.productName,
            border: const OutlineInputBorder(),
          ),
          validator: (typed) => (typed ?? '').trim().isEmpty
              ? l10n.productNameRequired
              : null,
        ),
        const SizedBox(height: 16),
        Semantics(
          identifier: 'catalogProduct.category',
          container: true,
          child: DropdownButtonFormField<int>(
            key: const ValueKey('catalogProduct.category'),
            // (one added by someone else since the list was read is not in it)
            initialValue: widget.categories.any((one) => one.id == _categoryId)
                ? _categoryId
                : null,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.storeCategory,
              border: const OutlineInputBorder(),
            ),
            items: [
              for (final category in widget.categories)
                DropdownMenuItem(
                  value: category.id,
                  child: Text(
                    category.nameIn(Localizations.localeOf(context).languageCode),
                  ),
                ),
            ],
            onChanged: (id) => setState(() => _categoryId = id),
            validator: (id) => id == null ? l10n.storeCategoryRequired : null,
          ),
        ),
        const SizedBox(height: 24),
        Text(l10n.howItIsSold, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<SaleUnit>(
          segments: [
            ButtonSegment(value: SaleUnit.piece, label: Text(l10n.soldByPiece)),
            ButtonSegment(value: SaleUnit.kg, label: Text(l10n.soldByWeight)),
          ],
          selected: {_unit},
          onSelectionChanged: (chosen) => setState(() => _unit = chosen.single),
        ),
        const SizedBox(height: 24),
        TextFormField(
          key: const ValueKey('catalogProduct.barcode'),
          controller: _barcode,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: l10n.barcodeOptional,
            helperText: l10n.barcodeHint,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _save,
          style: MaterialTheme.getPrimaryButtonStyle(context),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
