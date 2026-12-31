import 'package:delivery_manager/features/coupons/domain/entities/coupon.dart';
import 'package:equatable/equatable.dart';

/// An advertising campaign (the owner's ask, 2026-12-09): a name for the
/// coupon codes the manager spreads outside the app, to judge what they
/// brought together.
class Campaign extends Equatable {
  final int id;
  final String name;
  final String? description;

  /// Whether a customer may use only one of its codes, once.
  final bool oncePerCustomer;
  final int codesCount;
  final int activeCodesCount;

  /// Its first code's first day and its last code's last; null without a
  /// code.
  final DateTime? startsOn;
  final DateTime? endsOn;

  /// What its codes brought, on the list only: the orders placed with them,
  /// their customers, and the discount on those delivered, in dinars.
  final int orders;
  final int customers;
  final int discount;

  const Campaign({
    required this.id,
    required this.name,
    this.description,
    this.oncePerCustomer = false,
    this.codesCount = 0,
    this.activeCodesCount = 0,
    this.startsOn,
    this.endsOn,
    this.orders = 0,
    this.customers = 0,
    this.discount = 0,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    oncePerCustomer,
    codesCount,
    activeCodesCount,
    startsOn,
    endsOn,
    orders,
    customers,
    discount,
  ];
}

/// The completed orders the same customers placed later without these codes.
class ResultsAfter extends Equatable {
  final int customers;
  final int orders;
  final int sales;
  final int platformEarned;

  const ResultsAfter({
    required this.customers,
    required this.orders,
    required this.sales,
    required this.platformEarned,
  });

  @override
  List<Object?> get props => [customers, orders, sales, platformEarned];
}

/// The orders placed with the codes on one local day.
class DayCount extends Equatable {
  final DateTime day;
  final int orders;

  const DayCount({required this.day, required this.orders});

  @override
  List<Object?> get props => [day, orders];
}

/// A restaurant the codes' orders went to, and how many.
class RestaurantCount extends Equatable {
  final int id;
  final String name;
  final int orders;

  /// Whether the restaurant is a shop.
  final bool isStore;

  const RestaurantCount({
    required this.id,
    required this.name,
    required this.orders,
    this.isStore = false,
  });

  @override
  List<Object?> get props => [id, name, orders, isStore];
}

/// What a set of codes brought, as the server works it out
/// (`CampaignResults`): money in dinars, counted on the delivered orders.
class CampaignResults extends Equatable {
  final int orders;
  final int delivered;
  final int failed;
  final int inProgress;
  final int customers;

  /// Customers with no completed order before their first one with the codes.
  final int newCustomers;
  final int discountPlatform;
  final int discountRestaurants;
  final int sales;

  /// Null without a delivered order.
  final int? averageOrder;

  /// The platform's commissions on these orders.
  final int platformEarned;
  final ResultsAfter after;

  /// Its share of these orders and of the later ones, less the discount it
  /// paid.
  final int platformBalance;

  /// Null without a new customer.
  final int? costPerNewCustomer;

  /// The local days with an order, oldest first; empty on a code's line.
  final List<DayCount> byDay;

  /// The restaurants with the most orders; empty on a code's line.
  final List<RestaurantCount> restaurants;

  const CampaignResults({
    required this.orders,
    required this.delivered,
    required this.failed,
    required this.inProgress,
    required this.customers,
    required this.newCustomers,
    required this.discountPlatform,
    required this.discountRestaurants,
    required this.sales,
    this.averageOrder,
    required this.platformEarned,
    required this.after,
    required this.platformBalance,
    this.costPerNewCustomer,
    this.byDay = const [],
    this.restaurants = const [],
  });

  @override
  List<Object?> get props => [
    orders,
    delivered,
    failed,
    inProgress,
    customers,
    newCustomers,
    discountPlatform,
    discountRestaurants,
    sales,
    averageOrder,
    platformEarned,
    after,
    platformBalance,
    costPerNewCustomer,
    byDay,
    restaurants,
  ];
}

/// A code on its campaign's page, and what it brought alone.
class CampaignCode extends Equatable {
  final int id;
  final String code;

  /// `subtotal`, `delivery_fee` or `final_total`.
  final String discountTarget;

  /// `percentage` or `fixed`.
  final String type;
  final int value;
  final String status;

  /// `manager`, `restaurant` or `loyalty`: who pays its discount.
  final String issuerType;
  final CampaignResults results;

  const CampaignCode({
    required this.id,
    required this.code,
    required this.discountTarget,
    required this.type,
    required this.value,
    required this.status,
    required this.issuerType,
    required this.results,
  });

  @override
  List<Object?> get props => [
    id,
    code,
    discountTarget,
    type,
    value,
    status,
    issuerType,
    results,
  ];
}

/// Codes made together (the owner's ask, 2026-12-30), alike but for their code:
/// all of them, to hand them out.
class CodeBatch extends Equatable {
  final DateTime? madeAt;

  /// As in [CampaignCode].
  final String type;
  final int value;
  final String discountTarget;
  final List<String> codes;

  const CodeBatch({
    this.madeAt,
    required this.type,
    required this.value,
    required this.discountTarget,
    required this.codes,
  });

  @override
  List<Object?> get props => [madeAt, type, value, discountTarget, codes];
}

/// A campaign's page: what its codes brought together, those made together
/// (the last made first), and a line per code, read as the page is scrolled.
class CampaignDetails extends Equatable {
  /// The lines that come at once.
  static const pageSize = 10;

  final Campaign campaign;
  final CampaignResults results;
  final List<CodeBatch> batches;
  final List<CampaignCode> codes;

  const CampaignDetails({
    required this.campaign,
    required this.results,
    this.batches = const [],
    required this.codes,
  });

  bool get hasMoreCodes => codes.length < campaign.codesCount;

  CampaignDetails copyWith({Campaign? campaign, List<CampaignCode>? codes}) =>
      CampaignDetails(
        campaign: campaign ?? this.campaign,
        results: results,
        batches: batches,
        codes: codes ?? this.codes,
      );

  @override
  List<Object?> get props => [campaign, results, batches, codes];
}

/// A code's own page: the coupon and what it brought.
class CouponResults extends Equatable {
  final Coupon coupon;
  final CampaignResults results;

  const CouponResults({required this.coupon, required this.results});

  @override
  List<Object?> get props => [coupon, results];
}

/// A page of campaigns, the newest first.
class CampaignsPage extends Equatable {
  final List<Campaign> campaigns;
  final int currentPage;
  final bool hasMore;

  const CampaignsPage({
    required this.campaigns,
    required this.currentPage,
    required this.hasMore,
  });

  @override
  List<Object?> get props => [campaigns, currentPage, hasMore];
}

/// The campaigns asked for: whose name holds [search] (empty: all).
class CampaignsQuery extends Equatable {
  final String search;
  final int page;

  const CampaignsQuery({this.search = '', this.page = 1});

  CampaignsQuery nextPage() => CampaignsQuery(search: search, page: page + 1);

  @override
  List<Object?> get props => [search, page];
}

/// A campaign to make ([id] null) or to rename.
class CampaignDraft extends Equatable {
  final int? id;
  final String name;
  final String? description;
  final bool oncePerCustomer;

  const CampaignDraft({
    this.id,
    required this.name,
    this.description,
    required this.oncePerCustomer,
  });

  @override
  List<Object?> get props => [id, name, description, oncePerCustomer];
}
