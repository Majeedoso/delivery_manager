import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:delivery_manager/features/store_categories/domain/entities/store_category.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_bloc.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_event.dart';
import 'package:delivery_manager/features/store_categories/presentation/controller/store_categories_state.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The categories of the shops' products (the owner's ask, 2026-12-27), in
/// the order customers see them, dragged to another place by their handle. A
/// tap on one, or on +, opens its form.
class StoreCategoriesScreen extends StatefulWidget {
  const StoreCategoriesScreen({super.key});

  static const _orange = ThemeColors.brandOrange;

  @override
  State<StoreCategoriesScreen> createState() => _StoreCategoriesScreenState();
}

class _StoreCategoriesScreenState extends State<StoreCategoriesScreen> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() =>
      context.read<StoreCategoriesBloc>().add(const LoadStoreCategoriesEvent());

  Future<void> _openForm([StoreCategory? category]) async {
    final saved = await Navigator.of(context).pushNamed(
      AppRoutes.storeCategory,
      arguments: (
        category: category,
        kinds: context.read<StoreCategoriesBloc>().state.kinds,
      ),
    );
    if (mounted && saved == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<StoreCategoriesBloc, StoreCategoriesState>(
      listenWhen: (previous, current) =>
          current.actionFailure != null &&
          previous.actionFailure != current.actionFailure,
      listener: (context, state) =>
          ErrorSnackBar.show(context, state.actionFailure),
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: Text(l10n.storeCategories),
          backgroundColor: isDark ? Colors.black : StoreCategoriesScreen._orange,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        floatingActionButton: state.status == StoreCategoriesStatus.loaded
            ? Semantics(
                identifier: 'storeCategories.new',
                container: true,
                child: FloatingActionButton(
                  onPressed: _openForm,
                  backgroundColor: StoreCategoriesScreen._orange,
                  tooltip: l10n.addCategory,
                  child: const Icon(Icons.add, color: Colors.white),
                ),
              )
            : null,
        body: switch (state.status) {
          StoreCategoriesStatus.loading => const Center(
            child: CircularProgressIndicator(
              color: StoreCategoriesScreen._orange,
            ),
          ),
          StoreCategoriesStatus.error => OrdersFailure(
            message: state.errorMessage ?? '',
            onRetry: _load,
          ),
          StoreCategoriesStatus.loaded => _list(l10n, state),
        },
      ),
    );
  }

  Widget _list(AppLocalizations l10n, StoreCategoriesState state) {
    return RefreshIndicator(
      color: StoreCategoriesScreen._orange,
      onRefresh: () async => _load(),
      child: ReorderableListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        // The last card stays clear of the + button
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
        buildDefaultDragHandles: false,
        onReorderItem: (from, to) {
          if (from != to) {
            context.read<StoreCategoriesBloc>().add(
              MoveStoreCategoryEvent(from, to),
            );
          }
        },
        header: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            l10n.storeCategoriesHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        itemCount: state.categories.length,
        itemBuilder: (context, index) {
          final category = state.categories[index];
          return _CategoryCard(
            key: ValueKey(category.id),
            category: category,
            kinds: state.kinds,
            index: index,
            isSaving: state.isSaving,
            onTap: () => _openForm(category),
          );
        },
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final StoreCategory category;
  final List<Kind> kinds;
  final int index;
  final bool isSaving;
  final VoidCallback onTap;

  const _CategoryCard({
    super.key,
    required this.category,
    required this.kinds,
    required this.index,
    required this.isSaving,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final language = Localizations.localeOf(context).languageCode;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: isSaving ? null : onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 12, 8),
          child: Row(
            children: [
              ReorderableDragStartListener(
                index: index,
                enabled: !isSaving,
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Icon(Icons.drag_handle),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.nameIn(language),
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.productsInCatalog(category.productsCount),
                      style: quiet,
                    ),
                    if (kinds.length > 1)
                      Text(
                        category.kindIds.isEmpty
                            ? l10n.allStores
                            : [
                                for (final kind in kinds)
                                  if (category.kindIds.contains(kind.id))
                                    kind.nameIn(language),
                              ].join(' · '),
                        style: quiet,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
