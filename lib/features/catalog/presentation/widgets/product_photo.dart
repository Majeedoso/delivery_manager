import 'package:flutter/material.dart';

/// A product's photo in a square, whole; its [icon] when it has none.
class ProductPhoto extends StatelessWidget {
  final String? url;
  final double size;
  final IconData icon;

  const ProductPhoto({
    super.key,
    required this.url,
    required this.size,
    this.icon = Icons.shopping_basket_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final noPhoto = Icon(
      icon,
      size: size / 2,
      color: colors.outline,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: size,
        height: size,
        color: colors.surfaceContainerHighest,
        child: switch (url) {
          final url? => Image.network(
            url,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => noPhoto,
          ),
          null => noPhoto,
        },
      ),
    );
  }
}
