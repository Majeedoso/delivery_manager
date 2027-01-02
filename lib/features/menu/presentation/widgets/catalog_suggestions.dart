import 'package:delivery_manager/features/catalog/domain/entities/catalog_product.dart';
import 'package:delivery_manager/features/catalog/presentation/widgets/product_photo.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// The catalog's products that match the name being typed: a tap chooses one.
class CatalogSuggestions extends StatelessWidget {
  final List<CatalogProduct> products;
  final ValueChanged<CatalogProduct> onChosen;

  const CatalogSuggestions({
    super.key,
    required this.products,
    required this.onChosen,
  });

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(top: 8),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            AppLocalizations.of(context)!.fromTheCatalog,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        for (final product in products)
          ListTile(
            leading: ProductPhoto(url: product.ownPhotoUrl, size: 40),
            title: Text(product.label),
            onTap: () => onChosen(product),
          ),
      ],
    ),
  );
}
