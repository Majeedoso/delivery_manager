import 'dart:io';

import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/product_form_page.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_event.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/scan_state.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Corrects a product in a shop, or adds one. It closes once the phone has the
/// check, with or without internet.
class ShopProductScreen extends StatefulWidget {
  /// The product to correct; null for a new one.
  final CatalogProduct? product;

  /// The one read for a new product; empty for one that has none.
  final String barcode;

  /// The product's photo that waits on the phone to be sent.
  final File? photo;

  const ShopProductScreen({
    super.key,
    this.product,
    this.barcode = '',
    this.photo,
  });

  @override
  State<ShopProductScreen> createState() => _ShopProductScreenState();
}

class _ShopProductScreenState extends State<ShopProductScreen> {
  bool _isSaving = false;
  late CatalogDraft _draft;

  void _save(CatalogDraft draft, {bool isAnother = false}) {
    setState(() => _isSaving = true);
    _draft = draft;
    context.read<ScanBloc>().add(SaveDraftEvent(draft, isAnother: isAnother));
  }

  void _onState(BuildContext context, ScanState state) {
    if (state.hasFailed) {
      setState(() => _isSaving = false);
      ErrorSnackBar.show(context, AppLocalizations.of(context)!.notKeptOnPhone);
    } else if (state.twin case final twin?) {
      _ask(twin);
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _ask(CatalogProduct twin) async {
    final isSame = await showDialog<bool>(
      context: context,
      builder: (context) => _TwinQuestion(twin: twin, barcode: _draft.barcode),
    );
    if (!mounted) return;
    switch (isSame) {
      case true:
        _save(_draft.onto(twin));
      case false:
        _save(_draft, isAnother: true);
      case null:
        setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<ScanBloc, ScanState>(
    listenWhen: (before, now) =>
        now.hasFailed || now.twin != null || before.kept != now.kept,
    listener: _onState,
    builder: (context, state) => ProductFormPage(
      product: widget.product,
      categories: state.desk?.categories ?? const [],
      kinds: state.desk?.kinds ?? const [],
      barcode: widget.barcode,
      categoryId: state.categoryId,
      waitingPhoto: widget.photo,
      isInShop: true,
      isSaving: _isSaving,
      onSave: _save,
    ),
  );
}

/// Whether the new product is the one of the catalog that reads the same.
class _TwinQuestion extends StatelessWidget {
  final CatalogProduct twin;

  /// The new product's.
  final String barcode;

  const _TwinQuestion({required this.twin, required this.barcode});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final replaced = barcode.isEmpty ? null : twin.barcode;
    return AlertDialog(
      title: Text(l10n.sameProductQuestion),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.twinInCatalog(twin.label)),
          if (replaced != null) ...[
            const SizedBox(height: 8),
            Text(l10n.twinBarcodeReplaced(replaced)),
          ],
        ],
      ),
      actions: [
        EqualButtonRow(
          children: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.sameProduct),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.anotherProduct),
            ),
          ],
        ),
      ],
    );
  }
}
