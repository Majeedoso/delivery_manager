import 'dart:async';
import 'dart:io';

import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/scan_barcode_button.dart';
import 'package:delivery_manager/core/widgets/weight_field.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/product_photo_field.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/product_form_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/product_form_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/product_form_state.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/catalog_suggestions.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/menu_form.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/product_category_fields.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/product_labels.dart';
import 'package:delivery_manager/features/menu/presentation/widgets/whole_number_field.dart';
import 'package:delivery_manager/features/places/domain/entities/place.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Adds a product to a store, edits one or deletes it, as its own app does.
/// The catalog finds a new one by its barcode, scanned or typed, or by its
/// name, and fills in all but the price. "Save and add another" keeps the
/// kind of shops and the category.
///
/// It closes with the product saved, or with none once it is deleted.
class StoreProductScreen extends StatefulWidget {
  final Place place;

  /// The product to edit; null for a new one.
  final MenuItem? product;

  const StoreProductScreen({super.key, required this.place, this.product});

  @override
  State<StoreProductScreen> createState() => _StoreProductScreenState();
}

class _StoreProductScreenState extends State<StoreProductScreen> {
  /// As many digits as a barcode has.
  static const _barcodeLengths = {8, 12, 13, 14};

  /// The usual weights, in grams: any other one is written.
  static const _weights = [100, 250, 500, 1000];

  late final _barcode = TextEditingController(text: widget.product?.barcode);
  late final _name = TextEditingController(text: widget.product?.name);
  late final _price = TextEditingController(
    text: widget.product?.price.toString(),
  );
  late SaleUnit _unit = widget.product?.portionGrams == null
      ? SaleUnit.piece
      : SaleUnit.kg;

  /// The weight chosen; null for one that is not usual, written in [_grams].
  late int? _weight = switch (widget.product?.portionGrams) {
    null => 1000,
    final grams => _weights.contains(grams) ? grams : null,
  };
  late final _grams = TextEditingController(
    text: _weight == null ? '${widget.product?.portionGrams}' : null,
  );

  /// What one weighs, sold by the piece.
  late final _pieceWeight = TextEditingController(
    text: widget.product?.weightGrams?.toString(),
  );

  /// The kind of shops whose categories are listed; null for all of them.
  late int? _kindId = widget.place.kindId;

  /// The category chosen, [MenuItemDraft.otherProducts] for what has its place
  /// in none; null until then.
  late int? _categoryId = switch (widget.product) {
    final product? => product.storeCategoryId ?? MenuItemDraft.otherProducts,
    null => null,
  };

  /// The catalog's product a new one was chosen from.
  CatalogProduct? _fromCatalog;
  File? _photo;
  bool _photoRemoved = false;
  Timer? _typing;

  /// What the form opened on: leaving asks first once it holds anything else.
  late MenuItemDraft _start;

  /// The button used was "Save and add another".
  bool _another = false;
  int _round = 0;

  List<TextEditingController> get _typed => [
    _barcode,
    _name,
    _price,
    _grams,
    _pieceWeight,
  ];

  /// The grams the price pays for: null by the piece, 0 until it is written.
  int? get _portionGrams => switch (_unit) {
    SaleUnit.piece => null,
    SaleUnit.kg => _weight ?? int.tryParse(_grams.text) ?? 0,
  };

  /// The photo the product has, or comes with from the catalog.
  String? get _photoUrl => widget.product?.photoUrl ?? _fromCatalog?.imageUrl;

  MenuItemDraft get _draft => MenuItemDraft(
    restaurantId: widget.place.id,
    id: widget.product?.id,
    name: _name.text.trim(),
    price: int.tryParse(_price.text),
    unit: _unit,
    portionGrams: _portionGrams,
    weightGrams: _unit == SaleUnit.piece
        ? int.tryParse(_pieceWeight.text) ?? MenuItemDraft.notWeighed
        : null,
    storeCategoryId: _categoryId,
    barcode: _barcode.text,
    catalogProductId: _fromCatalog?.id,
    photo: _photo,
    withoutPhoto: _photo == null && _photoRemoved && _photoUrl != null,
  );

  @override
  void initState() {
    super.initState();
    _start = _draft;
    for (final typed in _typed) {
      typed.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _typing?.cancel();
    for (final typed in _typed) {
      typed.dispose();
    }
    super.dispose();
  }

  void _add(ProductFormEvent event) =>
      context.read<ProductFormBloc>().add(event);

  /// Looks in the catalog, for a new product only, once the typing stops.
  void _afterTyping(VoidCallback look) {
    _typing?.cancel();
    if (widget.product != null) return;
    _typing = Timer(const Duration(milliseconds: 500), look);
  }

  void _onBarcode(String digits) => _afterTyping(
    () => _barcodeLengths.contains(digits.length)
        ? _findBarcode()
        // What was said of the one before it goes
        : _add(const SearchCatalogEvent('')),
  );

  void _onScanned(String digits) {
    _typing?.cancel();
    _barcode.text = digits;
    if (widget.product == null) _findBarcode();
  }

  void _findBarcode() {
    // Another barcode than the chosen product's is another product's
    if (_fromCatalog case CatalogProduct(
      :final name,
      :final barcode?,
    ) when barcode != _barcode.text) {
      if (_name.text == name) _name.clear();
      _leaveCatalog();
    }
    _add(FindBarcodeEvent(_barcode.text));
  }

  /// Another product than the one chosen in the catalog: its weight goes with
  /// it.
  void _leaveCatalog() {
    if (_pieceWeight.text == '${_fromCatalog!.weightGrams}') {
      _pieceWeight.clear();
    }
    setState(() => _fromCatalog = null);
  }

  /// A name emptied leaves the catalog's product it came from, and its
  /// barcode.
  void _onName(String typed) {
    if (typed.isEmpty && _fromCatalog != null) {
      if (_barcode.text == _fromCatalog!.barcode) _barcode.clear();
      _leaveCatalog();
    }
    if (_fromCatalog == null) {
      _afterTyping(() => _add(SearchCatalogEvent(typed.trim())));
    }
  }

  void _choose(CatalogProduct product) {
    _typing?.cancel();
    setState(() {
      _fromCatalog = product;
      _photoRemoved = false;
      _name.text = product.name;
      if (_barcode.text.isEmpty) _barcode.text = product.barcode ?? '';
      _unit = product.unit;
      if (product.weightGrams case final grams?) _pieceWeight.text = '$grams';
      _categoryId = product.storeCategoryId ?? _categoryId;
    });
    _add(const SearchCatalogEvent(''));
  }

  void _save({bool another = false}) {
    _typing?.cancel();
    _another = another;
    _add(SaveProductEvent(_draft));
  }

  void _onState(BuildContext context, ProductFormState state) {
    final l10n = AppLocalizations.of(context)!;
    if (state.actionFailure case final failure?) {
      ErrorSnackBar.show(context, failure);
    }
    if (state.found case final found?) _choose(found);
    if (state.saved == null && !state.isDeleted) return;
    ErrorSnackBar.showConfirmation(
      context,
      state.isDeleted ? l10n.productDeleted : l10n.productSaved,
    );
    if (_another) {
      setState(_startAnother);
    } else {
      Navigator.of(context).pop((product: state.saved));
    }
  }

  /// An empty form for the next product, but for its kind of shops and its
  /// category.
  void _startAnother() {
    for (final typed in _typed) {
      typed.clear();
    }
    _unit = SaleUnit.piece;
    _weight = 1000;
    _fromCatalog = null;
    _photo = null;
    _photoRemoved = false;
    _start = _draft;
    _round++;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final product = widget.product;

    return BlocConsumer<ProductFormBloc, ProductFormState>(
      listener: _onState,
      builder: (context, state) => MenuForm(
        title: product == null ? l10n.addProduct : l10n.editProduct,
        hasChanges: _draft != _start,
        isSaving: state.isSaving,
        round: _round,
        onSave: _save,
        onSaveAndAddAnother: product == null
            ? () => _save(another: true)
            : null,
        deletion: product == null
            ? null
            : MenuDeletion(
                title: l10n.deleteProduct,
                question: l10n.deleteItemQuestion(product.name),
                onConfirmed: () => _add(
                  DeleteProductEvent((
                    restaurantId: widget.place.id,
                    id: product.id,
                  )),
                ),
              ),
        fields: [
          ..._whatItIs(l10n, state),
          const SizedBox(height: 16),
          ProductCategoryFields(
            kindId: _kindId,
            categoryId: _categoryId,
            onChosen: (kindId, categoryId) => setState(() {
              _kindId = kindId;
              _categoryId = categoryId;
            }),
          ),
          const SizedBox(height: 24),
          ..._howItIsSold(l10n),
        ],
      ),
    );
  }

  /// Its photo, its barcode and its name, with what the catalog knows.
  List<Widget> _whatItIs(AppLocalizations l10n, ProductFormState state) => [
    ProductPhotoField(
      photo: _photo,
      url: _photoRemoved ? null : _photoUrl,
      onChanged: (photo) => setState(() {
        _photo = photo;
        _photoRemoved = photo == null;
      }),
    ),
    const SizedBox(height: 16),
    TextFormField(
      key: const ValueKey('product.barcode'),
      controller: _barcode,
      onChanged: _onBarcode,
      maxLength: 14,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(
        labelText: l10n.barcodeOptional,
        helperText: state.isUnknownBarcode
            ? l10n.barcodeUnknown
            : l10n.barcodeHint,
        prefixIcon: ScanBarcodeButton.forField(onScanned: _onScanned),
        counterText: '',
        border: const OutlineInputBorder(),
      ),
    ),
    const SizedBox(height: 16),
    TextFormField(
      key: const ValueKey('product.name'),
      controller: _name,
      onChanged: _onName,
      autofocus: _round > 0,
      maxLength: 255,
      textInputAction: TextInputAction.next,
      // Room for the catalog's products between the name and the keyboard
      scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 240),
      decoration: InputDecoration(
        labelText: l10n.productName,
        counterText: '',
        border: const OutlineInputBorder(),
        suffixIcon: _name.text.isEmpty
            ? null
            : IconButton(
                tooltip: l10n.clearName,
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _name.clear();
                  _onName('');
                },
              ),
      ),
      validator: (typed) =>
          (typed ?? '').trim().isEmpty ? l10n.productNameRequired : null,
    ),
    if (_fromCatalog != null)
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 20,
              color: ThemeColors.success(context),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(l10n.chosenFromCatalog)),
          ],
        ),
      )
    else if (state.suggestions.isNotEmpty)
      CatalogSuggestions(products: state.suggestions, onChosen: _choose),
  ];

  /// By the piece or by weight, and the price of that.
  List<Widget> _howItIsSold(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final grams = _portionGrams;
    final price = int.tryParse(_price.text) ?? 0;
    final priceLabel = grams == null
        ? l10n.priceOfOnePiece
        : l10n.priceOfWeight(grams == 0 ? '…' : weightText(l10n, grams));

    return [
      Text(l10n.howItIsSold, style: theme.textTheme.titleSmall),
      const SizedBox(height: 8),
      SegmentedButton<SaleUnit>(
        segments: [
          ButtonSegment(value: SaleUnit.piece, label: Text(l10n.soldByPiece)),
          ButtonSegment(value: SaleUnit.kg, label: Text(l10n.soldByWeight)),
        ],
        selected: {_unit},
        onSelectionChanged: (chosen) => setState(() => _unit = chosen.single),
      ),
      if (_unit == SaleUnit.piece) ...[
        const SizedBox(height: 16),
        WeightField(
          key: const ValueKey('product.weight'),
          controller: _pieceWeight,
        ),
      ],
      if (_unit == SaleUnit.kg) ...[
        const SizedBox(height: 16),
        Text(l10n.weightSold, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final weight in [..._weights, null])
              ChoiceChip(
                label: Text(
                  weight == null ? l10n.otherWeight : weightText(l10n, weight),
                ),
                selected: weight == _weight,
                onSelected: (_) => setState(() => _weight = weight),
              ),
          ],
        ),
        if (_weight == null) ...[
          const SizedBox(height: 12),
          WholeNumberField(
            key: const ValueKey('product.grams'),
            controller: _grams,
            label: l10n.weightInGrams,
            max: 25000,
            refusal: l10n.weightInvalid,
            autofocus: _grams.text.isEmpty,
          ),
        ],
        const SizedBox(height: 4),
        Text(
          l10n.weightSoldHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
      const SizedBox(height: 24),
      WholeNumberField(
        key: const ValueKey('product.price'),
        controller: _price,
        label: '$priceLabel (${l10n.currency})',
        helper: grams == null || grams == 0 || grams == 1000 || price == 0
            ? null
            : kilogramPriceText(l10n, price, grams),
        max: 99999,
        refusal: l10n.wholePriceRequired,
      ),
    ];
  }
}
