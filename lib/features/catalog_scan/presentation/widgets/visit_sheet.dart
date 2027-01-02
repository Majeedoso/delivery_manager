import 'package:clock/clock.dart';
import 'package:delivery_manager/core/utils/uuid.dart';
import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/widgets/check_labels.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Where the person is, said once for all the products checked there; then
/// what was done. It closes with the visit as it is to be written, with
/// nothing when it is left.
class VisitSheet extends StatefulWidget {
  /// The one that goes on; null to start one.
  final ShopVisit? visit;
  final VisitSummary? summary;

  const VisitSheet({super.key, this.visit, this.summary});

  @override
  State<VisitSheet> createState() => _VisitSheetState();
}

class _VisitSheetState extends State<VisitSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _place = TextEditingController(text: widget.visit?.place);
  late final _city = TextEditingController(text: widget.visit?.city);
  late final _address = TextEditingController(text: widget.visit?.address);
  late final _note = TextEditingController(text: widget.visit?.note);

  @override
  void dispose() {
    for (final typed in [_place, _city, _address, _note]) {
      typed.dispose();
    }
    super.dispose();
  }

  void _close({DateTime? finishedAt}) {
    if (!_formKey.currentState!.validate()) return;
    final visit =
        widget.visit ??
        ShopVisit(uuid: newUuid(), place: '', startedAt: clock.now());
    Navigator.of(context).pop(
      visit.copyWith(
        place: _place.text.trim(),
        city: _city.text.trim(),
        address: _address.text.trim(),
        note: _note.text.trim(),
        finishedAt: finishedAt,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final visit = widget.visit;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.visit, style: Theme.of(context).textTheme.titleLarge),
              if (visit != null) ..._summary(l10n, visit),
              // (the server's own lengths)
              _text(
                'place',
                _place,
                l10n.visitPlace,
                longest: 120,
                validator: (typed) => (typed ?? '').trim().isEmpty
                    ? l10n.visitPlaceRequired
                    : null,
              ),
              _text('city', _city, l10n.cityOptional, longest: 80),
              _text('address', _address, l10n.addressOptional, longest: 255),
              _text('note', _note, l10n.noteOptional, longest: 500),
              const SizedBox(height: 16),
              if (visit == null)
                FilledButton(onPressed: _close, child: Text(l10n.startVisit))
              else
                EqualButtonRow(
                  children: [
                    FilledButton(
                      onPressed: () => _close(finishedAt: clock.now()),
                      child: Text(l10n.finishVisit),
                    ),
                    TextButton(onPressed: _close, child: Text(l10n.save)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _text(
    String field,
    TextEditingController controller,
    String label, {
    required int longest,
    FormFieldValidator<String>? validator,
  }) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: TextFormField(
      key: ValueKey('visit.$field'),
      controller: controller,
      textInputAction: TextInputAction.next,
      inputFormatters: [LengthLimitingTextInputFormatter(longest)],
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: validator,
    ),
  );

  List<Widget> _summary(AppLocalizations l10n, ShopVisit visit) {
    final summary = widget.summary ?? const VisitSummary();
    int count(CheckResult result) => summary.results[result] ?? 0;
    return [
      for (final (label, number) in [
        (l10n.visitScanned, visit.scanned),
        for (final result in CheckResult.values)
          if (result != CheckResult.removed || count(result) > 0)
            (checkCountText(l10n, result), count(result)),
        (l10n.photosTaken, summary.photos),
        (l10n.toSend, summary.waiting),
      ])
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              Expanded(child: Text(label)),
              const SizedBox(width: 12),
              Text(
                '$number',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
    ];
  }
}
