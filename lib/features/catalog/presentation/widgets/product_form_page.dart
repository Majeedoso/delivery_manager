import 'dart:io';

import 'package:delivery_manager/core/theme/theme.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/utils/barcode.dart';
import 'package:delivery_manager/core/utils/product_size.dart';
import 'package:delivery_manager/core/widgets/scan_barcode_button.dart';
import 'package:delivery_manager/core/widgets/search_dropdown.dart';
import 'package:delivery_manager/core/widgets/unsaved_changes_dialog.dart';
import 'package:delivery_manager/core/widgets/weight_field.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/catalog_labels.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/product_photo_field.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The form of a product of the shops' catalog: a photo, what its package
/// says, its category, how it is sold, its weight, its barcode and where it
/// stands; never a price, each shop sets its own. The page that opened it
/// sends what it gives to [onSave], and closes it.
class ProductFormPage extends StatefulWidget {
  /// The product to edit; null for a new one.
  final CatalogProduct? product;

  /// The categories to choose from, and the kinds of shops that name some.
  final List<StoreCategory> categories;
  final List<Kind> kinds;

  /// The kind the categories open on.
  final int? kindId;

  /// What a new product has already: the barcode read, the last category.
  final String barcode;
  final int? categoryId;

  /// The product's photo that waits on the phone to be sent.
  final File? waitingPhoto;

  /// In a shop, with the product in one's hand: what is written is verified,
  /// its photo is taken at once, nothing asks what it weighs, and Save stays
  /// in sight.
  final bool isInShop;

  /// Beside the title.
  final List<Widget> actions;

  final ValueChanged<CatalogDraft> onSave;
  final bool isSaving;

  /// What the form closes with when it is left without saving.
  final Object? leaveWith;

  const ProductFormPage({
    super.key,
    this.product,
    this.categories = const [],
    this.kinds = const [],
    this.kindId,
    this.barcode = '',
    this.categoryId,
    this.waitingPhoto,
    this.isInShop = false,
    this.actions = const [],
    required this.onSave,
    this.isSaving = false,
    this.leaveWith,
  });

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.product?.name);
  late final _brand = TextEditingController(text: widget.product?.brand);
  late final _size = TextEditingController(text: widget.product?.size);
  late final _nameAr = TextEditingController(text: widget.product?.nameAr);
  late final _barcode = TextEditingController(
    text: widget.product?.barcode ?? widget.barcode,
  );
  late final _weight = TextEditingController(
    text: widget.product?.weightGrams?.toString(),
  );
  late SaleUnit _unit = widget.product?.unit ?? SaleUnit.piece;
  late int? _categoryId = widget.product?.storeCategoryId ?? widget.categoryId;
  late int? _kindId = widget.kindId;
  File? _photo;
  bool _photoRemoved = false;

  /// One to finish is opened to be finished.
  late ProductStatus _status = switch (widget.product?.status) {
    null || ProductStatus.toFinish => ProductStatus.verified,
    _ when widget.isInShop => ProductStatus.verified,
    final status => status,
  };
  ProductRemoval? _removal;

  /// What the size says it weighs: written in the weight while that one is
  /// empty or came from it.
  late String _weightOfSize = _gramsOfSize();

  /// What the form opened on: leaving asks first once it holds anything else.
  late final CatalogDraft _start;

  List<TextEditingController> get _typed => [
    _name,
    _brand,
    _size,
    _nameAr,
    _barcode,
    _weight,
  ];

  /// The photo the product has, until it is removed.
  String? get _photoUrl => _photoRemoved ? null : widget.product?.imageUrl;

  bool get _isTakenOff =>
      _status == ProductStatus.removed &&
      widget.product?.status != ProductStatus.removed;

  /// One put aside or taken off is known by its barcode.
  bool get _needsName =>
      _status == ProductStatus.verified ||
      _status == ProductStatus.imported ||
      _barcode.text.isEmpty;

  CatalogDraft get _draft => CatalogDraft(
    shown: widget.product,
    status: _status,
    removal: _isTakenOff ? _removal : null,
    name: _name.text.trim(),
    brand: _brand.text.trim(),
    size: writeSize(_size.text),
    nameAr: _nameAr.text.trim(),
    unit: _unit,
    // The shops choose the portion of one sold by weight
    weightGrams: _unit == SaleUnit.piece ? int.tryParse(_weight.text) : null,
    barcode: cleanBarcode(_barcode.text) ?? _barcode.text,
    storeCategoryId: _categoryId,
    photo: _photo,
    withoutPhoto: _photo == null && _photoUrl != widget.product?.imageUrl,
  );

  @override
  void initState() {
    super.initState();
    _start = _draft;
    _size.addListener(_onSize);
    for (final typed in _typed) {
      typed.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final typed in _typed) {
      typed.dispose();
    }
    super.dispose();
  }

  String _gramsOfSize() => '${readSize(_size.text)?.grams ?? ''}';

  void _onSize() {
    final grams = _gramsOfSize();
    if (grams == _weightOfSize) return;
    if (_weight.text.isEmpty || _weight.text == _weightOfSize) {
      _weight.text = grams;
    }
    _weightOfSize = grams;
  }

  void _save() {
    final wrong = _formKey.currentState!.validateGranularly();
    if (wrong.isNotEmpty) {
      // The form is longer than a phone
      Scrollable.ensureVisible(
        wrong.first.context,
        alignment: 0.1,
        duration: const Duration(milliseconds: 300),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    widget.onSave(_draft);
  }

  Future<void> _askBeforeLeaving() async {
    final discard = await UnsavedChangesDialog.show(context, onSave: _save);
    if (mounted && discard == true) {
      Navigator.of(context).pop(widget.leaveWith);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final save = ElevatedButton(
      onPressed: widget.isSaving ? null : _save,
      style: MaterialTheme.getPrimaryButtonStyle(context),
      child: Text(l10n.save),
    );

    return PopScope(
      canPop: _draft == _start,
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
          actions: widget.actions,
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ..._fields(l10n),
                    if (!widget.isInShop) ...[const SizedBox(height: 24), save],
                  ],
                ),
              ),
            ),
            if (widget.isSaving)
              Positioned.fill(
                child: MaterialTheme.getFullPageLoadingOverlay(context),
              ),
          ],
        ),
        bottomNavigationBar: widget.isInShop
            ? SafeArea(
                child: Padding(padding: const EdgeInsets.all(16), child: save),
              )
            : null,
      ),
    );
  }

  List<Widget> _fields(AppLocalizations l10n) {
    final product = widget.product;
    final label = productLabel(
      _name.text.trim(),
      _brand.text.trim(),
      writeSize(_size.text),
    );

    return [
      ProductPhotoField(
        photo: _photo ?? widget.waitingPhoto,
        url: _photoUrl,
        opensCamera: widget.isInShop,
        canRemove: widget.isInShop ? _photo != null : null,
        onChanged: (photo) => setState(() {
          _photo = photo;
          // (in a shop, only the one just taken goes)
          _photoRemoved = photo == null && !widget.isInShop;
        }),
      ),
      if (product != null &&
          (_photo ?? widget.waitingPhoto) == null &&
          _photoUrl != null &&
          product.ownPhotoUrl == null)
        _note(l10n.officePhotoOnly, align: TextAlign.center),
      const SizedBox(height: 16),
      _text(
        'name',
        _name,
        l10n.productName,
        was: product?.name,
        hint: l10n.productNameHint,
        validator: (typed) => _needsName && (typed ?? '').trim().isEmpty
            ? l10n.productNameRequired
            : null,
      ),
      const SizedBox(height: 16),
      _text(
        'brand',
        _brand,
        l10n.brandOptional,
        was: product?.brand,
        longest: 80,
      ),
      const SizedBox(height: 16),
      _text(
        'size',
        _size,
        l10n.sizeOptional,
        was: product?.size,
        longest: 30,
        example: '500 g, 6 x 33 cl',
      ),
      if (label.isNotEmpty) _note(l10n.customersWillRead(label)),
      const SizedBox(height: 16),
      ..._category(l10n),
      const SizedBox(height: 24),
      ..._sale(l10n),
      const SizedBox(height: 24),
      TextFormField(
        key: const ValueKey('catalogProduct.barcode'),
        controller: _barcode,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          labelText: l10n.barcodeOptional,
          helperText:
              _before(product?.barcode, _barcode.text) ?? l10n.barcodeHint,
          prefixIcon: ScanBarcodeButton.forField(
            onScanned: (digits) => _barcode.text = digits,
          ),
          border: const OutlineInputBorder(),
        ),
        validator: (typed) {
          if ((typed ?? '').isEmpty) return null;
          return switch (cleanBarcode(typed!)) {
            null => l10n.barcodeNotRight,
            final code when isShopCode(code) => l10n.barcodeOfOneShop,
            _ => null,
          };
        },
      ),
      const SizedBox(height: 16),
      _text('nameAr', _nameAr, l10n.nameInArabicOptional, was: product?.nameAr),
      const SizedBox(height: 24),
      ..._standing(l10n),
    ];
  }

  Widget _text(
    String field,
    TextEditingController controller,
    String label, {
    required String? was,
    String? hint,
    String? example,
    // The server's own
    int longest = 255,
    FormFieldValidator<String>? validator,
  }) => TextFormField(
    key: ValueKey('catalogProduct.$field'),
    controller: controller,
    textInputAction: TextInputAction.next,
    inputFormatters: [LengthLimitingTextInputFormatter(longest)],
    decoration: InputDecoration(
      labelText: label,
      hintText: example,
      helperText: _before(was, controller.text) ?? hint,
      border: const OutlineInputBorder(),
    ),
    validator: validator,
  );

  /// Under what was just changed: what it said. Null while it says the same,
  /// and where nothing was written.
  String? _before(String? was, String typed) =>
      (was ?? '').isEmpty || was == typed.trim()
      ? null
      : AppLocalizations.of(context)!.valueBefore(was!);

  /// A line under a field.
  Widget _note(String text, {TextAlign? align}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
      child: Text(
        text,
        textAlign: align,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  /// A kind of shops, then one of its categories.
  List<Widget> _category(AppLocalizations l10n) {
    final language = Localizations.localeOf(context).languageCode;
    // Every kind while the product's category is not one of this kind's
    final kindId = _hasCategory(_kindId) ? _kindId : null;
    String? nameOf(int? id) => widget.categories
        .where((category) => category.id == id)
        .firstOrNull
        ?.nameIn(language);
    final before = _before(
      nameOf(widget.product?.storeCategoryId),
      nameOf(_categoryId) ?? '',
    );
    return [
      if (widget.kinds.isNotEmpty) ...[
        SearchDropdown(
          identifier: 'catalogProduct.kind',
          label: l10n.kindOfStore,
          chosen: kindId,
          choices: {
            null: l10n.allKinds,
            for (final kind in widget.kinds) kind.id: kind.nameIn(language),
          },
          alwaysShown: const {null},
          onChosen: (id) => setState(() {
            _kindId = id;
            if (!_hasCategory(id)) _categoryId = null;
          }),
        ),
        const SizedBox(height: 16),
      ],
      SearchDropdown(
        identifier: 'catalogProduct.category',
        label: l10n.storeCategory,
        // (one added by someone else since the list was read is not in it)
        chosen: _categoryId,
        choices: {
          for (final category in widget.categories)
            if (category.isOf(kindId)) category.id: category.nameIn(language),
        },
        onChosen: (id) => setState(() {
          _kindId = kindId;
          _categoryId = id;
        }),
        validator: (id) => id == null && _status == ProductStatus.verified
            ? l10n.storeCategoryRequired
            : null,
      ),
      if (before != null) _note(before),
    ];
  }

  /// This kind has the category chosen, or none is chosen yet.
  bool _hasCategory(int? kindId) =>
      _categoryId == null ||
      widget.categories.any(
        (category) => category.id == _categoryId && category.isOf(kindId),
      );

  List<Widget> _sale(AppLocalizations l10n) {
    final was = widget.product?.weightGrams;
    final before = was == null
        ? null
        : _before(weightText(l10n, was), switch (int.tryParse(_weight.text)) {
            final grams? => weightText(l10n, grams),
            null => '',
          });
    return [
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
      if (_unit == SaleUnit.piece) ...[
        const SizedBox(height: 16),
        WeightField(
          key: const ValueKey('catalogProduct.weight'),
          controller: _weight,
          // (no shop reads the others)
          isOptional: widget.isInShop || _status != ProductStatus.verified,
        ),
        if (before != null) _note(before),
      ],
    ];
  }

  /// Where the product stands, why it is taken off, and where it came from.
  List<Widget> _standing(AppLocalizations l10n) {
    final product = widget.product;
    return [
      Text(l10n.status, style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 8),
      _chips(
        {
          for (final status in ProductStatus.values)
            if (switch (status) {
              ProductStatus.imported =>
                product?.status == status && !widget.isInShop,
              ProductStatus.removed => product != null,
              _ => true,
            })
              status: productStatusText(l10n, status),
        },
        chosen: _status,
        onChosen: (status) => _status = status,
      ),
      if (_isTakenOff) ...[
        const SizedBox(height: 16),
        FormField<ProductRemoval>(
          validator: (_) => _removal == null ? l10n.removalRequired : null,
          builder: (field) => InputDecorator(
            decoration: InputDecoration(
              labelText: l10n.whyTakeItOff,
              errorText: field.errorText,
              border: const OutlineInputBorder(),
            ),
            child: _chips(
              {
                for (final removal in ProductRemoval.values)
                  removal: productRemovalText(l10n, removal),
              },
              chosen: _removal,
              onChosen: (removal) => _removal = removal,
            ),
          ),
        ),
      ],
      if (product?.source case final source?) ...[
        const SizedBox(height: 16),
        _note(l10n.productSource(productSourceText(l10n, source))),
      ],
      if (product?.verifiedAt case final verifiedAt?)
        _note(productVerifiedText(l10n, verifiedAt)),
    ];
  }

  Widget _chips<T>(
    Map<T, String> choices, {
    required T? chosen,
    required ValueChanged<T> onChosen,
  }) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final MapEntry(key: choice, value: label) in choices.entries)
        ChoiceChip(
          label: Text(label),
          selected: choice == chosen,
          onSelected: (_) => setState(() => onChosen(choice)),
        ),
    ],
  );
}
