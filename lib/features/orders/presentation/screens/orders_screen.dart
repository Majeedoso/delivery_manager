import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:delivery_manager/core/utils/error_message_mapper.dart';
import 'package:delivery_manager/core/utils/period_calculator.dart';
import 'package:delivery_manager/core/widgets/error_snackbar.dart';
import 'package:delivery_manager/core/widgets/load_more_on_scroll.dart';
import 'package:delivery_manager/core/widgets/period_date_selector.dart';
import 'package:delivery_manager/features/orders/domain/entities/manager_order.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_bloc.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_event.dart';
import 'package:delivery_manager/features/orders/presentation/controller/orders_state.dart';
import 'package:delivery_manager/features/orders/presentation/widgets/order_card.dart';
import 'package:delivery_manager/features/orders/presentation/widgets/order_labels.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';

/// Every order on the platform (the owner's ask, 2026-12-09), the newest
/// placed first, 10 at a time as the list is scrolled: of one status group
/// and some local days, chosen as on the restaurant app's lists. It opens on
/// today's orders; those of a code ([couponId]) or a campaign ([campaignId]),
/// named [label], on every day. Pulled, it reads them again: no polling.
class OrdersScreen extends StatefulWidget {
  final int? couponId;
  final int? campaignId;
  final String? label;

  const OrdersScreen({super.key, this.couponId, this.campaignId, this.label});

  static const _orange = ThemeColors.brandOrange;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  OrderGroup _group = OrderGroup.all;
  String _period = 'day';
  DateTime? _from;
  DateTime? _to;

  @override
  void initState() {
    super.initState();
    if (widget.couponId != null || widget.campaignId != null) _period = 'all';
    final opening = PeriodCalculator.calculatePeriodRange(_period);
    _from = opening.startDate;
    _to = opening.endDate;
    _load();
  }

  void _load() => context.read<OrdersBloc>().add(
    LoadOrdersEvent(
      OrdersQuery(
        group: _group,
        from: _from,
        to: _to,
        couponId: widget.couponId,
        campaignId: widget.campaignId,
      ),
    ),
  );

  void _chooseGroup(String name) {
    final group = OrderGroup.values.byName(name);
    if (group == _group) return;
    setState(() => _group = group);
    _load();
  }

  void _choosePeriod(String period) {
    final range = period == 'dateRange'
        ? PeriodCalculator.getDefaultDateRange()
        : PeriodCalculator.calculatePeriodRange(period);
    setState(() {
      _period = period;
      _from = range.startDate;
      _to = range.endDate;
    });
    _load();
  }

  Future<void> _chooseDay({required bool first}) async {
    final range = await pickRangeDay(
      context,
      first: first,
      from: _from,
      to: _to,
    );
    if (range == null || !mounted) return;
    setState(() {
      _from = range.from;
      _to = range.to;
    });
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.label == null ? l10n.orders : l10n.ordersWith(widget.label!),
        ),
        backgroundColor: isDark ? Colors.black : OrdersScreen._orange,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocConsumer<OrdersBloc, OrdersState>(
        listenWhen: (previous, current) =>
            current.actionFailure != null &&
            previous.actionFailure != current.actionFailure,
        listener: (context, state) {
          ErrorSnackBar.show(context, state.actionFailure);
          context.read<OrdersBloc>().add(const ClearOrdersFailureEvent());
        },
        builder: (context, state) => Column(
          children: [
            _filters(context),
            Expanded(child: _content(context, state)),
          ],
        ),
      ),
    );
  }

  Widget _filters(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.fromLTRB(2.5.w, 1.h, 2.5.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The period's dropdown, for what became of the orders
          PeriodDateSelector(
            selectedPeriod: _group.name,
            dateFrom: null,
            dateTo: null,
            customPeriodOptions: [
              for (final group in OrderGroup.values)
                {'value': group.name, 'label': orderGroupLabel(l10n, group)},
            ],
            onPeriodChanged: _chooseGroup,
            onDateFromSelected: (_) async {},
            onDateToSelected: (_) async {},
          ),
          SizedBox(height: 1.h),
          PeriodDateSelector(
            selectedPeriod: _period,
            dateFrom: _from,
            dateTo: _to,
            onPeriodChanged: _choosePeriod,
            onDateFromSelected: (_) => _chooseDay(first: true),
            onDateToSelected: (_) => _chooseDay(first: false),
            spacingBetween: 1.h,
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, OrdersState state) {
    final l10n = AppLocalizations.of(context)!;
    final bloc = context.read<OrdersBloc>();

    if (state.status == OrdersStatus.loading) {
      return const Center(
        child: CircularProgressIndicator(color: OrdersScreen._orange),
      );
    }
    if (state.status == OrdersStatus.error) {
      return OrdersFailure(message: state.errorMessage ?? '', onRetry: _load);
    }
    if (state.orders.isEmpty) {
      // Pulled too: an order placed since may come
      return RefreshIndicator(
        color: OrdersScreen._orange,
        onRefresh: () async => _load(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: 15.h),
            Icon(
              Icons.receipt_long_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(l10n.noOrdersForFilters, textAlign: TextAlign.center),
          ],
        ),
      );
    }

    return LoadMoreOnScroll(
      hasMore: state.hasMore,
      isLoadingMore: state.isLoadingMore,
      itemCount: state.orders.length,
      onLoadMore: () => bloc.add(const LoadMoreOrdersEvent()),
      child: RefreshIndicator(
        color: OrdersScreen._orange,
        onRefresh: () async => _load(),
        child: ListView.builder(
          padding: EdgeInsets.fromLTRB(4.w, 2.h, 4.w, 3.h),
          itemCount: state.orders.length + (state.isLoadingMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == state.orders.length) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(
                  child: CircularProgressIndicator(color: OrdersScreen._orange),
                ),
              );
            }
            final order = state.orders[index];
            return ManagerOrderCard(
              order: order,
              onTap: () => Navigator.of(
                context,
              ).pushNamed(AppRoutes.orderDetails, arguments: {'id': order.id}),
            );
          },
        ),
      ),
    );
  }
}

/// Why the orders could not be read, and Retry.
class OrdersFailure extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const OrdersFailure({
    super.key,
    required this.message,
    required this.onRetry,
  });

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
            ElevatedButton(onPressed: onRetry, child: Text(l10n.retry)),
          ],
        ),
      ),
    );
  }
}
