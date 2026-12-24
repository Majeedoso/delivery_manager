import 'package:flutter/material.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/theme/theme_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';
import 'package:delivery_manager/core/utils/error_message_mapper.dart';
import 'package:delivery_manager/core/widgets/load_more_on_scroll.dart';
import 'package:delivery_manager/features/coupons/domain/entities/coupon.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_bloc.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_event.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_state.dart';
import 'package:delivery_manager/features/coupons/presentation/screens/add_edit_coupon_screen.dart';
import 'package:intl/intl.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';

/// Screen to display and manage manager coupons.
class CouponsListScreen extends StatefulWidget {
  final String title;
  final String discountTarget;

  const CouponsListScreen({
    super.key,
    required this.title,
    required this.discountTarget,
  });

  @override
  State<CouponsListScreen> createState() => _CouponsListScreenState();
}

class _CouponsListScreenState extends State<CouponsListScreen> {
  String? _selectedStatus;

  @override
  void initState() {
    super.initState();
    // The route's bloc: the page made a second one, which the status filter
    // and the next pages never reached
    context.read<CouponsBloc>().add(
      LoadCouponsEvent(refresh: true, discountTarget: widget.discountTarget),
    );
  }


  void _onStatusFilterChanged(String? status) {
    setState(() => _selectedStatus = status);
    context.read<CouponsBloc>().add(
      LoadCouponsEvent(
        status: status,
        refresh: true,
        discountTarget: widget.discountTarget,
      ),
    );
  }

  /// A coupon's status in the manager's language (it was the server's word,
  /// in capitals: ACTIVE, DRAFT, DISABLED).
  String _statusLabel(AppLocalizations localizations, String status) =>
      switch (status) {
        'active' => localizations.active,
        'draft' => localizations.draft,
        'disabled' => localizations.disabled,
        _ => status,
      };

  /// Who issued a coupon, in the manager's language ("manager" was shown).
  String _issuerLabel(AppLocalizations localizations, String issuer) =>
      switch (issuer) {
        'manager' => localizations.manager,
        'restaurant' => localizations.restaurant,
        _ => issuer,
      };

  Color _getStatusColor(String status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'draft':
        return Colors.orange;
      case 'disabled':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'active':
        return Icons.check_circle;
      case 'draft':
        return Icons.edit_note;
      case 'disabled':
        return Icons.pause_circle;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      // The light grey stayed under dark mode's black bar and dark cards
      backgroundColor: isDark ? null : Colors.grey.shade50,
      appBar: AppBar(
        title: FittedBox(fit: BoxFit.scaleDown, child: Text(widget.title)),
        backgroundColor: isDark ? Colors.black : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black,
        elevation: 0,
        actions: [
          PopupMenuButton<String?>(
            icon: Icon(
              Icons.filter_list,
              color: isDark
                  ? Colors.white
                  : _selectedStatus != null
                  ? const Color(0xFFFF781F)
                  : Colors.grey,
            ),
            onSelected: _onStatusFilterChanged,
            itemBuilder: (context) => [
              PopupMenuItem(value: null, child: Text(localizations.all)),
              PopupMenuItem(value: 'active', child: Text(localizations.active)),
              PopupMenuItem(value: 'draft', child: Text(localizations.draft)),
              PopupMenuItem(
                value: 'disabled',
                child: Text(localizations.disabled),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: Builder(
        builder: (context) {
          return FloatingActionButton.extended(
            onPressed: () async {
              final result = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: context.read<CouponsBloc>(),
                    child: AddEditCouponScreen(
                      discountTarget: widget.discountTarget,
                    ),
                  ),
                ),
              );
              if (result == true && context.mounted) {
                context.read<CouponsBloc>().add(
                  LoadCouponsEvent(
                    refresh: true,
                    discountTarget: widget.discountTarget,
                  ),
                );
              }
            },
            backgroundColor: ThemeColors.brandOrange,
            icon: const Icon(Icons.add),
            label: Text(
              widget.discountTarget == 'delivery_fee'
                  ? localizations.newDeliveryCoupon
                  : localizations.newCoupon,
            ),
          );
        },
      ),
      // No message here: the saved coupon shows in the list, and the form
      // says a failure (both said it, the success in English)
      body: BlocBuilder<CouponsBloc, CouponsState>(
        builder: (context, state) {
          if (state.isLoading && state.coupons.isEmpty) {
            return Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : const Color(0xFFFF8A32),
              ),
            );
          }

          if (state.errorMessage != null && state.coupons.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 48,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    ErrorMessageMapper.getUserFriendlyMessage(
                      state.errorMessage!,
                      localizations,
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14.sp),
                  ),
                  SizedBox(height: 2.h),
                  ElevatedButton(
                    onPressed: () => context.read<CouponsBloc>().add(
                      LoadCouponsEvent(
                        status: _selectedStatus,
                        refresh: true,
                        discountTarget: widget.discountTarget,
                      ),
                    ),
                    child: Text(localizations.retry),
                  ),
                ],
              ),
            );
          }

          if (state.coupons.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.local_offer_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    widget.discountTarget == 'delivery_fee'
                        ? localizations.noDeliveryCouponsYet
                        : localizations.noCouponsYet,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    widget.discountTarget == 'delivery_fee'
                        ? localizations.createFirstDeliveryCoupon
                        : localizations.createFirstCoupon,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            );
          }

          final list = RefreshIndicator(
            onRefresh: () async {
              context.read<CouponsBloc>().add(
                LoadCouponsEvent(
                  status: _selectedStatus,
                  refresh: true,
                  discountTarget: widget.discountTarget,
                ),
              );
            },
            child: ListView.builder(
              padding: EdgeInsets.all(4.w),
              itemCount: state.coupons.length + (state.isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == state.coupons.length) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white
                            : const Color(0xFFFF8A32),
                      ),
                    ),
                  );
                }
                return _buildCouponCard(context, state.coupons[index]);
              },
            ),
          );
          return LoadMoreOnScroll(
            hasMore: state.hasMore,
            isLoadingMore: state.isLoading || state.isLoadingMore,
            itemCount: state.coupons.length,
            onLoadMore: () => context.read<CouponsBloc>().add(
              LoadCouponsEvent(
                status: _selectedStatus,
                page: state.currentPage + 1,
                discountTarget: widget.discountTarget,
              ),
            ),
            child: list,
          );
        },
      ),
    );
  }

  Widget _buildCouponCard(BuildContext context, Coupon coupon) {
    final localizations = AppLocalizations.of(context)!;
    // In the manager's language ("12 sept. 2026", not "Sep 12, 2026")
    final dateFormat = DateFormat.yMMMd(
      Localizations.localeOf(context).toString(),
    );
    final statusColor = ThemeColors.readable(context, _getStatusColor(coupon.status));

    return Card(
      margin: EdgeInsets.only(bottom: 2.h),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          final result = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<CouponsBloc>(),
                child: AddEditCouponScreen(
                  coupon: coupon,
                  discountTarget: coupon.discountTarget,
                ),
              ),
            ),
          );
          if (result == true && context.mounted) {
            context.read<CouponsBloc>().add(
              LoadCouponsEvent(
                refresh: true,
                discountTarget: widget.discountTarget,
              ),
            );
          }
        },
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row with code and status
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 3.w,
                      vertical: 1.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF781F).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.local_offer,
                          color: Theme.of(context).colorScheme.primary,
                          size: 16.sp,
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          coupon.code,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 2.w,
                      vertical: 0.5.h,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getStatusIcon(coupon.status),
                          color: statusColor,
                          size: 14.sp,
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          _statusLabel(
                            localizations,
                            coupon.status,
                          ).toUpperCase(),
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2.h),

              // Targeting info
              Row(
                children: [
                  Icon(Icons.store, size: 14.sp, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  SizedBox(width: 1.w),
                  Expanded(
                    child: Text(
                      coupon.restaurantName != null
                          ? '${coupon.isStore ? localizations.store : localizations.restaurant} ${coupon.restaurantName}'
                          : localizations.globalAllRestaurants,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (coupon.issuerType != null) ...[
                SizedBox(height: 0.8.h),
                Row(
                  children: [
                    Icon(
                      Icons.verified_user,
                      size: 14.sp,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    SizedBox(width: 1.w),
                    Expanded(
                      child: Text(
                        '${localizations.issuer} ${_issuerLabel(localizations, coupon.issuerType!)}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
              SizedBox(height: 2.h),

              // Discount display
              Row(
                children: [
                  Text(
                    coupon.type == 'percentage'
                        ? '${coupon.value}%'
                        : '${coupon.value} ${localizations.dzd}',
                    style: TextStyle(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.bold,
                      // Black was lost on dark mode's dark card
                      color:
                          Theme.of(context).brightness == Brightness.dark
                          ? Colors.white
                          : Colors.black87,
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    coupon.type == 'percentage'
                        ? localizations.off
                        : localizations.discount,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),

              // The rules it sets, for whom, and its campaign
              if (_rules(localizations, coupon) case final rules
                  when rules.isNotEmpty) ...[
                SizedBox(height: 1.h),
                Wrap(
                  spacing: 2.w,
                  runSpacing: 0.8.h,
                  children: [
                    for (final (icon, text) in rules) _buildRuleChip(icon, text),
                  ],
                ),
              ],

              if (coupon.description != null &&
                  coupon.description!.isNotEmpty) ...[
                SizedBox(height: 1.h),
                Text(
                  coupon.description!,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              SizedBox(height: 2.h),
              const Divider(height: 1),
              SizedBox(height: 2.h),

              // Details row
              Row(
                children: [
                  _buildDetailItem(
                    icon: Icons.calendar_today,
                    label: localizations.valid,
                    value:
                        '${dateFormat.format(coupon.startDate)} - ${dateFormat.format(coupon.endDate)}',
                  ),
                ],
              ),
              SizedBox(height: 1.h),
              Row(
                children: [
                  _buildDetailItem(
                    icon: Icons.people,
                    label: localizations.uses,
                    value: coupon.maxUsesTotal != null
                        ? '${coupon.usagesCount}/${coupon.maxUsesTotal}'
                        : localizations.usesUnlimited(coupon.usagesCount),
                  ),
                  SizedBox(width: 4.w),
                  if (coupon.minOrderValue != null)
                    _buildDetailItem(
                      icon: Icons.receipt,
                      label: localizations.minOrder,
                      value: '${coupon.minOrderValue} ${localizations.dzd}',
                    ),
                ],
              ),

              // What the code brought
              Align(
                alignment: AlignmentDirectional.centerEnd,
                // Every card has one: the E2E flows tell them by the code
                child: Semantics(
                  identifier: 'coupon.results.${coupon.code}',
                  container: true,
                  child: TextButton.icon(
                    onPressed: () async {
                      await Navigator.of(context).pushNamed(
                        AppRoutes.couponResults,
                        arguments: {'id': coupon.id},
                      );
                      if (!context.mounted) return;
                      // It may have been changed from there
                      context.read<CouponsBloc>().add(
                        LoadCouponsEvent(
                          refresh: true,
                          discountTarget: widget.discountTarget,
                        ),
                      );
                    },
                    icon: const Icon(Icons.insights),
                    label: Text(localizations.results),
                  ),
                ),
              ),

              // Expiry warning
              if (coupon.isExpired) ...[
                SizedBox(height: 1.5.h),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 2.w,
                    vertical: 0.5.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.warning, color: Colors.red, size: 14.sp),
                      SizedBox(width: 1.w),
                      Text(
                        localizations.expired,
                        style: TextStyle(
                          color: Colors.red.shade800,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// What a coupon asks of an order and of its customer, and its campaign:
  /// none for a coupon that sets nothing.
  List<(IconData, String)> _rules(AppLocalizations l10n, Coupon coupon) => [
    if (coupon.maxDishes ?? (coupon.isSingleDish ? 1 : null) case final dishes?)
      (Icons.looks_one, l10n.upToDishes(dishes)),
    if (coupon.maxOrderValue case final most?)
      (Icons.receipt, l10n.ordersUpTo('$most ${l10n.dzd}')),
    if (coupon.isFirstOrderOnly) (Icons.fiber_new, l10n.firstOrderOnly),
    if (coupon.isStackable) (Icons.layers, l10n.canBeCombined),
    if (coupon.customerId != null)
      (Icons.person, l10n.forCustomer(coupon.customerName ?? '#${coupon.customerId}')),
    if (coupon.campaignName case final campaign?) (Icons.campaign, campaign),
  ];

  Widget _buildRuleChip(IconData icon, String text) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: scheme.primary, size: 14.sp),
          SizedBox(width: 1.w),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                color: scheme.onSurface,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 14.sp, color: Theme.of(context).colorScheme.onSurfaceVariant),
          SizedBox(width: 1.w),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 12.sp, color: Theme.of(context).colorScheme.onSurfaceVariant),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
