import 'package:delivery_manager/core/utils/server_time.dart';
import 'package:delivery_manager/features/campaigns/domain/entities/campaign.dart';
import 'package:delivery_manager/features/coupons/data/models/coupon_model.dart';

int _int(Object? value) => value is num ? value.toInt() : 0;

/// A local day the server writes "2026-03-01", at midnight on the phone.
DateTime? _day(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

/// A campaign as `/manager/campaigns` lists it; made or renamed, without
/// what its codes brought.
class CampaignModel extends Campaign {
  const CampaignModel({
    required super.id,
    required super.name,
    super.description,
    super.oncePerCustomer,
    super.codesCount,
    super.activeCodesCount,
    super.startsOn,
    super.endsOn,
    super.orders,
    super.customers,
    super.discount,
  });

  factory CampaignModel.fromJson(Map<String, dynamic> json) => CampaignModel(
    id: json['id'] as int,
    name: json['name'] as String? ?? '',
    description: json['description'] as String?,
    oncePerCustomer: json['once_per_customer'] == true,
    codesCount: _int(json['codes_count']),
    activeCodesCount: _int(json['active_codes_count']),
    startsOn: _day(json['starts_on']),
    endsOn: _day(json['ends_on']),
    orders: _int(json['orders']),
    customers: _int(json['customers']),
    discount: _int(json['discount']),
  );
}

class CampaignResultsModel extends CampaignResults {
  const CampaignResultsModel({
    required super.orders,
    required super.delivered,
    required super.failed,
    required super.inProgress,
    required super.customers,
    required super.newCustomers,
    required super.discountPlatform,
    required super.discountRestaurants,
    required super.sales,
    super.averageOrder,
    required super.platformEarned,
    required super.after,
    required super.platformBalance,
    super.costPerNewCustomer,
    super.byDay,
    super.restaurants,
  });

  factory CampaignResultsModel.fromJson(Map<String, dynamic> json) {
    final after = json['after'] as Map<String, dynamic>? ?? const {};
    return CampaignResultsModel(
      orders: _int(json['orders']),
      delivered: _int(json['delivered']),
      failed: _int(json['failed']),
      inProgress: _int(json['in_progress']),
      customers: _int(json['customers']),
      newCustomers: _int(json['new_customers']),
      discountPlatform: _int(json['discount_platform']),
      discountRestaurants: _int(json['discount_restaurants']),
      sales: _int(json['sales']),
      averageOrder: (json['average_order'] as num?)?.toInt(),
      platformEarned: _int(json['platform_earned']),
      after: ResultsAfter(
        customers: _int(after['customers']),
        orders: _int(after['orders']),
        sales: _int(after['sales']),
        platformEarned: _int(after['platform_earned']),
      ),
      platformBalance: _int(json['platform_balance']),
      costPerNewCustomer: (json['cost_per_new_customer'] as num?)?.toInt(),
      byDay: [
        for (final day in json['by_day'] as List? ?? const [])
          if (_day((day as Map<String, dynamic>)['date']) case final date?)
            DayCount(day: date, orders: _int(day['orders'])),
      ],
      restaurants: [
        for (final restaurant in json['restaurants'] as List? ?? const [])
          RestaurantCount(
            id: _int((restaurant as Map<String, dynamic>)['id']),
            name: restaurant['name'] as String? ?? '',
            orders: _int(restaurant['orders']),
            isStore: restaurant['store_type'] == 'store',
          ),
      ],
    );
  }
}

class CampaignCodeModel extends CampaignCode {
  const CampaignCodeModel({
    required super.id,
    required super.code,
    required super.discountTarget,
    required super.type,
    required super.value,
    required super.status,
    required super.issuerType,
    required super.results,
  });

  factory CampaignCodeModel.fromJson(Map<String, dynamic> json) =>
      CampaignCodeModel(
        id: json['id'] as int,
        code: json['code'] as String? ?? '',
        discountTarget: json['discount_target'] as String? ?? 'subtotal',
        type: json['type'] as String? ?? 'percentage',
        value: _int(json['value']),
        status: json['status'] as String? ?? '',
        issuerType: json['issuer_type'] as String? ?? 'manager',
        results: CampaignResultsModel.fromJson(
          json['results'] as Map<String, dynamic>? ?? const {},
        ),
      );
}

/// `/manager/campaigns/{id}`: the results and the codes made together come
/// with its first page of codes only.
class CampaignDetailsModel extends CampaignDetails {
  const CampaignDetailsModel({
    required super.campaign,
    required super.results,
    super.batches,
    required super.codes,
  });

  factory CampaignDetailsModel.fromJson(Map<String, dynamic> json) =>
      CampaignDetailsModel(
        campaign: CampaignModel.fromJson(
          json['campaign'] as Map<String, dynamic>,
        ),
        results: CampaignResultsModel.fromJson(
          json['results'] as Map<String, dynamic>? ?? const {},
        ),
        batches: [
          for (final batch in json['batches'] as List? ?? const [])
            CodeBatch(
              madeAt: tryParseServerTime(batch['made_at']),
              type: batch['type'] as String? ?? 'percentage',
              value: _int(batch['value']),
              discountTarget: batch['discount_target'] as String? ?? 'subtotal',
              codes: List<String>.from(batch['codes'] as List? ?? const []),
            ),
        ],
        codes: [
          for (final code in json['codes'] as List? ?? const [])
            CampaignCodeModel.fromJson(code as Map<String, dynamic>),
        ],
      );
}

/// `/manager/coupons/{id}`.
class CouponResultsModel extends CouponResults {
  const CouponResultsModel({required super.coupon, required super.results});

  factory CouponResultsModel.fromJson(Map<String, dynamic> json) =>
      CouponResultsModel(
        coupon: CouponModel.fromJson(json['coupon'] as Map<String, dynamic>),
        results: CampaignResultsModel.fromJson(
          json['results'] as Map<String, dynamic>? ?? const {},
        ),
      );
}

class CampaignsPageModel extends CampaignsPage {
  const CampaignsPageModel({
    required super.campaigns,
    required super.currentPage,
    required super.hasMore,
  });

  factory CampaignsPageModel.fromJson(Map<String, dynamic> json) {
    final pagination = json['pagination'] as Map<String, dynamic>? ?? const {};
    return CampaignsPageModel(
      campaigns: [
        for (final campaign in json['campaigns'] as List? ?? const [])
          CampaignModel.fromJson(campaign as Map<String, dynamic>),
      ],
      currentPage: pagination['current_page'] as int? ?? 1,
      hasMore: pagination['has_more_pages'] as bool? ?? false,
    );
  }
}
