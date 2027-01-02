import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/catalog_labels.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/product_photo.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';
import 'package:delivery_manager/features/catalog_scan/domain/repository/base_catalog_review_repository.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/review_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/widgets/check_labels.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// One check, whole: what it changed, by whom, when and where, and what was
/// decided. On one that waits, the catalog beside what the person wrote, and a
/// manager takes the fields ticked, or refuses it. It closes with true once it
/// is decided, here or by someone else.
class CatalogCheckScreen extends StatefulWidget {
  final CatalogCheck check;

  /// To name the category it gives.
  final List<StoreCategory> categories;

  const CatalogCheckScreen({
    super.key,
    required this.check,
    required this.categories,
  });

  @override
  State<CatalogCheckScreen> createState() => _CatalogCheckScreenState();
}

class _CatalogCheckScreenState extends State<CatalogCheckScreen> {
  final _note = TextEditingController();
  late final _ticked = {...widget.check.fields};

  CatalogCheck get _check => widget.check;
  bool get _waits => _check.state == CheckState.waiting;

  TextStyle? get _small => Theme.of(context).textTheme.bodySmall;
  TextStyle? get _bold => _small?.copyWith(fontWeight: FontWeight.bold);
  TextStyle? get _quiet =>
      _small?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _decide({required bool isTaken}) {
    final isWhole = _ticked.length == _check.fields.length;
    context.read<ReviewBloc>().add(
      DecideCheckEvent(
        isTaken: isTaken,
        fields: isTaken && !isWhole
            ? [..._check.fields.where(_ticked.contains)]
            : null,
        note: _note.text.trim(),
      ),
    );
  }

  void _onState(BuildContext context, ReviewState state) {
    final l10n = AppLocalizations.of(context)!;
    if (state.failure case final failure?) {
      ErrorSnackBar.show(context, failure.message);
      if (failure.errorCode != BaseCatalogReviewRepository.decidedAlready) {
        return;
      }
    } else if (state.decided case final decided?) {
      ErrorSnackBar.showConfirmation(
        context,
        decided.state == CheckState.refused ? l10n.checkLeft : l10n.checkTaken,
      );
    } else {
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.oneCheck),
        backgroundColor: isDark ? Colors.black : ThemeColors.brandOrange,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ..._head(l10n),
            const SizedBox(height: 8),
            for (final field in _check.fields)
              _waits ? _choice(l10n, field) : _change(l10n, field),
            if (_waits) ...[
              const SizedBox(height: 16),
              TextField(
                controller: _note,
                // (the server's own length)
                inputFormatters: [LengthLimitingTextInputFormatter(500)],
                maxLines: null,
                decoration: InputDecoration(
                  labelText: l10n.noteOptional,
                  border: const OutlineInputBorder(),
                ),
              ),
            ] else
              ..._decision(l10n),
          ],
        ),
      ),
      bottomNavigationBar: _waits
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: BlocConsumer<ReviewBloc, ReviewState>(
                  listener: _onState,
                  builder: (context, state) {
                    final isFree = !state.isDeciding;
                    // (one that takes a product off has nothing to tick)
                    final hasOne = _ticked.isNotEmpty || _check.fields.isEmpty;
                    return EqualButtonRow(
                      children: [
                        FilledButton(
                          onPressed: isFree && hasOne
                              ? () => _decide(isTaken: true)
                              : null,
                          child: Text(l10n.accept),
                        ),
                        TextButton(
                          onPressed: isFree
                              ? () => _decide(isTaken: false)
                              : null,
                          child: Text(l10n.reject),
                        ),
                      ],
                    );
                  },
                ),
              ),
            )
          : null,
    );
  }

  /// The product, what was found, by whom, when and where, and why it waits.
  List<Widget> _head(AppLocalizations l10n) {
    final removal = ProductRemoval.values
        .where((removal) => removal.key == _check.after['removal'])
        .firstOrNull;
    final result = checkResultText(l10n, _check.result);
    return [
      Row(
        children: [
          ProductPhoto(url: _check.product?.imageUrl, size: 72),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _check.label.isEmpty ? l10n.withoutName : _check.label,
                  style: _bold,
                ),
                if (_check.barcode case final barcode?)
                  Text(barcode, style: _quiet),
                const SizedBox(height: 4),
                Text(
                  removal == null
                      ? result
                      : '$result: ${productRemovalText(l10n, removal)}',
                  style: _small,
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      if (_check.by case final by?) Text(by, style: _quiet),
      Text(checkTimeText(l10n, _check.checkedAt), style: _quiet),
      if (_check.shop case final shop?) Text(shop, style: _quiet),
      if (_check.note case final note?) ...[
        const SizedBox(height: 8),
        Text(note, style: _small),
      ],
      if (_waits) ...[
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _check.isOpposed ? l10n.changedMeanwhile : l10n.waitsForManager,
                style: _small,
              ),
            ),
          ],
        ),
      ],
    ];
  }

  /// A field of a check that waits: the catalog's beside the person's.
  Widget _choice(AppLocalizations l10n, String field) {
    final now = _check.now(field);
    final wanted = _check.after[field];
    String said(Object? value) =>
        checkValueText(l10n, field, value, widget.categories);
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      value: _ticked.contains(field),
      onChanged: (isTicked) => setState(
        () => isTicked! ? _ticked.add(field) : _ticked.remove(field),
      ),
      title: Text(checkFieldText(l10n, field), style: _quiet),
      subtitle: field == 'image_url'
          ? _photos(now, wanted)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.catalogSays(said(now)), style: _small),
                Text(l10n.checkSays(said(wanted)), style: _bold),
              ],
            ),
    );
  }

  /// A field of a check that is decided: what it became, what it was.
  Widget _change(AppLocalizations l10n, String field) {
    final before = _check.before[field];
    final isTaken =
        _check.state == CheckState.refused ||
        (_check.taken?.contains(field) ?? true);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(checkFieldText(l10n, field), style: _quiet),
      subtitle: field == 'image_url'
          ? _photos(before, _check.after[field])
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  checkValueText(
                    l10n,
                    field,
                    _check.after[field],
                    widget.categories,
                  ),
                  style: _bold,
                ),
                if ((before ?? '') != '')
                  Text(
                    l10n.valueBefore(
                      checkValueText(l10n, field, before, widget.categories),
                    ),
                    style: _small,
                  ),
              ],
            ),
      trailing: isTaken ? null : Text(l10n.notTaken),
    );
  }

  /// The one it had, then the one it gets.
  Widget _photos(Object? before, Object? after) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      children: [
        ProductPhoto(url: before as String?, size: 96),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Icon(Icons.arrow_forward),
        ),
        ProductPhoto(url: after as String?, size: 96),
      ],
    ),
  );

  List<Widget> _decision(AppLocalizations l10n) {
    final by = _check.decidedBy;
    final at = _check.decidedAt;
    if (by == null || at == null) return const [];
    final when = checkTimeText(l10n, at);
    return [
      const SizedBox(height: 16),
      Text(
        _check.state == CheckState.refused
            ? l10n.checkRefusedBy(by, when)
            : l10n.checkAcceptedBy(by, when),
        style: _small,
      ),
      if (_check.decisionNote case final note?) ...[
        const SizedBox(height: 4),
        Text(note, style: _small),
      ],
    ];
  }
}
