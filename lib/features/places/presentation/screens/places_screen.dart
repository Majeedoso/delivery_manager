import 'dart:async';

import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/utils/error_message_mapper.dart';
import 'package:delivery_manager/core/utils/store_name.dart';
import 'package:delivery_manager/core/widgets/equal_button_row.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/load_more_on_scroll.dart';
import 'package:delivery_manager/features/places/domain/entities/place.dart';
import 'package:delivery_manager/features/places/presentation/controller/places_bloc.dart';
import 'package:delivery_manager/features/places/presentation/controller/places_event.dart';
import 'package:delivery_manager/features/places/presentation/controller/places_state.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The restaurants and stores the manager hides from customers or shows
/// again (the owner's ask, 2026-12-25), the hidden ones first. Each change is
/// asked first, and the manager chooses whether its owner is told. A tap on
/// one opens its menu, or a store's products (the owner's ask, 2026-12-30).
class PlacesScreen extends StatefulWidget {
  const PlacesScreen({super.key});

  static const _orange = ThemeColors.brandOrange;

  @override
  State<PlacesScreen> createState() => _PlacesScreenState();
}

class _PlacesScreenState extends State<PlacesScreen> {
  final _search = TextEditingController();
  Timer? _typing;

  @override
  void dispose() {
    _typing?.cancel();
    _search.dispose();
    super.dispose();
  }

  /// Asks once the manager stops typing, not at every letter.
  void _searchFor(String text) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      context.read<PlacesBloc>().add(LoadPlacesEvent(search: text.trim()));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(l10n.placesTitle),
        ),
        backgroundColor: isDark ? Colors.black : PlacesScreen._orange,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocConsumer<PlacesBloc, PlacesState>(
        listenWhen: (previous, current) =>
            current.actionFailure != null &&
            previous.actionFailure != current.actionFailure,
        listener: (context, state) {
          ErrorSnackBar.show(context, state.actionFailure);
          context.read<PlacesBloc>().add(const ClearPlacesFailureEvent());
        },
        builder: (context, state) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              // For the E2E flows: its hint is no label they can find
              child: Semantics(
                identifier: 'places.search',
                container: true,
                child: TextField(
                  controller: _search,
                  onChanged: _searchFor,
                  decoration: InputDecoration(
                    hintText: l10n.searchRestaurantsByName,
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(child: _content(context, state)),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, PlacesState state) {
    final l10n = AppLocalizations.of(context)!;
    final bloc = context.read<PlacesBloc>();

    if (state.status == PlacesStatus.loading) {
      return const Center(
        child: CircularProgressIndicator(color: PlacesScreen._orange),
      );
    }
    if (state.status == PlacesStatus.error) {
      return _Failure(message: state.errorMessage ?? '');
    }
    if (state.items.isEmpty) {
      return Center(child: Text(l10n.noRestaurantsFound));
    }

    return LoadMoreOnScroll(
      hasMore: state.hasMore,
      isLoadingMore: state.isLoadingMore,
      itemCount: state.items.length,
      onLoadMore: () =>
          bloc.add(LoadPlacesEvent(page: state.currentPage + 1)),
      child: RefreshIndicator(
        color: PlacesScreen._orange,
        onRefresh: () async => bloc.add(const LoadPlacesEvent()),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: state.items.length + (state.isLoadingMore ? 2 : 1),
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  l10n.placesHint,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              );
            }
            if (index > state.items.length) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(
                  child: CircularProgressIndicator(
                    color: PlacesScreen._orange,
                  ),
                ),
              );
            }
            final place = state.items[index - 1];
            return _PlaceTile(
              place: place,
              busy: state.busyId == place.id,
              onChange: () => _ask(context, place),
            );
          },
        ),
      ),
    );
  }

  void _ask(BuildContext context, Place place) {
    final bloc = context.read<PlacesBloc>();
    showDialog<void>(
      context: context,
      builder: (_) => _VisibilityDialog(
        place: place,
        onConfirm: (tellOwner, message) => bloc.add(
          SetPlaceVisibilityEvent(
            id: place.id,
            hidden: !place.isHidden,
            tellOwner: tellOwner,
            message: message,
          ),
        ),
      ),
    );
  }
}

class _PlaceTile extends StatelessWidget {
  final Place place;
  final bool busy;
  final VoidCallback onChange;

  const _PlaceTile({
    required this.place,
    required this.busy,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final hidden = place.isHidden;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          // The search would get the focus back on return, and its keyboard
          FocusManager.instance.primaryFocus?.unfocus();
          Navigator.of(context).pushNamed(
            place.isStore ? AppRoutes.placeProducts : AppRoutes.placeMenu,
            arguments: place,
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(
                place.isStore ? Icons.storefront : Icons.restaurant,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restaurantLabel(l10n, place.name, place.isStore),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          hidden
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 16,
                          color: hidden ? scheme.error : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            hidden ? l10n.placeHidden : l10n.placeShown,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: hidden
                                      ? scheme.error
                                      : scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.menu_book_outlined,
                          size: 16,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            place.isStore ? l10n.orderProducts : l10n.placeMenu,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const Icon(Icons.chevron_right, size: 16),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: PlacesScreen._orange,
                      ),
                    )
                  // The switch only asks: nothing changes before the answer
                  : Semantics(
                      identifier: 'places.shown.${place.id}',
                      container: true,
                      child: Switch(
                        value: !hidden,
                        onChanged: (_) => onChange(),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hide or show it, and whether its owner is told, with the manager's own
/// words.
class _VisibilityDialog extends StatefulWidget {
  final Place place;
  final void Function(bool tellOwner, String message) onConfirm;

  const _VisibilityDialog({required this.place, required this.onConfirm});

  @override
  State<_VisibilityDialog> createState() => _VisibilityDialogState();
}

class _VisibilityDialogState extends State<_VisibilityDialog> {
  bool _tellOwner = false;
  final _message = TextEditingController();

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final place = widget.place;
    final hiding = !place.isHidden;
    final name = restaurantLabel(l10n, place.name, place.isStore);

    return AlertDialog(
      title: Text(
        hiding ? l10n.hidePlaceQuestion(name) : l10n.showPlaceQuestion(name),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(hiding ? l10n.hidePlaceExplained : l10n.showPlaceExplained),
            const SizedBox(height: 8),
            Semantics(
              identifier: 'places.tell_owner',
              container: true,
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.tellPlaceOwner),
                subtitle: Text(l10n.tellPlaceOwnerHint),
                value: _tellOwner,
                onChanged: (on) => setState(() => _tellOwner = on),
              ),
            ),
            if (_tellOwner) ...[
              const SizedBox(height: 8),
              Semantics(
                identifier: 'places.message',
                container: true,
                child: TextField(
                  controller: _message,
                  maxLength: 500,
                  minLines: 2,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: l10n.placeOwnerMessage,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        EqualButtonRow(
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                widget.onConfirm(_tellOwner, _message.text);
              },
              child: Text(hiding ? l10n.hidePlace : l10n.showPlace),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ],
    );
  }
}

class _Failure extends StatelessWidget {
  final String message;

  const _Failure({required this.message});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: Colors.red.shade400, size: 48),
            const SizedBox(height: 12),
            Text(
              message.isEmpty
                  ? l10n.errorOccurred
                  : ErrorMessageMapper.getUserFriendlyMessage(message, l10n),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () =>
                  context.read<PlacesBloc>().add(const LoadPlacesEvent()),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}
