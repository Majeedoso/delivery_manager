/// Route names constants for the application
///
/// This file contains all route names used throughout the app
/// to ensure consistency and prevent typos.
class AppRoutes {
  // Prevent instantiation
  AppRoutes._();

  // Auth routes
  static const String firstRunLanguage = '/first-run-language';
  static const String splash = '/splash';
  static const String login = '/login';
  static const String loginEmail = '/login/email';
  static const String forgotPassword = '/forgot-password';
  static const String resetPasswordUnauthenticated =
      '/reset-password-unauthenticated';
  static const String accountStatus = '/account-status';
  static const String verifyEmailOtp = '/verify-email-otp';

  // Home routes
  static const String main = '/main';

  // Profile routes
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String changePassword = '/change-password';
  static const String changeEmail = '/change-email';
  static const String verifyEmailChangeOtp = '/verify-email-change-otp';
  static const String resetPasswordAuthenticated =
      '/reset-password-authenticated';
  static const String verifyDeleteAccountOtp = '/verify-delete-account-otp';

  // Settings routes
  static const String settings = '/settings';
  static const String about = '/about';
  static const String updateRequired = '/update-required';

  // Bank routes
  static const String bank = '/bank';
  static const String bankReceivables = '/bank-receivables';
  static const String bankNewTransaction = '/bank-new-transaction';
  static const String bankArchive = '/bank-archive';
  static const String driverDebtDetails = '/driver-debt-details';

  // Statistics routes
  static const String statistics = '/statistics';
  static const String statisticsMoney = '/statistics/money';
  static const String statisticsMoneyOverview = '/statistics/money/overview';
  static const String statisticsMoneyRestaurants = '/statistics/money/restaurants';
  static const String statisticsMoneyRestaurantDetail = '/statistics/money/restaurant-detail';
  static const String statisticsMoneyDrivers = '/statistics/money/drivers';
  static const String statisticsMoneyDriverDetail = '/statistics/money/driver-detail';
  static const String statisticsOrders = '/statistics/orders';
  static const String statisticsOrdersOverview = '/statistics/orders/overview';
  static const String statisticsOrdersRestaurants = '/statistics/orders/restaurants';
  static const String statisticsOrdersDrivers = '/statistics/orders/drivers';
  static const String statisticsRatings = '/statistics/ratings';
  static const String statisticsRatingsOverview = '/statistics/ratings/overview';
  static const String statisticsRatingsRestaurants =
      '/statistics/ratings/restaurants';
  static const String statisticsRatingsDrivers = '/statistics/ratings/drivers';
  static const String statisticsPerformance = '/statistics/performance';
  static const String statisticsPerformanceOverview = '/statistics/performance/overview';
  static const String statisticsPerformanceRestaurants = '/statistics/performance/restaurants';
  static const String statisticsPerformanceRestaurantDetail = '/statistics/performance/restaurant-detail';
  static const String statisticsPerformanceDrivers = '/statistics/performance/drivers';
  static const String statisticsPerformanceDriverDetail = '/statistics/performance/driver-detail';

  // Coupons routes
  static const String coupons = '/coupons';
  static const String restaurantCoupons = '/coupons/restaurant';
  static const String deliveryCoupons = '/coupons/delivery';
  static const String globalCoupons = '/coupons/global';
  static const String deliveryZones = '/delivery-zones';
  // The one customer a coupon is for: pops a PickedCustomer
  static const String customerPicker = '/customer-picker';

  // Where customers can order (the delivery zones; deliveryZones above are
  // the coupons')
  static const String deliveryAreas = '/delivery-areas';

  // The price per metre by hour (Platform settings → Delivery fee)
  static const String deliveryFeeSessions = '/delivery-fee-sessions';

  // The extra of each amount of rain (Platform settings → Delivery fee)
  static const String rainFee = '/rain-fee';

  // Each other app Online, Offline or Preview (home)
  static const String appsStatus = '/apps-status';

  // Each restaurant's and each driver's own commission (Platform settings → Commissions)
  static const String restaurantCommissions = '/restaurant-commissions';
  static const String driverCommissions = '/driver-commissions';
  // The most each driver carries in one order (Platform settings → Drivers)
  static const String driverWeightLimits = '/driver-weight-limits';

  // Every order, and one whole with its timeline (arguments {'id': int});
  // the orders of a code or a campaign: {'couponId' or 'campaignId': int,
  // 'label': String}
  static const String orders = '/orders';
  static const String orderDetails = '/order-details';

  // The advertising campaigns; one ({'id': int}); what one code brought
  // ({'id': int}, the coupon's)
  static const String campaigns = '/campaigns';
  // The campaign a code joins: pops a PickedCampaign
  static const String campaignPicker = '/campaign-picker';
  static const String campaign = '/campaign';
  static const String couponResults = '/coupon-results';

  // The catalog the shops choose their products from (arguments: the
  // CatalogQuery it opens on, none for the verified ones); a product's form
  // (arguments: ({CatalogProduct? product, List<StoreCategory> categories}),
  // no product for a new one), which pops the product saved
  static const String catalog = '/catalog';
  static const String catalogProduct = '/catalog-product';

  // Those products checked in the shops, with or without internet
  static const String scan = '/scan';

  // What was said there: the checks (arguments: ({ChecksQuery query, String?
  // of}): those that wait for a manager, a product's history...), one of them
  // (({CatalogCheck check, List<StoreCategory> categories})), which pops true
  // once decided, the visits, how far the work is
  static const String catalogChecks = '/catalog-checks';
  static const String catalogCheck = '/catalog-check';
  static const String catalogVisits = '/catalog-visits';
  static const String catalogProgress = '/catalog-progress';

  // The categories of the shops' products; a category's form (arguments:
  // ({StoreCategory? category, List<Kind> kinds}), no category for a new
  // one), which pops true once the list has changed
  static const String storeCategories = '/store-categories';
  static const String storeCategory = '/store-category';

  // The kinds of places on the customer's home; a kind's form (arguments:
  // the Kind to edit, none for a new one), which pops the kinds saved
  static const String kinds = '/kinds';
  static const String kind = '/kind';

  // The messages to the people of the other apps, and their answers; a new
  // one; one person's conversation (argument: the Person); the search of
  // whom to write to, which pops a Person
  static const String messages = '/messages';
  static const String newMessage = '/messages/new';
  static const String conversation = '/messages/conversation';
  static const String personPicker = '/messages/person';

  // The restaurants and stores hidden from customers or shown again
  static const String places = '/places';

  // A restaurant's menu, on its categories (argument: the Place), and its
  // options and its ingredients (argument: the restaurant's id). A category's
  // dishes (arguments: ({int restaurantId, MenuCategory category})) and its
  // form (arguments: ({int restaurantId, MenuCategory? category}), no category
  // for a new one), which pops ({MenuCategory? category}): the one saved, none
  // once deleted.
  // A dish's form (arguments: ({int restaurantId, MenuCategory category,
  // MenuItem? dish}), no dish for a new one)
  static const String placeMenu = '/place-menu';
  static const String menuOptions = '/menu-options';
  static const String menuIngredients = '/menu-ingredients';
  static const String categoryDishes = '/category-dishes';
  static const String menuCategory = '/menu-category';
  static const String dish = '/dish';

  // A store's products (argument: the Place), and the form of one (arguments:
  // ({Place place, MenuItem? product}), no product for a new one), which pops
  // ({MenuItem? product}): the one saved, none once deleted
  static const String placeProducts = '/place-products';
  static const String placeProduct = '/place-product';

  // User management routes
  static const String users = '/users';

  // Dashboard (settings editor) routes
  static const String dashboard = '/dashboard';
  static const String dashboardCategory = '/dashboard-category';
}
