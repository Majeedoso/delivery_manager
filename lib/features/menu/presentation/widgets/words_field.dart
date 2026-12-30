import 'package:flutter/material.dart';

/// The words of a dish, its ingredients or its search words: typed one at a
/// time, each then a chip that can be taken off.
class WordsField extends StatelessWidget {
  /// Names the field, and with `.add` its button.
  final String identifier;
  final String label;
  final String? hint;
  final String addLabel;

  /// The word being typed.
  final TextEditingController controller;
  final List<String> words;
  final ValueChanged<List<String>> onChanged;

  const WordsField({
    super.key,
    required this.identifier,
    required this.label,
    this.hint,
    required this.addLabel,
    required this.controller,
    required this.words,
    required this.onChanged,
  });

  /// [words] with the one still in its field, unless it is there already.
  static List<String> withTyped(
    List<String> words,
    TextEditingController controller,
  ) => {
    ...words,
    if (controller.text.trim() case final typed when typed.isNotEmpty) typed,
  }.toList();

  void _add() {
    onChanged(withTyped(words, controller));
    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                key: ValueKey(identifier),
                controller: controller,
                maxLength: 255,
                decoration: InputDecoration(
                  labelText: label,
                  helperText: hint,
                  counterText: '',
                  border: const OutlineInputBorder(),
                ),
                onSubmitted: (_) => _add(),
              ),
            ),
            const SizedBox(width: 4),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Semantics(
                identifier: '$identifier.add',
                container: true,
                child: IconButton(
                  key: ValueKey('$identifier.add'),
                  tooltip: addLabel,
                  icon: Icon(
                    Icons.add_circle,
                    color: Theme.of(context).colorScheme.primary,
                    size: 32,
                  ),
                  onPressed: _add,
                ),
              ),
            ),
          ],
        ),
        if (words.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final word in words)
                Chip(
                  label: Text(word),
                  onDeleted: () => onChanged([
                    for (final other in words)
                      if (other != word) other,
                  ]),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
