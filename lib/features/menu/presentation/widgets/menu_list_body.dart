import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/features/menu/domain/entities/menu.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_bloc.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_event.dart';
import 'package:delivery_manager/features/menu/presentation/controller/menu_list_state.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// One of a restaurant's lists in the order customers see: a row goes to
/// another place by the handle of its card.
class MenuListBody<B extends MenuListBloc<T>, T extends MenuRow>
    extends StatelessWidget {
  /// Said while the list holds nothing.
  final String emptyText;

  /// A row's card, with the row's place for its handle.
  final Widget Function(T row, int index, bool isSaving) card;

  const MenuListBody({super.key, required this.emptyText, required this.card});

  @override
  Widget build(BuildContext context) {
    void add(MenuListEvent event) => context.read<B>().add(event);

    return BlocConsumer<B, MenuListState<T>>(
      listenWhen: (previous, current) =>
          current.actionFailure != null &&
          previous.actionFailure != current.actionFailure,
      listener: (context, state) =>
          ErrorSnackBar.show(context, state.actionFailure),
      builder: (context, state) => switch (state.status) {
        MenuListStatus.loading => const Center(
          child: CircularProgressIndicator(color: ThemeColors.brandOrange),
        ),
        MenuListStatus.error => OrdersFailure(
          message: state.errorMessage ?? '',
          onRetry: () => add(const LoadMenuListEvent()),
        ),
        MenuListStatus.loaded => RefreshIndicator(
          color: ThemeColors.brandOrange,
          onRefresh: () async => add(const LoadMenuListEvent()),
          child: ReorderableListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            // The last card stays clear of the + button
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            buildDefaultDragHandles: false,
            onReorderItem: (from, to) {
              if (from != to) add(MoveMenuRowEvent(from, to));
            },
            header: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                state.rows.isEmpty
                    ? emptyText
                    : AppLocalizations.of(context)!.menuOrderHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            itemCount: state.rows.length,
            itemBuilder: (context, index) => KeyedSubtree(
              key: ValueKey(state.rows[index].id),
              child: card(state.rows[index], index, state.isSaving),
            ),
          ),
        ),
      },
    );
  }
}
