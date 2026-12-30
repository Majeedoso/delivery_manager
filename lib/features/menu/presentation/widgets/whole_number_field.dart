import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A price, a time or a weight: a whole number from 1 to [max].
class WholeNumberField extends StatelessWidget {
  final TextEditingController controller;
  final String label;

  /// What the number typed comes to.
  final String? helper;
  final int max;

  /// Said under any other number, and under none.
  final String refusal;
  final bool autofocus;

  const WholeNumberField({
    super.key,
    required this.controller,
    required this.label,
    this.helper,
    required this.max,
    required this.refusal,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    autofocus: autofocus,
    maxLength: '$max'.length,
    keyboardType: TextInputType.number,
    textInputAction: TextInputAction.next,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    decoration: InputDecoration(
      labelText: label,
      helperText: helper,
      counterText: '',
      border: const OutlineInputBorder(),
    ),
    validator: (typed) {
      final number = int.tryParse(typed ?? '') ?? 0;
      return number < 1 || number > max ? refusal : null;
    },
  );
}
