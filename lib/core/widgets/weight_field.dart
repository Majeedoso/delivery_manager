import 'package:delivery_manager/core/services/public_settings_service.dart';
import 'package:delivery_manager/core/services/services_locator.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// What one dish or product weighs, in grams (the owner's ask, 2026-12-31): an
/// order goes only to the drivers who can carry it. While the manager limits
/// what they carry, the server saves none without its weight; before, it may
/// stay empty. The same file in the Restaurant, Store and Manager apps.
class WeightField extends StatelessWidget {
  final TextEditingController controller;

  const WeightField({super.key, required this.controller});

  /// The server's own: 100 kg.
  static const _most = 100000;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isRequired = sl<PublicSettingsService>().limitsWeight;
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter('$_most'.length),
      ],
      decoration: InputDecoration(
        labelText: isRequired ? l10n.weightInGrams : l10n.weightInGramsOptional,
        helperText: l10n.itemWeightHint,
      ),
      validator: (typed) {
        final text = typed ?? '';
        if (text.isEmpty && !isRequired) return null;
        final grams = int.tryParse(text) ?? 0;
        return grams < 1 || grams > _most ? l10n.itemWeightInvalid : null;
      },
    );
  }
}
