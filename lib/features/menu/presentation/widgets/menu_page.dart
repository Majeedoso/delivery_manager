import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:flutter/material.dart';

/// The app bar of the menu's pages.
AppBar menuAppBar(
  BuildContext context,
  String title, {
  List<Widget> actions = const [],
}) => AppBar(
  // Smaller beside the icons, never too small to read: a longer name ends in "…"
  title: FittedBox(
    fit: BoxFit.scaleDown,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 240),
      child: Text(title),
    ),
  ),
  actions: actions,
  backgroundColor: Theme.of(context).brightness == Brightness.dark
      ? Colors.black
      : ThemeColors.brandOrange,
  foregroundColor: Colors.white,
  elevation: 0,
);

/// The + of a list, over its last card.
class MenuAddButton extends StatelessWidget {
  final String tooltip;
  final VoidCallback onPressed;

  const MenuAddButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    identifier: 'menu.new',
    container: true,
    child: FloatingActionButton(
      onPressed: onPressed,
      backgroundColor: ThemeColors.brandOrange,
      tooltip: tooltip,
      child: const Icon(Icons.add, color: Colors.white),
    ),
  );
}
