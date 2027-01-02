import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/load_more_on_scroll.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/paged_bloc.dart';
import 'package:delivery_manager/features/orders/presentation/screens/orders_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The rows of a [PagedBloc]: the next page is asked for as they are scrolled,
/// the first one again on a pull.
class PagedRows<T> extends StatelessWidget {
  /// Said when there is none.
  final String empty;
  final Widget Function(T row) rowOf;

  const PagedRows({super.key, required this.empty, required this.rowOf});

  @override
  Widget build(BuildContext context) {
    final rows = context.read<PagedBloc<T>>();
    void load() => rows.add(const LoadRowsEvent());
    const progress = Center(
      child: CircularProgressIndicator(color: ThemeColors.brandOrange),
    );

    return BlocConsumer<PagedBloc<T>, PagedState<T>>(
      listenWhen: (_, state) => state.failure != null && state.rows != null,
      listener: (context, state) => ErrorSnackBar.show(context, state.failure),
      builder: (context, state) {
        final read = state.rows;
        if (read == null) {
          return state.failure == null
              ? progress
              : OrdersFailure(message: state.failure!, onRetry: load);
        }
        return LoadMoreOnScroll(
          hasMore: state.hasMore,
          isLoadingMore: state.isLoadingMore,
          itemCount: read.length,
          onLoadMore: () => rows.add(const LoadMoreRowsEvent()),
          child: RefreshIndicator(
            color: ThemeColors.brandOrange,
            onRefresh: () async => load(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                if (read.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 72),
                    child: Text(empty, textAlign: TextAlign.center),
                  ),
                for (final row in read) rowOf(row),
                if (state.isLoadingMore)
                  const Padding(padding: EdgeInsets.all(16), child: progress),
              ],
            ),
          ),
        );
      },
    );
  }
}
