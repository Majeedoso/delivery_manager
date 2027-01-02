import 'dart:io';

import 'package:flutter/material.dart';

/// A product's photo in a square, whole; its [icon] when it has none.
class ProductPhoto extends StatelessWidget {
  /// One that is on this phone only, over [url].
  final File? photo;
  final String? url;
  final double size;
  final IconData icon;

  const ProductPhoto({
    super.key,
    this.photo,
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
        child: switch ((photo, url)) {
          (final photo?, _) => Image.file(photo, fit: BoxFit.contain),
          (_, final url?) => Image.network(
            url,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => noPhoto,
          ),
          _ => noPhoto,
        },
      ),
    );
  }
}
