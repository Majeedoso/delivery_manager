import 'package:delivery_manager/core/config/app_config.dart';

class ApiConstance {
  static String get baseUrl => AppConfig.baseUrl;

  // Auth endpoints (relative paths - Dio has baseUrl configured)
  static const String loginPath = "/auth/login";
  static const String logoutPath = "/auth/logout";
  static const String userPath = "/auth/user";
  static const String googleSignInPath = "/auth/google/login";
  static const String changePasswordPath = "/auth/change-password";
  static const String changeEmailPath = "/auth/change-email";
  static const String updateFcmTokenEndpoint = "/auth/update-fcm-token";
  static const String resendVerificationEmailPath = "/auth/email/resend";
  static const String verifyEmailOtpPath = "/auth/email/verify-email-otp";
  // Password reset endpoints (unauthenticated - from login page)
  static const String sendPasswordResetOtpUnauthenticatedPath =
      "/auth/password/forgot-password";
  static const String verifyPasswordResetOtpUnauthenticatedPath =
      "/auth/password/verify-otp-unauthenticated";
  static const String resetPasswordUnauthenticatedPath =
      "/auth/password/reset-password-unauthenticated";

  // Password reset endpoints (authenticated - from profile page)
  static const String sendPasswordResetOtpAuthenticatedPath =
      "/auth/password/resend-reset-otp-authenticated";
  static const String verifyPasswordResetOtpAuthenticatedPath =
      "/auth/password/verify-otp-authenticated";
  static const String resetPasswordAuthenticatedPath =
      "/auth/password/reset-password-authenticated";

  // Legacy names for backward compatibility (deprecated - use specific paths above)
  static const String verifyOtpPath = verifyPasswordResetOtpUnauthenticatedPath;
  static const String resetPasswordPath = resetPasswordUnauthenticatedPath;
  static const String forgotPasswordPath =
      sendPasswordResetOtpUnauthenticatedPath;
  static const String sendPasswordResetOtpPath =
      sendPasswordResetOtpAuthenticatedPath;
  static const String verifyPasswordResetOtpOnlyPath =
      verifyPasswordResetOtpAuthenticatedPath;
  static const String verifyPasswordResetOtpPath =
      resetPasswordAuthenticatedPath;

  static const String confirmEmailChangePath = "/auth/email/confirm-change";
  static const String sendDeleteAccountOtpPath =
      "/auth/account/delete/send-otp";
  static const String verifyDeleteAccountOtpPath =
      "/auth/account/delete/verify-otp";

  // App version endpoint
  static const String appVersionPath = "/app/version";

  // App config endpoints
  static const String legalUrlsPath = "/app/legal-urls";
  static const String contactInfoPath = "/app/contact-info";

  // Profile endpoints (User profile - for editing name, phone)
  static const String getProfilePath = "/auth/user";
  // The manager's own route: /auth/user can only be read
  static const String updateProfilePath = "/manager/profile";

  // Manager bank endpoints
  static const String managerCreditsDebtsPath = "/manager/credits-debts";
  static const String managerRestaurantPaymentAmountPath =
      "/manager/restaurant-payment-amount";
  static const String managerSystemPaymentAmountPath =
      "/manager/system-payment-amount";
  static const String managerRestaurantPaymentsPath = "/manager/restaurant-payments";
  static const String managerSystemPaymentsPath = "/manager/system-payments";
  // What the platform pays a restaurant or a driver
  static const String managerPlatformPaymentsPath =
      "/manager/platform-payments";
  static String managerAnswerPaymentPath(int id) =>
      "/manager/system-payments/$id/confirm";
  static const String managerOrderStatisticsPath =
      "/manager/statistics/orders";

  // Manager coupons endpoints
  // The delivery zones: where customers can order
  static const String managerDeliveryZonesPath = "/manager/delivery-zones";
  static String managerDeliveryZonePath(int id) =>
      "/manager/delivery-zones/$id";
  static String managerDeliveryZoneSwitchPath(int id) =>
      "/manager/delivery-zones/$id/toggle-active";
  // The delivery fee by hour: the week of slots, read and saved whole
  static const String managerDeliveryFeeSessionsPath =
      "/manager/delivery-fee-sessions";
  // The delivery fee in the rain: the page, its levels saved whole, the
  // override of the forecast (POST to force, DELETE to stop)
  static const String managerRainFeePath = "/manager/rain-fee";
  static const String managerRainFeeLevelsPath = "/manager/rain-fee-levels";
  static const String managerRainOverridePath = "/manager/rain-override";
  // The apps' status: each app Online, Offline or Preview, and the Offline
  // screen's note (GET, and PUT the five whole)
  static const String managerAppStatusPath = "/manager/app-status";
  static const String managerCouponsPath = "/manager/coupons";
  static String managerCouponByIdPath(int id) => "/manager/coupons/$id";
  // The catalog the shops choose their products from: names, photos, units
  // and barcodes, never a price
  static const String managerCatalogPath = "/manager/catalog-products";
  static String managerCatalogProductPath(int id) =>
      "/manager/catalog-products/$id";
  // The same catalog checked in the shops with a scanner: the copy a phone
  // keeps, its checks (the history too), its visits, how far the work is
  static const String catalogSyncPath = "/catalog/sync";
  static const String catalogChecksPath = "/catalog/checks";
  static String catalogCheckDecisionPath(int id) =>
      "/catalog/checks/$id/decision";
  static const String catalogVisitsPath = "/catalog/visits";
  static String catalogVisitPath(String uuid) => "/catalog/visits/$uuid";
  static const String catalogProgressPath = "/catalog/progress";
  // The categories of the shops' products
  static const String managerStoreCategoriesPath = "/manager/store-categories";
  static const String managerStoreCategoriesOrderPath =
      "/manager/store-categories/order";
  static String managerStoreCategoryPath(int id) =>
      "/manager/store-categories/$id";
  // The kinds of places on the customer's home, and the kind of one place
  static const String managerKindsPath = "/manager/kinds";
  static const String managerKindsOrderPath = "/manager/kinds/order";
  static String managerKindPath(int id) => "/manager/kinds/$id";
  // The restaurants and stores hidden from customers or shown again
  static const String managerPlacesPath = "/manager/places";
  static String managerPlaceVisibilityPath(int id) =>
      "/manager/places/$id/visibility";
  static String managerPlaceTellOwnerPath(int id) =>
      "/manager/places/$id/tell-owner";
  // The messages to the people of the other apps, and their answers
  static const String managerMessagesPath = "/manager/messages";
  static String managerConversationPath(int userId) =>
      "/manager/messages/$userId";
  static String managerRestaurantKindPath(int restaurantId) =>
      "/manager/restaurants/$restaurantId/kind";
  // The menu of a restaurant, or the products of a store: under each list, a
  // row's id, and /order for them all
  static String managerMenuCategoriesPath(int restaurantId) =>
      "/manager/restaurants/$restaurantId/categories";
  static String managerMenuItemsPath(int restaurantId) =>
      "/manager/restaurants/$restaurantId/menu-items";
  // Its options and its ingredients, two lists alike ([word]: "option" or
  // "ingredient")
  static String managerMenuOptionsPath(int restaurantId, String word) =>
      "/manager/restaurants/$restaurantId/${word}s";
  static const String managerCampaignsPath = "/manager/campaigns";
  static String managerCampaignPath(int id) => "/manager/campaigns/$id";

  // Manager coupon zones endpoints
  static const String managerCouponZonesPath = "/manager/coupon-zones";
  static String managerCouponZoneByIdPath(int id) =>
      "/manager/coupon-zones/$id";

  // Manager user management endpoints
  static const String managerUsersPath = "/manager/users";
  static String managerApproveUserPath(int id) => "/manager/users/$id/approve";
  static String managerRejectUserPath(int id) => "/manager/users/$id/reject";
  static String managerSuspendUserPath(int id) => "/manager/users/$id/suspend";
  static String managerActivateUserPath(int id) => "/manager/users/$id/activate";

  // Manager analytics endpoints
  static const String managerAnalyticsRevenuePath = "/manager/analytics/revenue";
  static const String managerFinanceReportPath = "/manager/finance/report";
  static const String managerDeliveryAnalyticsPath =
      "/manager/deliveries/analytics";
  static const String managerRatingStatisticsPath =
      "/manager/ratings/statistics";
  static const String managerRestaurantsPath = "/manager/restaurants";
  static String managerRestaurantRatingsPath(int id) =>
      "/manager/restaurants/$id/ratings";
  static String managerRestaurantStatisticsPath(int id) =>
      "/manager/restaurants/$id/statistics";
  static const String managerRestaurantStatisticsOverviewPath =
      "/manager/restaurants/statistics/overview";
  // Each restaurant's own commission on its dishes and each driver's on the
  // delivery fee (null: the global rate); a driver is named by their user id
  static const String managerRestaurantCommissionsPath =
      "/manager/restaurant-commissions";
  static String managerRestaurantCommissionPath(int id) =>
      "/manager/restaurants/$id/commission";
  static const String managerDriverCommissionsPath =
      "/manager/driver-commissions";
  static String managerDriverCommissionPath(int id) =>
      "/manager/drivers/$id/commission";
  // The most each driver carries in one order (null: the general limit)
  static const String managerDriverWeightLimitsPath =
      "/manager/driver-weight-limits";
  static String managerDriverWeightLimitPath(int id) =>
      "/manager/drivers/$id/weight-limit";
  // Every order, of a group and some days; one whole, with its timeline
  static const String managerOrdersPath = "/manager/orders";
  static String managerOrderPath(int id) => "/manager/orders/$id";
  static const String managerDriversPath = "/manager/drivers";
  static String managerDriverRatingsPath(int id) =>
      "/manager/drivers/$id/ratings";

  // Manager settings (dashboard) endpoints
  static const String managerSettingsPath = "/manager/settings";
  static String managerSettingByIdPath(int id) => "/manager/settings/$id";
}
