import 'package:flutter/material.dart';

/// A product's photo in a square, whole; a basket when it has none.
class ProductPhoto extends StatelessWidget {
  final String? url;
  final double size;

  const ProductPhoto({super.key, required this.url, required this.size});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final basket = Icon(
      Icons.shopping_basket_outlined,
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
            errorBuilder: (_, _, _) => basket,
          ),
          null => basket,
        },
      ),
    );
  }
}
