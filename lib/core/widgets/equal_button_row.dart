import 'package:flutter/material.dart';

/// Buttons side by side, in a card or at the foot of a dialog, all the same
/// width and the same height, even when one label takes two lines (the
/// owner's rule for every app, 2026-11-21). A text button among them is
/// outlined, so its size shows like the others'.
///
/// The accepting button comes first: on the left in English and French, on
/// the right in Arabic (the owner's rule, 2026-12-08). Never force the row's
/// direction.
class EqualButtonRow extends StatelessWidget {
  const EqualButtonRow({super.key, required this.children, this.spacing = 12});

  /// The buttons; a gap (an empty SizedBox, a Spacer) or an Expanded or
  /// Flexible around a button, as rows used to have, is taken care of.
  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final buttons = [
      for (final child in children)
        if (child is Flexible)
          child.child
        else if (!(child is SizedBox && child.child == null) && child is! Spacer)
          child,
    ];
    final theme = Theme.of(context);
    // What the longest word ("Notifications") leaves of its half of a dialog:
    // 1 on a 360-wide phone, 6 on a 411-wide one. The theme's 24 broke
    // "Confirm" in two
    final side = (MediaQuery.sizeOf(context).width / 10 - 35).clamp(1.0, 24.0);
    final room = ButtonStyle(
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: side, vertical: 12),
      ),
      foregroundBuilder: (_, _, label) => DefaultTextStyle.merge(
        textAlign: TextAlign.center,
        child: label!,
      ),
    );
    final outlined = TextButton.styleFrom(
      minimumSize: const Size(0, 48),
      side: BorderSide(color: theme.colorScheme.outline),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ).merge(theme.textButtonTheme.style);
    return Theme(
      data: theme.copyWith(
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: room.merge(theme.elevatedButtonTheme.style),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: room.merge(theme.filledButtonTheme.style),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: room.merge(theme.outlinedButtonTheme.style),
        ),
        textButtonTheme: TextButtonThemeData(style: room.merge(outlined)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < buttons.length; i++) ...[
              if (i > 0) SizedBox(width: spacing),
              Expanded(child: buttons[i]),
            ],
          ],
        ),
      ),
    );
  }
}
