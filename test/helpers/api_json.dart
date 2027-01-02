/// Response bodies shaped like the Laravel backend's, so data sources parse
/// what the real API sends. Feature payloads (users, coupons, zones, the
/// bank...) are
/// added here as their tests are written, copied from the controllers.
library;

/// `{success: true, message, data}`, the usual Laravel success envelope.
Map<String, dynamic> ok(Object? data, {String message = 'OK'}) => {
  'success': true,
  'message': message,
  'data': data,
};

/// `{success: false, message}`, the usual error body (400/403/404/500).
Map<String, dynamic> failure(String message, {String? errorCode}) => {
  'success': false,
  'message': message,
  'error_code': ?errorCode,
};

/// A 422 body: Laravel's validation message plus one list of messages per field.
Map<String, dynamic> validationError(
  Map<String, List<String>> errors, {
  String message = 'The given data was invalid.',
}) => {'message': message, 'errors': errors};

/// The 422 of the controllers that catch the validation themselves
/// (BaseController::validationError): the same errors in the app's envelope.
Map<String, dynamic> validationFailure(
  Map<String, List<String>> errors, {
  String message = 'Validation failed',
}) => {
  'success': false,
  'message': message,
  'error_code': 'VALIDATION_ERROR',
  'errors': errors,
};

/// A Laravel paginator page (`->paginate()`), as returned inside `data`.
Map<String, dynamic> laravelPage(
  List<Object?> items, {
  int currentPage = 1,
  int lastPage = 1,
  int perPage = 15,
  int? total,
}) => {
  'data': items,
  'current_page': currentPage,
  'last_page': lastPage,
  'per_page': perPage,
  'total': total ?? items.length,
};

/// An HTML error page, like a PHP fatal error or a proxy's 502.
const htmlErrorPage =
    '<!DOCTYPE html><html><body><h1>502 Bad Gateway</h1></body></html>';

// ---------------------------------------------------------------- Auth

/// A user as the backend's UserResource sends it: the manager, approved.
Map<String, dynamic> userJson({
  int id = 7,
  String name = 'Karim Haddad',
  String email = 'karim@example.dz',
  String phone = '0550123456',
  String role = 'manager',
  String? status = 'active',
  String? emailVerifiedAt = '2026-09-01T10:00:00.000000Z',
  bool hasPassword = true,
}) => {
  'id': id,
  'name': name,
  'email': email,
  'role': role,
  'phone': phone,
  'trust_level': 'new',
  'email_verified_at': emailVerifiedAt,
  'status': status,
  'approved_by': null,
  'approved_at': null,
  'rejection_reason': null,
  'has_password': hasPassword,
  'created_at': '2026-09-01T09:00:00.000000Z',
  'updated_at': '2026-09-01T09:00:00.000000Z',
};

/// GET /auth/user's `data`, which is the manager's profile: the signed-in
/// account as UserResource sends it.
Map<String, dynamic> profileJson({
  int id = 7,
  String name = 'Karim Haddad',
  String email = 'karim@example.dz',
  String phone = '0550123456',
}) => userJson(id: id, name: name, email: email, phone: phone);

/// The login/register answer: AuthResource inside the success envelope.
Map<String, dynamic> authJson({
  Map<String, dynamic>? user,
  String token = '1|abcdef',
  String message = 'Login successful',
}) => ok({'user': user ?? userJson(), 'token': token}, message: message);

/// The answer to "send me a code": where it went and when a new one may be asked.
Map<String, dynamic> otpSentJson({
  String email = 'karim@example.dz',
  int expiresIn = 600,
  int resendCountdown = 60,
}) => ok({
  'email': email,
  'expires_in': expiresIn,
  'resend_countdown': resendCountdown,
});

// -------------------------------------------------------------- Amounts

/// An amount the way PHP's `number_format($x, 2)` writes it: "2,455.00".
String phpMoney(num amount) {
  final fixed = amount.toStringAsFixed(2);
  final whole = fixed.split('.').first;
  final grouped = whole.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]},',
  );
  return '$grouped.${fixed.split('.').last}';
}

/// The number the server gives order [id] in these tests: as long as a real
/// one (ORD, the moment the order was placed and four digits, 21 characters:
/// `Order::generateOrderNumber`), so that a line too short for a real number
/// overflows here too.
String orderNumberOf(int id) =>
    'ORD20260930103000${id.toString().padLeft(4, '0')}';

// ---------------------------------------------------------------- Users

/// One account of GET /manager/users (UserManagementController::getUsers):
/// the user's columns, the role the model appends, its Spatie roles and, for
/// a customer, its trust level under `customer`.
Map<String, dynamic> managedUserJson({
  int id = 12,
  String name = 'Yacine Bouzid',
  String email = 'yacine@example.dz',
  String? phone = '0661234567',
  String role = 'driver',
  String? storeType,
  String? placeName,
  int? kindId,
  String status = 'pending_approval',
  String? emailVerifiedAt = '2026-09-29T08:00:00.000000Z',
  String? rejectionReason,
  String createdAt = '2026-09-29T07:55:00.000000Z',
}) => {
  'id': id,
  'name': name,
  'email': email,
  'phone': phone,
  'status': status,
  'google_id': null,
  'approved_by': status == 'active' ? 7 : null,
  'approved_at': status == 'active' ? '2026-09-29T09:00:00.000000Z' : null,
  'rejection_reason': rejectionReason,
  'email_verified_at': emailVerifiedAt,
  'created_at': createdAt,
  'updated_at': createdAt,
  'role': role,
  // A shop's account has the role `restaurant` too: this tells them apart
  'store_type': storeType ?? (role == 'restaurant' ? 'restaurant' : null),
  'place_name': placeName,
  'restaurant_id': role == 'restaurant' ? id + 100 : null,
  'kind_id': kindId,
  'has_password': false,
  'customer': role == 'customer' ? {'user_id': id, 'trust_level': 'new'} : null,
  'roles': [
    {'id': 3, 'name': role, 'guard_name': 'web'},
  ],
};

/// GET /manager/users: one page of accounts, and where it is in the list.
Map<String, dynamic> usersPageJson(
  List<Map<String, dynamic>> users, {
  int currentPage = 1,
  int lastPage = 1,
  int? total,
}) => ok({
  'data': users,
  'pagination': {
    'current_page': currentPage,
    'last_page': lastPage,
    'per_page': 20,
    'total': total ?? users.length,
  },
}, message: 'Users retrieved successfully');

/// What an approval, a refusal, a suspension or an activation answers: the
/// account's new status (UserManagementController).
Map<String, dynamic> userDecisionJson({
  int id = 12,
  required String status,
  String? rejectionReason,
  String message = 'User approved successfully',
}) => ok({
  'id': id,
  'name': 'Yacine Bouzid',
  'email': 'yacine@example.dz',
  'status': status,
  'rejection_reason': rejectionReason,
}, message: message);

// -------------------------------------------------------------- Coupons

/// One coupon as CouponController's manager endpoints send it: its columns
/// (its days at midnight UTC), who issued it, its restaurant and its zones
/// (pivots and all), how many times it was used, its campaign and the one
/// customer it is for ([customerId] alone: the account is gone).
Map<String, dynamic> couponJson({
  int id = 31,
  String code = 'RENTREE10',
  String type = 'percentage',
  int value = 10,
  String status = 'active',
  String startDate = '2026-09-25',
  String endDate = '2026-10-31',
  String discountTarget = 'subtotal',
  int? maxUsesTotal = 100,
  int? maxUsesPerCustomer = 1,
  int? minOrderValue = 1500,
  int? maxDiscountAmount = 500,
  String? description = 'The first orders of the school year',
  int usagesCount = 12,
  String issuerType = 'manager',
  Map<String, dynamic>? restaurant = const {
    'id': 4,
    'name': 'Pizzeria Le Phare',
  },
  List<Map<String, dynamic>> zones = const [],
  bool isSingleDish = false,
  bool isStackable = false,
  bool isFirstOrderOnly = false,
  int? maxDishes,
  int? maxOrderValue,
  Map<String, dynamic>? campaign,
  Map<String, dynamic>? customer,
  int? customerId,
}) => {
  'id': id,
  'code': code,
  'type': type,
  'value': value,
  'issuer_type': issuerType,
  'issuer_user_id': 7,
  'delivery_zone_ids': null,
  'status': status,
  'start_date': '${startDate}T00:00:00.000000Z',
  'end_date': '${endDate}T00:00:00.000000Z',
  'max_uses_total': maxUsesTotal,
  'max_uses_per_customer': maxUsesPerCustomer,
  'min_order_value': minOrderValue,
  'max_discount_amount': maxDiscountAmount,
  'discount_target': discountTarget,
  'is_stackable': isStackable,
  'is_single_dish': isSingleDish,
  'is_first_order_only': isFirstOrderOnly,
  'max_dishes': maxDishes,
  'max_order_value': maxOrderValue,
  'description': description,
  'restricted_to_customer_id': customerId ?? customer?['id'],
  'campaign_id': campaign?['id'],
  'created_at': '2026-09-24T09:00:00.000000Z',
  'updated_at': '2026-09-24T09:00:00.000000Z',
  'usages_count': usagesCount,
  'issuer': {'id': 7, 'name': 'Karim Haddad', 'role': 'manager'},
  'campaign': campaign,
  'restricted_to_customer': customer,
  'restaurants': [
    if (restaurant != null)
      {
        'store_type': 'restaurant',
        ...restaurant,
        'pivot': {'coupon_id': id, 'restaurant_id': restaurant['id']},
      },
  ],
  'coupon_zones': [
    for (final zone in zones)
      {
        'id': zone['id'],
        'name': zone['name'],
        'pivot': {'coupon_id': id, 'coupon_zone_id': zone['id']},
      },
  ],
};

/// GET /manager/coupons: Laravel's paginator inside `data`, 20 a page.
Map<String, dynamic> couponsPageJson(
  List<Map<String, dynamic>> coupons, {
  int currentPage = 1,
  int lastPage = 1,
  int? total,
}) => {
  'success': true,
  'data': laravelPage(
    coupons,
    currentPage: currentPage,
    lastPage: lastPage,
    perPage: 20,
    total: total,
  ),
};

// ---------------------------------------------------- The shops' catalog

/// A product of the shops' catalog as CatalogController sends it to a manager.
Map<String, dynamic> catalogProductJson({
  int id = 4,
  String status = 'verified',
  String name = 'Semoule fine',
  String? brand,
  String? size,
  String? nameAr,
  String unit = 'kg',
  int? weightGrams,
  String? barcode = '6130012345678',
  String? imageUrl = 'http://test.local/storage/catalog/semoule.jpg',
  int? storeCategoryId = 1,
  String? source,
  String? verifiedAt = '2026-09-29T10:00:00.000000Z',
}) => {
  'id': id,
  'status': status,
  'name': name,
  'brand': brand,
  'size': size,
  'name_ar': nameAr,
  'unit': unit,
  'weight_grams': weightGrams,
  'barcode': barcode,
  'image_url': imageUrl,
  'store_category_id': storeCategoryId,
  'source': source,
  'verified_at': verifiedAt,
};

/// GET /manager/catalog-products: a page of the catalog, by name.
Map<String, dynamic> catalogPageJson(
  List<Map<String, dynamic>> products, {
  int currentPage = 1,
  bool hasMore = false,
}) => ok({
  'products': products,
  'pagination': {
    'current_page': currentPage,
    'last_page': hasMore ? currentPage + 1 : currentPage,
    'per_page': 10,
    'total': products.length,
    'has_more_pages': hasMore,
  },
}, message: 'Catalog retrieved successfully');

/// GET /catalog/sync: a page of the catalog for a phone that scans; the last
/// one brings the categories and the kinds of shops, without their counts.
Map<String, dynamic> catalogSyncJson(
  List<Map<String, dynamic>> products, {
  String? cursor = '2026-09-29 10:00:00|4',
  bool hasMore = false,
  List<Map<String, dynamic>>? categories,
  List<Map<String, dynamic>>? kinds,
}) => ok({
  'products': products,
  'cursor': cursor,
  'has_more': hasMore,
  if (!hasMore) ...{
    'categories': [
      for (final category in categories ?? [storeCategoryJson()])
        {...category}..remove('products_count'),
    ],
    'kinds': [
      for (final kind
          in kinds ?? [kindJson(id: 2, nameEn: 'Stores', storeType: 'store')])
        {...kind}..remove('places_count'),
    ],
  },
}, message: 'Catalog retrieved successfully');

/// A check as CatalogCheckController sends it: [before] and [after] hold only
/// the fields that changed.
Map<String, dynamic> catalogCheckJson({
  int id = 31,
  String uuid = '0b9cbb1e-7c7e-4f0e-9f0a-5d8f0f6f4b11',
  String? barcode = '6130012345678',
  String result = 'corrected',
  String state = 'applied',
  String? reason,
  Map<String, dynamic> before = const {'name': 'Semoule fine'},
  Map<String, dynamic> after = const {'name': 'Semoule extra fine'},
  List<String>? taken,
  String? note,
  String? decisionNote,
  String checkedAt = '2026-09-30T09:12:00.000000Z',
  String? decidedAt,
  String? by = 'Yacine Manager',
  String? decidedBy,
  Map<String, dynamic>? visit,
  Map<String, dynamic>? product,
}) => {
  'id': id,
  'uuid': uuid,
  'barcode': barcode,
  'result': result,
  'state': state,
  'reason': reason,
  'before': before,
  'after': after,
  'taken': taken,
  'note': note,
  'decision_note': decisionNote,
  'checked_at': checkedAt,
  'decided_at': decidedAt,
  'by': by,
  'decided_by': decidedBy,
  'visit': visit,
  'product': ?product,
};

/// GET /catalog/checks and /catalog/visits: [rows] under their [name].
Map<String, dynamic> catalogRowsJson(
  String name,
  List<Map<String, dynamic>> rows, {
  bool hasMore = false,
}) => ok({
  name: rows,
  'pagination': {
    'current_page': 1,
    'last_page': hasMore ? 2 : 1,
    'per_page': 10,
    'total': rows.length,
    'has_more_pages': hasMore,
  },
});

/// A visit to a shop as CatalogScanController lists it.
Map<String, dynamic> catalogVisitJson({
  String uuid = '5d1f7c52-2f0e-4a53-8f55-0d8f2a6b9c11',
  String place = 'Superette Nour',
  String? city = 'Blida',
  String? address,
  String? note,
  int scanned = 34,
  String startedAt = '2026-09-30T09:00:00.000000Z',
  String? finishedAt = '2026-09-30T11:30:00.000000Z',
  String? by = 'Yacine Manager',
  Map<String, int> results = const {'confirmed': 20, 'corrected': 5},
}) => {
  'uuid': uuid,
  'place': place,
  'city': city,
  'address': address,
  'note': note,
  'scanned': scanned,
  'started_at': startedAt,
  'finished_at': finishedAt,
  'by': by,
  'results': {
    for (final result in const [
      'confirmed',
      'corrected',
      'added',
      'to_finish',
      'removed',
    ])
      result: results[result] ?? 0,
  },
};

/// A category of the shops' products as StoreCategoryController sends it.
Map<String, dynamic> storeCategoryJson({
  int id = 1,
  String nameAr = 'الدقيق والسميد',
  String nameFr = 'Farines et semoules',
  String nameEn = 'Flour & semolina',
  List<int> kindIds = const [],
  int productsCount = 12,
}) => {
  'id': id,
  'name_ar': nameAr,
  'name_fr': nameFr,
  'name_en': nameEn,
  'kind_ids': kindIds,
  'products_count': productsCount,
};

/// Every answer about the categories: all of them, in the manager's order.
Map<String, dynamic> storeCategoriesJson(
  List<Map<String, dynamic>> categories,
) => ok({
  'categories': categories,
  'pagination': {
    'current_page': 1,
    'last_page': 1,
    'per_page': 100,
    'total': categories.length,
  },
}, message: 'Categories retrieved successfully');

// ---------------------------------------------------- The kinds of places

/// A kind of place on the customer's home as KindController sends it.
Map<String, dynamic> kindJson({
  int id = 1,
  String nameAr = 'المطاعم',
  String nameFr = 'Restaurants',
  String nameEn = 'Restaurants',
  String storeType = 'restaurant',
  String imageUrl = 'http://test.local/images/kinds/restaurant.png',
  bool isActive = true,
  int placesCount = 7,
}) => {
  'id': id,
  'name_ar': nameAr,
  'name_fr': nameFr,
  'name_en': nameEn,
  'store_type': storeType,
  'image_url': imageUrl,
  'is_active': isActive,
  'places_count': placesCount,
};

/// Every answer about the kinds: all of them, in the home's order.
Map<String, dynamic> kindsJson(List<Map<String, dynamic>> kinds) => ok({
  'kinds': kinds,
  'pagination': {
    'current_page': 1,
    'last_page': 1,
    'per_page': 100,
    'total': kinds.length,
  },
}, message: 'Kinds retrieved successfully');

// ------------------------------------------------------------ Campaigns

/// A campaign as ManagerCampaignsController sends it: its codes and their
/// days (from the first code's first day to the last code's last); on the
/// list ([brought]) also what its codes brought.
Map<String, dynamic> campaignJson({
  int id = 8,
  String name = 'Ramadan',
  String? description = 'Facebook and the flyers',
  bool oncePerCustomer = false,
  int codesCount = 3,
  int activeCodesCount = 2,
  String? startsOn = '2026-03-01',
  String? endsOn = '2026-03-30',
  bool brought = true,
  int orders = 95,
  int customers = 80,
  int discount = 39000,
}) => {
  'id': id,
  'name': name,
  'description': description,
  'once_per_customer': oncePerCustomer,
  'codes_count': codesCount,
  'active_codes_count': activeCodesCount,
  'starts_on': startsOn,
  'ends_on': endsOn,
  'created_at': '2026-02-20T09:00:00.000000Z',
  if (brought) ...{
    'orders': orders,
    'customers': customers,
    'discount': discount,
  },
};

/// GET /manager/campaigns: a page of campaigns, newest first.
Map<String, dynamic> campaignsPageJson(
  List<Map<String, dynamic>> campaigns, {
  int currentPage = 1,
  bool hasMore = false,
}) => ok({
  'campaigns': campaigns,
  'pagination': {
    'current_page': currentPage,
    'last_page': hasMore ? currentPage + 1 : currentPage,
    'per_page': 10,
    'total': campaigns.length,
    'has_more_pages': hasMore,
  },
}, message: 'Campaigns retrieved successfully');

/// What a set of codes brought (CampaignResults): its numbers, those the
/// server works out from them as it does, and for a whole set the days and
/// the restaurants (null: a code's line on a campaign's page, which has
/// neither).
Map<String, dynamic> campaignResultsJson({
  int orders = 12,
  int delivered = 9,
  int failed = 2,
  int customers = 10,
  int newCustomers = 6,
  int discountPlatform = 2700,
  int discountRestaurants = 500,
  int sales = 36000,
  int platformEarned = 4100,
  int afterCustomers = 4,
  int afterOrders = 7,
  int afterSales = 21000,
  int afterPlatformEarned = 2300,
  List<Map<String, dynamic>>? byDay = const [
    {'date': '2026-03-01', 'orders': 5},
    {'date': '2026-03-02', 'orders': 4},
    {'date': '2026-03-04', 'orders': 3},
  ],
  List<Map<String, dynamic>>? restaurants = const [
    {
      'id': 4,
      'name': 'Pizzeria Le Phare',
      'store_type': 'restaurant',
      'orders': 8,
    },
    {'id': 9, 'name': 'Tacos Hydra', 'store_type': 'restaurant', 'orders': 4},
  ],
}) => {
  'orders': orders,
  'delivered': delivered,
  'failed': failed,
  'in_progress': orders - delivered - failed,
  'customers': customers,
  'new_customers': newCustomers,
  'discount_platform': discountPlatform,
  'discount_restaurants': discountRestaurants,
  'sales': sales,
  'average_order': delivered > 0 ? (sales / delivered).round() : null,
  'platform_earned': platformEarned,
  'after': {
    'customers': afterCustomers,
    'orders': afterOrders,
    'sales': afterSales,
    'platform_earned': afterPlatformEarned,
  },
  'platform_balance': platformEarned + afterPlatformEarned - discountPlatform,
  'cost_per_new_customer': newCustomers > 0
      ? (discountPlatform / newCustomers).round()
      : null,
  'by_day': ?byDay,
  'restaurants': ?restaurants,
};

/// A code on its campaign's page: its columns, and what it brought alone.
Map<String, dynamic> campaignCodeJson({
  int id = 31,
  String code = 'FB10',
  String discountTarget = 'subtotal',
  String type = 'percentage',
  int value = 10,
  String status = 'active',
  String issuerType = 'manager',
  Map<String, dynamic>? results,
}) => {
  'id': id,
  'code': code,
  'discount_target': discountTarget,
  'type': type,
  'value': value,
  'status': status,
  'issuer_type': issuerType,
  'start_date': '2026-03-01T00:00:00.000000Z',
  'end_date': '2026-03-30T00:00:00.000000Z',
  'results':
      results ?? campaignResultsJson(byDay: null, restaurants: null),
};

/// Codes made together: their moment, their discount, and all of them.
Map<String, dynamic> campaignBatchJson({
  String madeAt = '2026-02-28T09:05:00.000000Z',
  String type = 'percentage',
  int value = 10,
  String discountTarget = 'subtotal',
  List<String> codes = const ['HANYA7K4RWX2F', 'HANYA3RY9FHKW'],
}) => {
  'made_at': madeAt,
  'type': type,
  'value': value,
  'discount_target': discountTarget,
  'codes': codes,
};

/// GET /manager/campaigns/{id}: the campaign and a [page] of its codes, a line
/// each, oldest first ([total] in all, those given unless told); with the
/// first page, what they brought together and those made together.
Map<String, dynamic> campaignDetailsJson({
  Map<String, dynamic>? campaign,
  Map<String, dynamic>? results,
  List<Map<String, dynamic>> batches = const [],
  List<Map<String, dynamic>>? codes,
  int page = 1,
  int? total,
}) {
  final lines = codes ?? [campaignCodeJson()];
  final count = total ?? lines.length;
  final off = lines.where((code) => code['status'] != 'active').length;
  return ok({
    'campaign':
        campaign ??
        campaignJson(
          codesCount: count,
          activeCodesCount: count - off,
          brought: false,
        ),
    'codes': lines,
    'pagination': {
      'current_page': page,
      'last_page': count == 0 ? 1 : (count / 10).ceil(),
      'per_page': 10,
      'total': count,
      'has_more_pages': page * 10 < count,
    },
    if (page == 1) ...{
      'results': results ?? campaignResultsJson(),
      'batches': batches,
    },
  }, message: 'Campaign retrieved successfully');
}

/// GET /manager/coupons/{id}: the coupon and what it brought.
Map<String, dynamic> couponResultsJson({
  Map<String, dynamic>? coupon,
  Map<String, dynamic>? results,
}) => ok({
  'coupon': coupon ?? couponJson(),
  'results': results ?? campaignResultsJson(),
}, message: 'Coupon retrieved successfully');

/// A coupon zone (CouponController::managerZonesIndex): its position as the
/// decimal strings MySQL gives.
/// A delivery zone (where customers can order) as `/manager/delivery-zones`
/// sends it (DeliveryZone: MySQL's decimals as strings).
Map<String, dynamic> deliveryAreaJson({
  int id = 1,
  String name = 'Alger Centre',
  String? description = 'The Grande Poste and Didouche Mourad',
  String latitude = '36.75380000',
  String longitude = '3.05880000',
  String radiusKm = '5.00',
  bool isActive = true,
}) => {
  'id': id,
  'name': name,
  'description': description,
  'latitude': latitude,
  'longitude': longitude,
  'radius_km': radiusKm,
  'is_active': isActive,
  'created_at': '2026-09-01T08:00:00.000000Z',
  'updated_at': '2026-09-01T08:00:00.000000Z',
};

/// GET /manager/delivery-zones.
Map<String, dynamic> deliveryAreasJson(List<Map<String, dynamic>> zones) =>
    ok({'zones': zones, 'total': zones.length});

/// A slot of the delivery fee by hour as `/manager/delivery-fee-sessions`
/// sends it (DeliveryFeeSessionController::row): its day, its hours on the
/// local clock, its own price per metre (PHP's float) and its switch.
Map<String, dynamic> deliveryFeeSessionJson({
  int id = 1,
  String day = 'friday',
  String startTime = '22:00',
  String endTime = '06:00',
  num pricePerMeter = 0.05,
  bool isActive = true,
}) => {
  'id': id,
  'day': day,
  'start_time': startTime,
  'end_time': endTime,
  'price_per_meter': pricePerMeter,
  'is_active': isActive,
};

/// GET /manager/delivery-fee-sessions: the week's slots, by day from Sunday,
/// then by the hour they start.
Map<String, dynamic> deliveryFeeSessionsJson(
  List<Map<String, dynamic>> sessions,
) => ok({
  'sessions': sessions,
  'pagination': {
    'current_page': 1,
    'last_page': 1,
    'per_page': 100,
    'total': sessions.length,
  },
}, message: 'Delivery fee sessions retrieved successfully');

/// A level of the delivery fee in the rain as `/manager/rain-fee` sends it
/// (RainFeeController::level): from so much rain in the hour (PHP's float, 2
/// for a whole one), so many DZD more.
Map<String, dynamic> rainFeeLevelJson({
  int id = 1,
  num minMmPerHour = 2,
  int extraFee = 60,
}) => {'id': id, 'min_mm_per_hour': minMmPerHour, 'extra_fee': extraFee};

/// A delivery zone switched on, as the rain page reads it now
/// (RainFeeController::zonesNow): the forecast's rain this hour (null when
/// met.no gave none) and what a delivery there pays for the rain now.
Map<String, dynamic> rainZoneJson({
  int zoneId = 4,
  String zoneName = 'Algiers',
  num? mm = 1.4,
  int extra = 30,
}) => {'zone_id': zoneId, 'zone_name': zoneName, 'mm': mm, 'extra': extra};

/// The rain page, as every answer of `/manager/rain-fee`,
/// `/manager/rain-fee-levels` and `/manager/rain-override` carries it
/// (RainFeeController::page).
Map<String, dynamic> rainFeeJson({
  bool enabled = true,
  List<Map<String, dynamic>> levels = const [],
  Map<String, dynamic>? override,
  List<Map<String, dynamic>> now = const [],
}) => ok({
  'enabled': enabled,
  'levels': levels,
  'pagination': {
    'current_page': 1,
    'last_page': 1,
    'per_page': 100,
    'total': levels.length,
  },
  'override': override,
  'now': now,
}, message: 'Delivery fee in rain retrieved successfully');

Map<String, dynamic> couponZoneJson({
  int id = 3,
  String name = 'Bab Ezzouar',
  String? description = 'Around the university',
  String? latitude = '36.7167000',
  String? longitude = '3.1833000',
  String? radiusKm = '2.50',
  bool isActive = true,
}) => {
  'id': id,
  'created_by': 7,
  'name': name,
  'description': description,
  'latitude': latitude,
  'longitude': longitude,
  'radius_km': radiusKm,
  'is_active': isActive,
};

/// One restaurant of GET /manager/restaurants (ManagerController::
/// getRestaurants): every restaurant, open or not, and every shop
/// ([storeType] `store`).
Map<String, dynamic> managerRestaurantJson({
  int id = 4,
  String name = 'Pizzeria Le Phare',
  String storeType = 'restaurant',
  bool isOpen = false,
  String status = 'active',
}) => {
  'id': id,
  'name': name,
  'store_type': storeType,
  'description': 'Pizzas au feu de bois',
  'phone': '0215550101',
  'email': null,
  'address': 'Rue Didouche Mourad, Alger',
  // decimal:8 columns come as strings; the rating is cast to a float
  'latitude': '36.75380000',
  'longitude': '3.05880000',
  'image': null,
  'status': status,
  'is_open': isOpen,
  'opening_hours': null,
  'rating': 4.5,
  'total_reviews': 20,
  'owner': {'id': 21, 'name': 'Samir Benali', 'email': 'samir@example.dz'},
  'performance_metrics': {
    'total_orders': 40,
    'completed_orders': 35,
    'cancelled_orders': 2,
    'pending_orders': 3,
    'total_revenue': '87,500.00',
    'average_order_value': '2,500.00',
    'completion_rate': 87.5,
    'cancellation_rate': 5.0,
    'recent_orders_30_days': 12,
  },
  'created_at': '2026-08-01T09:00:00.000000Z',
  'updated_at': '2026-09-29T09:00:00.000000Z',
};

/// GET /manager/restaurants: a page of restaurants and the platform's sums
/// (its pages beside the list, as `pagination`).
Map<String, dynamic> managerRestaurantsJson(
  List<Map<String, dynamic>> restaurants, {
  int currentPage = 1,
  int lastPage = 1,
}) => {
  'success': true,
  'message': 'Restaurants retrieved successfully',
  'data': restaurants,
  'pagination': {
    'current_page': currentPage,
    'last_page': lastPage,
    'per_page': 100,
    'total': restaurants.length,
    'from': restaurants.isEmpty ? null : 1,
    'to': restaurants.length,
  },
  'summary': {
    'total_restaurants': restaurants.length,
    'active_restaurants': restaurants.length,
    'open_restaurants': 0,
    'total_orders_all_restaurants': 40,
    'total_revenue_all_restaurants': '87,500.00',
    'average_rating': 4.5,
    'top_performing_restaurant': null,
  },
};

/// A restaurant's commission as `/manager/restaurant-commissions` sends it,
/// or a driver's as `/manager/driver-commissions` does ([driver]): their own
/// rate (null: the global one) and the rate their orders are charged.
Map<String, dynamic> commissionJson({
  bool driver = false,
  int id = 4,
  String name = 'Pizzeria Le Phare',
  String storeType = 'restaurant',
  num? own,
  num effective = 10,
}) => {
  'id': id,
  'name': name,
  if (driver) ...{
    'system_manager_delivery_fee_percentage': own,
    'effective_delivery_fee_percentage': effective,
  } else ...{
    'store_type': storeType,
    'system_manager_order_percentage': own,
    'effective_order_percentage': effective,
  },
};

/// The most a driver carries in one order as `/manager/driver-weight-limits`
/// sends it: their own limit (null: the general one) and the one that counts.
Map<String, dynamic> weightLimitJson({
  int id = 12,
  String name = 'Karim',
  int? own,
  int effective = 15,
}) => {
  'id': id,
  'name': name,
  'max_weight_kg': own,
  'effective_max_weight_kg': effective,
};

/// GET /manager/restaurant-commissions (or /manager/driver-commissions,
/// [driver]): a page by name, with the global rate.
Map<String, dynamic> commissionsJson(
  List<Map<String, dynamic>> items, {
  bool driver = false,
  num global = 10,
  int currentPage = 1,
  int lastPage = 1,
}) => {
  'success': true,
  'message': driver
      ? 'Driver commissions retrieved successfully'
      : 'Restaurant commissions retrieved successfully',
  'data': items,
  driver ? 'global_delivery_fee_percentage' : 'global_order_percentage': global,
  'pagination': {
    'current_page': currentPage,
    'last_page': lastPage,
    'per_page': 10,
    'total': items.length,
  },
};

// ------------------------------------------------------------- Settings

/// One platform setting as SettingsController sends it (its description in
/// the reader's language).
Map<String, dynamic> settingJson({
  int id = 1,
  String key = 'fixed_delivery_fee',
  String value = '150',
  Object? typedValue = 150.0,
  String type = 'decimal',
  String category = 'delivery',
  String description = 'Fixed delivery fee in DZD',
  bool isPublic = true,
}) => {
  'id': id,
  'key': key,
  'value': value,
  'typed_value': typedValue,
  'description': description,
  'type': type,
  'category': category,
  'is_public': isPublic,
  'created_at': '2026-09-01T09:00:00.000000Z',
  'updated_at': '2026-09-29T09:00:00.000000Z',
};

/// GET /manager/settings: one page of settings (50 at most).
Map<String, dynamic> settingsPageJson(
  List<Map<String, dynamic>> settings, {
  int currentPage = 1,
  int lastPage = 1,
  int? total,
}) => {
  'success': true,
  'message': 'Settings retrieved successfully',
  'data': settings,
  'pagination': {
    'current_page': currentPage,
    'last_page': lastPage,
    'per_page': 50,
    'total': total ?? settings.length,
    'from': settings.isEmpty ? null : 1,
    'to': settings.length,
  },
  'filters_applied': {
    'category': null,
    'is_public': null,
    'search': null,
    'sort_by': 'category',
    'sort_order': 'asc',
  },
};

// ----------------------------------------------------------------- Bank

/// One counterparty of GET /manager/credits-debts (CashReconciliationService
/// ::getManagerCreditsAndDebts): a restaurant named by its owner's user id
/// (21) with its own id beside it, which the payment endpoints take (4); a
/// driver by their user id.
Map<String, dynamic> balanceEntryJson({
  String type = 'restaurant',
  int counterpartyId = 21,
  int restaurantId = 4,
  String storeType = 'restaurant',
  String name = 'Pizzeria Le Phare',
  double balance = 500,
  double? paidTowardsOrders = 0,
  double? balanceAfterSetOff,
  List<Map<String, dynamic>> details = const [],
}) => {
  'counterparty_type': type,
  'counterparty_id': counterpartyId,
  'counterparty_name': name,
  'restaurant_id': type == 'restaurant' ? restaurantId : null,
  'store_type': type == 'restaurant' ? storeType : null,
  'credits_raw': balance,
  'debts_raw': 0.0,
  'actual_outgoing': 0.0,
  'actual_incoming': 0.0,
  'last_settlement_at': '2026-09-29T11:00:00+00:00',
  'last_transaction_at': null,
  'details': details,
  'balance': balance,
  // What a payment between them asks for once each side's debt is set off
  'balance_after_set_off': balanceAfterSetOff ?? balance,
  'paid_towards_orders': paidTowardsOrders,
};

/// One line of a counterparty's details: an order's share
/// (`order_settlements`) or a payment (`cash_transactions`, with its
/// direction), dated by the server in UTC.
Map<String, dynamic> balanceDetailJson({
  String source = 'order_settlements',
  String? direction,
  int id = 1,
  double amount = 500,
  String reason = 'settlement',
  String fullDate = '2026-09-29T11:00:00+00:00',
}) => {
  'source': source,
  'direction': ?direction,
  'id': id,
  'amount': amount,
  'reason': reason,
  'order_number': source == 'order_settlements' ? orderNumberOf(id) : null,
  'date': fullDate.substring(0, 10),
  'full_date': fullDate,
};

/// GET /manager/credits-debts's data: who owes the platform (credits) and
/// whom it owes (debts), with their sums. driver_id and driver_name are the
/// manager's (the app reads the answer with the driver's model).
Map<String, dynamic> managerBalanceJson({
  List<Map<String, dynamic>> credits = const [],
  List<Map<String, dynamic>> debts = const [],
}) {
  double sum(List<Map<String, dynamic>> entries) =>
      entries.fold(0.0, (total, e) => total + (e['balance'] as num));
  return {
    'currency': 'DZD',
    'credits': credits,
    'debts': debts,
    'summary': {
      'total_credits': sum(credits),
      'total_debts': sum(debts),
      'net_balance': sum(credits) - sum(debts),
    },
    'driver_id': 1,
    'driver_name': 'Karim Haddad',
  };
}

/// A payment a driver or a restaurant sent to the platform, as GET
/// /manager/system-payments lists it (TransactionResource): the payer (a
/// restaurant's owner, Samir, or a driver, Yacine), the restaurant's own name
/// for a restaurant's, the answer and the manager who gave it.
Map<String, dynamic> systemPaymentJson({
  int id = 70,
  String type = 'restaurant_to_system_payment',
  double amount = 500,
  String status = 'pending',
  String? notes = 'Cash given at the office',
  String? responseNotes,
  String createdAt = '2026-09-30T09:15:00.000000Z',
  String? confirmedAt,
  String? confirmedBy,
  bool isSetOff = false,
  String? startDate,
  String? endDate,
  String storeType = 'restaurant',
}) {
  final restaurant = type == 'restaurant_to_system_payment';
  // What the platform paid a restaurant or a driver (decision 6)
  final fromPlatform = type.startsWith('system_to_');
  // What a driver paid a restaurant whose account is deleted: only a manager
  // can answer it (`deleted_places`, 2026-12-31)
  final toDeleted = type == 'driver_to_restaurant_payment';
  final toRestaurant = type == 'system_to_restaurant_payment' || toDeleted;
  return {
    'id': id,
    'transaction_type': type,
    'transaction_type_display': null,
    'from_user': fromPlatform
        ? {'id': 1, 'name': 'Karim Haddad', 'role': 'manager'}
        : restaurant
        ? {'id': 21, 'name': 'Samir Benali', 'role': 'restaurant'}
        : {'id': 25, 'name': 'Yacine Bouzid', 'role': 'driver'},
    'to_user': fromPlatform
        ? toRestaurant
              ? {'id': 21, 'name': 'Samir Benali', 'role': 'restaurant'}
              : {'id': 25, 'name': 'Yacine Bouzid', 'role': 'driver'}
        : toDeleted
        ? {'id': 21, 'name': 'Deleted account', 'role': 'restaurant'}
        : confirmedBy != null && restaurant
        ? {'id': 1, 'name': confirmedBy, 'role': 'manager'}
        : {'id': null, 'name': 'Unknown', 'role': null},
    'amount': amount,
    'formatted_amount': '${phpMoney(amount)} DZD',
    'currency': 'DZD',
    'status': status,
    'status_display': status[0].toUpperCase() + status.substring(1),
    'is_set_off': isSetOff,
    'notes': notes,
    'response_notes': responseNotes,
    'restaurant_name': restaurant || toRestaurant ? 'Pizzeria Le Phare' : null,
    'store_type': restaurant || toRestaurant ? storeType : null,
    if (confirmedBy != null)
      'confirmed_by': {'id': 1, 'name': confirmedBy, 'role': 'manager'},
    'confirmed_at': confirmedAt,
    'start_date': startDate,
    'end_date': endDate,
    'created_at': createdAt,
    'updated_at': confirmedAt ?? createdAt,
    'summary': null,
  };
}

/// GET /manager/system-payments: one page of payments, the newest first.
Map<String, dynamic> systemPaymentsPageJson(
  List<Map<String, dynamic>> payments, {
  int currentPage = 1,
  int lastPage = 1,
  Map<String, dynamic>? summary,
  int? total,
}) => {
  'success': true,
  'message': 'System payments retrieved successfully',
  'data': payments,
  // What the payments of these days and this kind moved, the confirmed ones
  'summary': ?summary,
  'pagination': {
    'current_page': currentPage,
    'last_page': lastPage,
    'per_page': 15,
    'total': total ?? payments.length,
    'from': payments.isEmpty ? null : 1,
    'to': payments.length,
    'has_more_pages': currentPage < lastPage,
  },
};

/// GET /manager/restaurant-payment-amount and system-payment-amount: what is
/// due for the days chosen. While a payment they sent waits for the manager,
/// has_existing_transaction (the restaurant's amount then reads 0).
Map<String, dynamic> paymentAmountJson({
  double amount = 500,
  bool waiting = false,
}) => ok({
  'amount': amount,
  'formatted_amount': '${phpMoney(amount)} DZD',
  // Cash changes hands in whole dinars: the centimes stay owed
  'payable_now': amount.truncate(),
  'carried_forward': ((amount * 100).round() % 100) / 100,
  'has_existing_transaction': waiting,
  'existing_transaction_status': waiting ? 'pending' : null,
}, message: 'Amount calculated successfully');

// --------------------------------------------------------------- Orders

/// An order as GET /manager/orders lists it (ManagerOrderResource), placed
/// at [placedAt] (UTC): 1600 of dishes and 200 of delivery, a driver and the
/// operator who let it through.
Map<String, dynamic> managerOrderJson({
  int id = 41,
  String number = 'K7R3X',
  String status = 'delivered',
  String type = 'delivery',
  String paymentStatus = 'paid',
  String placedAt = '2026-09-30T10:40:00.000000Z',
  String? scheduledFor,
  String customerName = 'Samir Haddad',
  String customerPhone = '+213555111222',
  Map<String, dynamic>? restaurant = const {
    'id': 3,
    'name': 'Chez Lyes',
    'phone': '+213555000111',
    'address': '12 rue Didouche Mourad, Alger',
  },
  String storeType = 'restaurant',
  Map<String, dynamic>? driver = const {
    'id': 12,
    'name': 'Karim',
    'phone': '+213555999888',
  },
  Map<String, dynamic>? previousDriver,
  Map<String, dynamic>? operator = const {
    'name': 'Nadia',
    'decision': 'confirmed',
  },
  List<Map<String, dynamic>> coupons = const [],
  num birthdayGift = 0,
  num rounding = 0,
  int deliveryFeeRain = 0,
  num? slotPricePerMeter,
  int deliveryFeeAdded = 0,
  String? reason,
}) => {
  'id': id,
  'order_number': number,
  'status': status,
  'delivery_method': type,
  'payment_method': 'cash',
  'payment_status': paymentStatus,
  'created_at': placedAt,
  'scheduled_for': scheduledFor,
  'customer_name': customerName,
  'customer_phone': customerPhone,
  'restaurant': restaurant == null
      ? null
      : {'store_type': storeType, ...restaurant},
  'driver': driver,
  'previous_driver': previousDriver,
  'operator': operator,
  'price_breakdown': {
    'subtotal': 1600,
    'coupons': coupons,
    'birthday_gift': birthdayGift,
    'delivery_fee': type == 'delivery' ? 200 : 0,
    // Where the fee came from: the rain's part, the hour slot's price
    'delivery_fee_rain': deliveryFeeRain,
    'delivery_slot_price_per_meter': slotPricePerMeter,
    'rounding': rounding,
    // In centimes: a coupon may take 233.75 off, the rounding add 3.75
    'total':
        ((type == 'delivery' ? 1800 : 1600) * 100 -
            coupons.fold<int>(
              0,
              (sum, coupon) =>
                  sum + ((coupon['amount'] as num) * 100).round(),
            ) -
            (birthdayGift * 100).round() +
            (rounding * 100).round()) ~/
        100,
  },
  // The part of the fee the customer added to find a driver
  'delivery_fee_added': deliveryFeeAdded,
  'rejection_reason': reason,
};

/// GET /manager/orders: a page of [orders], the newest placed first.
Map<String, dynamic> managerOrdersJson(
  List<Map<String, dynamic>> orders, {
  int currentPage = 1,
  bool hasMore = false,
}) => ok({
  'orders': orders,
  'pagination': {
    'current_page': currentPage,
    'last_page': hasMore ? currentPage + 1 : currentPage,
    'per_page': 10,
    'total': orders.length,
    'has_more_pages': hasMore,
  },
}, message: 'Orders retrieved successfully');

/// A step of an order's timeline (OrderTimeline::of), at [at] (UTC).
Map<String, dynamic> orderStepJson(
  String type,
  String at, {
  String? status,
  String? role,
  String? name,
  String? driver,
  String? reason,
  String? notes,
  int? amount,
}) => {
  'at': at,
  'type': type,
  'status': status,
  'by': role == null && name == null ? null : {'role': role, 'name': name},
  'driver': driver,
  'reason': reason,
  'notes': notes,
  // What the customer added, on that step only
  'amount': ?amount,
};

/// The timeline of an order an operator let through, delivered by Karim.
List<Map<String, dynamic>> deliveredTimelineJson() => [
  orderStepJson(
    'placed',
    '2026-09-30T10:40:00.000000Z',
    status: 'pending_verification',
    role: 'customer',
    name: 'Samir Haddad',
  ),
  orderStepJson(
    'operator_confirmed',
    '2026-09-30T10:42:00.000000Z',
    status: 'operator_confirmed',
    role: 'operator',
    name: 'Nadia',
    notes: 'Called the customer',
  ),
  orderStepJson('received_by_restaurant', '2026-09-30T10:42:00.000000Z'),
  orderStepJson(
    'restaurant_accepted',
    '2026-09-30T10:44:00.000000Z',
    status: 'restaurant_confirmed',
    role: 'restaurant',
    name: 'Chez Lyes',
  ),
  orderStepJson(
    'preparing',
    '2026-09-30T10:46:00.000000Z',
    status: 'preparing',
    role: 'restaurant',
    name: 'Chez Lyes',
  ),
  orderStepJson(
    'ready',
    '2026-09-30T11:00:00.000000Z',
    status: 'ready_for_pickup',
    role: 'restaurant',
    name: 'Chez Lyes',
  ),
  orderStepJson(
    'driver_assigned',
    '2026-09-30T11:02:00.000000Z',
    status: 'driver_assigned',
    driver: 'Karim',
  ),
  orderStepJson(
    'picked_up',
    '2026-09-30T11:10:00.000000Z',
    status: 'picked_up',
    role: 'driver',
    name: 'Karim',
  ),
  orderStepJson(
    'driver_arrived',
    '2026-09-30T11:25:00.000000Z',
    status: 'driver_arrived',
    role: 'driver',
    name: 'Karim',
  ),
  orderStepJson(
    'delivered',
    '2026-09-30T11:28:00.000000Z',
    status: 'delivered',
    role: 'driver',
    name: 'Karim',
  ),
];

/// GET /manager/orders/{id}: [order] whole, its customer, two dishes, the
/// platform's shares (10 % and 20 %) and its [timeline].
Map<String, dynamic> orderDetailsJson({
  Map<String, dynamic>? order,
  List<Map<String, dynamic>>? timeline,
  Map<String, dynamic>? money,
  Map<String, dynamic> commission = const {
    'order_percentage': '10.00',
    'order_amount': '160.00',
    'delivery_percentage': '20.00',
    'delivery_amount': '40.00',
  },
  List<Map<String, dynamic>> missingItems = const [],
  int? originalTotalAmount,
  String? ifItemMissing,
}) => ok({
  ...(order ?? managerOrderJson()),
  'customer': {
    'name': 'Samir Haddad',
    'phone': '+213555111222',
    'email': 'samir@example.com',
    'address': '5 rue Larbi Ben M\'hidi, Alger',
    'instructions': 'Second floor',
  },
  'items': [
    {
      'id': 1,
      'name': 'Pizza Margherita',
      'quantity': 2,
      'unit_price': '600.00',
      'total_price': '1200.00',
      'selected_options': [
        {'name': 'Olives', 'state': 'no', 'default_state': 'normal'},
        {'name': 'Cheese', 'state': 'extra', 'default_state': 'normal'},
        {'name': 'Onions', 'state': 'no', 'default_state': 'no'},
      ],
      'special_instructions': 'Well done',
    },
    {
      'id': 2,
      'name': 'Lemonade',
      'quantity': 1,
      'unit_price': '400.00',
      'total_price': '400.00',
      'selected_options': [],
      'special_instructions': null,
    },
  ],
  // What a shop's customer chose (null: a restaurant's order)
  'if_item_missing': ifItemMissing,
  // What a shop did not have, and the total before (null: nothing removed)
  'missing_items': missingItems,
  'original_total_amount': originalTotalAmount,
  'commission': commission,
  'money': money,
  'timeline': timeline ?? deliveredTimelineJson(),
  'delivery_tracking': {'step_positions': {}},
}, message: 'Order details retrieved successfully');

/// An order's `money` (Order::moneyStatement), the spec's example 9.1 (the
/// owner's, 2026-12-16): 350 of dishes and 70 of delivery at 8 % and 20 %, a
/// platform coupon of 60 %; the customer pays 168 rounded up to 170, and the
/// 2 of rounding come off the 210 the platform owed the restaurant. Settled
/// at delivery; [overrides] changes figures.
Map<String, dynamic> orderMoneyJson({
  Map<String, dynamic> overrides = const {},
}) => {
  'collector': 'driver',
  'food_subtotal': 350,
  'delivery_fee': 70,
  'order_total': 420,
  'system_funded_discount': 252,
  'restaurant_funded_discount': 0,
  'driver_funded_discount': 0,
  'coupon_discount': 252,
  'amount_before_rounding': 168,
  'customer_payment': 170,
  'customer_rounding': 2,
  'restaurant_rate': 8,
  'restaurant_commission_base': 350,
  'restaurant_commission': 28,
  'restaurant_net': 322,
  'driver_rate': 20,
  'driver_commission_base': 70,
  'driver_commission': 14,
  'driver_net': 56,
  'driver_bonus': 0,
  'restaurant_added': 0,
  'system_commission': 42,
  'restaurant_target': 322,
  'restaurant_funding_debt': 0,
  'driver_target': 56,
  'driver_funding_debt': 0,
  'driver_allocation': 56,
  'restaurant_allocation': 112,
  'commission_collected': 0,
  'rounding_to_driver': 0,
  'rounding_to_restaurant': 2,
  'rounding_held': 0,
  'driver_keeps': 56,
  'driver_to_restaurant': 114,
  'centimes_moved': 0,
  'driver_holds_for_system': 0,
  'restaurant_keeps': 0,
  'restaurant_holds_for_system': 0,
  'driver_owes_system': 0,
  'restaurant_owes_system': 0,
  'system_owes_driver': 0,
  'system_owes_restaurant': 208,
  'system_result': -208,
  'settled_at': '2026-12-16T11:28:00+00:00',
  'reversed_at': null,
  ...overrides,
};

/// What a driver's share leaves unknown until one takes the order.
const driverFiguresOfMoney = [
  'driver_rate', 'driver_commission_base', 'driver_commission', 'driver_net',
  'system_commission', 'restaurant_target', 'restaurant_funding_debt',
  'driver_target', 'driver_funding_debt', 'driver_allocation',
  'restaurant_allocation', 'commission_collected', 'rounding_to_driver',
  'rounding_to_restaurant', 'rounding_held', 'driver_keeps',
  'driver_to_restaurant', 'centimes_moved', 'driver_holds_for_system',
  'restaurant_keeps', 'restaurant_holds_for_system', 'driver_owes_system',
  'restaurant_owes_system', 'system_owes_driver', 'system_owes_restaurant',
  'system_result',
];

/// GET /manager/finance/report: the orders settled on the days asked.
Map<String, dynamic> financeReportJson({
  int orders = 3,
  num rounding = 7.5,
  num driverBonuses = 0,
}) => ok({
  'orders': orders,
  'rounding': {
    'total': rounding,
    'to_drivers': 1.25,
    'to_restaurants': 4,
    'held_for_platform': 2.25,
  },
  'commission': {
    'accrued': 126,
    'from_restaurants': 84,
    'from_drivers': 42,
    'collected': 84,
    'not_collected': 42,
  },
  'discounts': {'platform': 252, 'restaurants': 70, 'drivers': 0},
  'driver_bonuses': driverBonuses,
  'platform_result': -118.5,
}, message: 'Finance report retrieved successfully');

// ----------------------------------------------------------- Statistics

/// GET /manager/analytics/revenue (ManagerController::getRevenueSummary): the
/// money of the orders delivered in the days asked, written as PHP's
/// number_format writes it. Six orders of 2,000: the platform takes 10 % of
/// the food (1,050) and 20 % of the delivery fees (300).
Map<String, dynamic> revenueSummaryJson({
  num totalRevenue = 12000,
  num subtotalRevenue = 10500,
  num deliveryFees = 1500,
  num platformRevenue = 1350,
  num driverEarnings = 1200,
  num restaurantEarnings = 9450,
  int totalOrders = 6,
  num averageOrderValue = 2000,
}) => {
  'success': true,
  'message': 'Revenue summary retrieved successfully',
  'data': {
    'summary': {
      'total_revenue': phpMoney(totalRevenue),
      'subtotal_revenue': phpMoney(subtotalRevenue),
      'delivery_fees': phpMoney(deliveryFees),
      'platform_revenue': phpMoney(platformRevenue),
      'driver_earnings': phpMoney(driverEarnings),
      'restaurant_earnings': phpMoney(restaurantEarnings),
      'net_profit': phpMoney(platformRevenue),
      'total_orders': totalOrders,
      'average_order_value': phpMoney(averageOrderValue),
      'date_range': {
        'type': 'custom_range',
        'start_date': '2026-09-27',
        'end_date': '2026-09-30',
        'description': 'Revenue from 2026-09-27 to 2026-09-30',
      },
    },
    'breakdowns': {
      'payment_methods': <String, dynamic>{},
      'restaurants': <Object>[],
      'drivers': <Object>[],
      'time_periods': <Object>[],
    },
    'top_performers': {'restaurant': null, 'driver': null, 'best_day': null},
    'growth_metrics': <String, dynamic>{},
  },
};

/// One driver of GET /manager/drivers (ManagerController::getAllDrivers): a
/// user (its id is the user's), with the figures the lists show.
Map<String, dynamic> managerDriverJson({
  int id = 25,
  String name = 'Yacine Bouzid',
  int totalDeliveries = 40,
  double completionRate = 95.0,
  double averageRating = 4.6,
  double averageDriverRating = 4.7,
  int totalDriverRatings = 18,
}) => {
  'id': id,
  'name': name,
  'email': 'driver$id@example.dz',
  'created_at': '2026-08-01 09:00:00',
  'updated_at': '2026-09-29 09:00:00',
  'status': 'active',
  'is_online': true,
  'current_assignments': 0,
  'performance_metrics': {
    'total_deliveries': totalDeliveries,
    'completed_deliveries': (totalDeliveries * completionRate / 100).round(),
    'cancelled_deliveries': 2,
    'total_earnings': phpMoney(totalDeliveries * 150),
    'average_delivery_time_minutes': 24.5,
    'average_distance_km': 3.2,
    'average_rating': averageRating,
    'total_ratings': totalDriverRatings,
    'rating_info': {
      'average_driver_rating': averageDriverRating,
      'total_driver_ratings': totalDriverRatings,
      'rating_distribution': {'1': 0, '2': 0, '3': 1, '4': 4, '5': 13},
      'has_ratings': totalDriverRatings > 0,
    },
    'completion_rate': completionRate,
    'cancellation_rate': 5.0,
    'recent_deliveries_30_days': 12,
  },
  'earnings_info': <Object>[],
};

/// GET /manager/drivers: a page of drivers, its pages beside the list
/// (`pagination`).
Map<String, dynamic> managerDriversJson(
  List<Map<String, dynamic>> drivers, {
  int currentPage = 1,
  int lastPage = 1,
}) => {
  'success': true,
  'message': 'Drivers retrieved successfully',
  'data': drivers,
  'pagination': {
    'current_page': currentPage,
    'last_page': lastPage,
    'per_page': 10,
    'total': drivers.length,
    'from': drivers.isEmpty ? null : 1,
    'to': drivers.length,
  },
  'summary': {
    'total_drivers': drivers.length,
    'active_drivers': drivers.length,
    'inactive_drivers': 0,
    'total_deliveries_all_drivers': 40,
  },
};

/// GET /manager/statistics/orders: the orders placed in the days asked, by
/// where each is now (12 in all).
Map<String, dynamic> orderStatisticsJson({
  int placed = 12,
  int pendingVerification = 1,
  int acceptedByOperator = 1,
  int acceptedByRestaurant = 2,
  int rejectedByOperator = 1,
  int rejectedByRestaurant = 1,
  int acceptedByDriver = 2,
  int cancelled = 1,
  int delivered = 3,
}) => ok({
  'placed': placed,
  'pending_verification': pendingVerification,
  'accepted_by_operator': acceptedByOperator,
  'accepted_by_restaurant': acceptedByRestaurant,
  'rejected_by_operator': rejectedByOperator,
  'rejected_by_restaurant': rejectedByRestaurant,
  'accepted_by_driver': acceptedByDriver,
  'cancelled': cancelled,
  'delivered': delivered,
  'period': {'from': '2026-09-27', 'to': '2026-09-30'},
}, message: 'Order statistics retrieved successfully');

/// GET /manager/deliveries/analytics: the deliveries of the days asked, every
/// driver's or one's (driver_id).
Map<String, dynamic> deliveryAnalyticsJson({
  int totalDeliveries = 20,
  int completedDeliveries = 18,
  int cancelledDeliveries = 2,
  double completionRate = 90.0,
  double averageDeliveryTime = 27.5,
  double onTimeDeliveryRate = 85.0,
  double fastestDelivery = 12.0,
  double slowestDelivery = 48.0,
  double responseSpeed = 2.5,
  double pickupSpeed = 6.0,
  double cancellationRate = 10.0,
}) => {
  'success': true,
  'message': 'Delivery analytics retrieved successfully',
  'data': {
    'period': {
      'type': 'custom',
      'start_date': '2026-09-27',
      'end_date': '2026-09-30',
    },
    'overview': {
      'total_deliveries': totalDeliveries,
      'completed_deliveries': completedDeliveries,
      'cancelled_deliveries': cancelledDeliveries,
      'completion_rate': completionRate,
      'average_delivery_time_minutes': averageDeliveryTime,
      'total_distance_km': 64.0,
    },
    'performance_metrics': {
      'fastest_delivery_minutes': fastestDelivery,
      'slowest_delivery_minutes': slowestDelivery,
      'average_distance_per_delivery': 3.2,
      'on_time_delivery_rate': onTimeDeliveryRate,
      'response_speed_minutes': responseSpeed,
      'pickup_speed_minutes': pickupSpeed,
      'cancellation_rate': cancellationRate,
    },
    'driver_performance': <Object>[],
    'daily_trends': <Object>[],
    'insights': <Object>[],
  },
};

/// GET /manager/restaurants/statistics/overview and
/// /manager/restaurants/{id}/statistics: the orders of the days asked by the
/// restaurants' decision, and how fast and how well they decide (a speed is
/// null while no order has one).
Map<String, dynamic> restaurantStatisticsJson({
  int pending = 2,
  int accepted = 9,
  int rejected = 1,
  int delivered = 7,
  double? responseSpeed = 1.5,
  double? preparationSpeed = 14.2,
  double decisionQuality = 87.5,
  double poorDecisions = 12.5,
}) => ok({
  'order_counts': {
    'pending': pending,
    'accepted': accepted,
    'rejected': rejected,
    'delivered': delivered,
  },
  'performance': {
    'response_speed': responseSpeed,
    'preparation_speed': preparationSpeed,
    'decision_quality': decisionQuality,
    'poor_decisions': poorDecisions,
  },
  'period': {
    'type': 'custom',
    'start_date': '2026-09-27',
    'end_date': '2026-09-30',
  },
}, message: 'Global restaurant statistics retrieved successfully');

/// GET /manager/ratings/statistics: the ratings given in the days asked.
Map<String, dynamic> ratingStatisticsJson({
  int totalRatings = 20,
  double averageRating = 4.35,
  double foodQuality = 4.5,
  double restaurantService = 4.2,
  double driverRating = 4.6,
  double deliverySpeed = 4.4,
  double reorderRate = 85.0,
  double recommendationRate = 90.0,
}) => ok({
  'period': {'start_date': '2026-09-27', 'end_date': '2026-09-30'},
  'overall': {
    'total_ratings': totalRatings,
    'average_rating': averageRating,
    'rating_distribution': {'1': 1, '2': 0, '3': 2, '4': 6, '5': 11},
  },
  'restaurant_performance': {
    'total_restaurant_ratings': totalRatings,
    'average_restaurant_rating': averageRating,
    'average_food_quality_rating': foodQuality,
    'average_restaurant_service_rating': restaurantService,
  },
  'driver_performance': {
    'total_driver_ratings': 18,
    'average_driver_rating': driverRating,
    'average_delivery_speed_rating': deliverySpeed,
  },
  'customer_satisfaction': {
    'reorder_rate': reorderRate,
    'recommendation_rate': recommendationRate,
  },
  'top_performers': {'restaurants': <Object>[], 'drivers': <Object>[]},
}, message: 'Rating statistics retrieved successfully');

/// One review of GET /manager/drivers/{id}/ratings or /restaurants/{id}/ratings
/// (an OrderRating with its customer, restaurant and order), rated at 00:30 on
/// Wednesday in Algiers: 23:30 on Tuesday on the server's clock.
Map<String, dynamic> reviewJson({
  int id = 90,
  int overall = 5,
  int? driverRating = 5,
  String? comment = 'Rapide et chaud',
  String? driverComment = 'Très poli',
  String ratedAt = '2026-09-29T23:30:00.000000Z',
  String storeType = 'restaurant',
}) => {
  'id': id,
  'order_id': 31,
  'customer_id': 12,
  'restaurant_id': 4,
  'driver_id': 25,
  'overall_rating': overall,
  'food_quality_rating': 5,
  'delivery_speed_rating': 4,
  'driver_rating': driverRating,
  'restaurant_service_rating': 4,
  'comment': comment,
  'food_comment': null,
  'delivery_comment': null,
  'driver_comment': driverComment,
  'restaurant_comment': null,
  'would_reorder': true,
  'would_recommend': true,
  'rated_at': ratedAt,
  'customer': {'id': 12, 'name': 'Amina Kaci'},
  'restaurant': {
    'id': 4,
    'name': 'Pizzeria Le Phare',
    'store_type': storeType,
  },
  'order': {'id': 31, 'order_number': orderNumberOf(31)},
};

/// One driver's or restaurant's reviews (ApiResponse, with `meta`: the page
/// and the averages; a driver's are named "driver_").
Map<String, dynamic> reviewsPageJson(
  List<Map<String, dynamic>> reviews, {
  bool ofDriver = true,
  int currentPage = 1,
  int lastPage = 1,
}) => {
  'success': true,
  'message': ofDriver
      ? 'Driver ratings retrieved successfully'
      : 'Restaurant ratings retrieved successfully',
  'data': reviews,
  'meta': {
    'pagination': {
      'current_page': currentPage,
      'per_page': 20,
      'total': reviews.length,
      'last_page': lastPage,
      'from': reviews.isEmpty ? null : 1,
      'to': reviews.length,
      'has_more_pages': currentPage < lastPage,
    },
    'statistics': ofDriver
        ? {
            'average_driver_rating': 4.7,
            'total_driver_ratings': reviews.length,
            'rating_distribution': {'1': 0, '2': 0, '3': 0, '4': 1, '5': 3},
          }
        : {
            'average_rating': 4.5,
            'total_ratings': reviews.length,
            'rating_distribution': {'1': 0, '2': 0, '3': 1, '4': 1, '5': 2},
          },
  },
};
