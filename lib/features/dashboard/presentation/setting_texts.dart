import 'package:delivery_manager/core/utils/amounts.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';

/// A platform setting as the manager reads it, in the app's language: its
/// name, what it is for in a line, and how it works. They were written in
/// English in the page, for every language.
class SettingTexts {
  const SettingTexts({
    required this.name,
    required this.role,
    required this.help,
  });

  final String name;
  final String role;
  final String help;
}

/// The texts of the setting [key], or null for one the app has none for (a
/// setting added on the server since).
SettingTexts? settingTexts(AppLocalizations l10n, String key) => switch (key) {
  'system_manager_order_percentage' => SettingTexts(
    name: l10n.settingSystemManagerOrderPercentageName,
    role: l10n.settingSystemManagerOrderPercentageRole,
    help: l10n.settingSystemManagerOrderPercentageHelp,
  ),
  'system_manager_delivery_fee_percentage' => SettingTexts(
    name: l10n.settingSystemManagerDeliveryFeePercentageName,
    role: l10n.settingSystemManagerDeliveryFeePercentageRole,
    help: l10n.settingSystemManagerDeliveryFeePercentageHelp,
  ),
  'contact_email' => SettingTexts(
    name: l10n.settingContactEmailName,
    role: l10n.settingContactEmailRole,
    help: l10n.settingContactEmailHelp,
  ),
  'contact_phone' => SettingTexts(
    name: l10n.settingContactPhoneName,
    role: l10n.settingContactPhoneRole,
    help: l10n.settingContactPhoneHelp,
  ),
  'contact_website' => SettingTexts(
    name: l10n.settingContactWebsiteName,
    role: l10n.settingContactWebsiteRole,
    help: l10n.settingContactWebsiteHelp,
  ),
  'contact_address' => SettingTexts(
    name: l10n.settingContactAddressName,
    role: l10n.settingContactAddressRole,
    help: l10n.settingContactAddressHelp,
  ),
  'minimum_delivery_fee' => SettingTexts(
    name: l10n.settingMinimumDeliveryFeeName,
    role: l10n.settingMinimumDeliveryFeeRole,
    help: l10n.settingMinimumDeliveryFeeHelp,
  ),
  'maximum_delivery_fee' => SettingTexts(
    name: l10n.settingMaximumDeliveryFeeName,
    role: l10n.settingMaximumDeliveryFeeRole,
    help: l10n.settingMaximumDeliveryFeeHelp,
  ),
  'max_driver_concurrent_orders' => SettingTexts(
    name: l10n.settingMaxDriverConcurrentOrdersName,
    role: l10n.settingMaxDriverConcurrentOrdersRole,
    help: l10n.settingMaxDriverConcurrentOrdersHelp,
  ),
  'weight_limit_enabled' => SettingTexts(
    name: l10n.settingWeightLimitEnabledName,
    role: l10n.settingWeightLimitEnabledRole,
    help: l10n.settingWeightLimitEnabledHelp,
  ),
  'default_driver_max_weight_kg' => SettingTexts(
    name: l10n.settingDefaultDriverMaxWeightKgName,
    role: l10n.settingDefaultDriverMaxWeightKgRole,
    help: l10n.settingDefaultDriverMaxWeightKgHelp,
  ),
  'default_item_weight_grams' => SettingTexts(
    name: l10n.settingDefaultItemWeightGramsName,
    role: l10n.settingDefaultItemWeightGramsRole,
    help: l10n.settingDefaultItemWeightGramsHelp,
  ),
  'fixed_delivery_fee' => SettingTexts(
    name: l10n.settingFixedDeliveryFeeName,
    role: l10n.settingFixedDeliveryFeeRole,
    help: l10n.settingFixedDeliveryFeeHelp,
  ),
  'price_per_meter' => SettingTexts(
    name: l10n.settingPricePerMeterName,
    role: l10n.settingPricePerMeterRole,
    help: l10n.settingPricePerMeterHelp,
  ),
  'max_delivery_distance_km' => SettingTexts(
    name: l10n.settingMaxDeliveryDistanceKmName,
    role: l10n.settingMaxDeliveryDistanceKmRole,
    help: l10n.settingMaxDeliveryDistanceKmHelp,
  ),
  'average_city_speed_kmh' => SettingTexts(
    name: l10n.settingAverageCitySpeedKmhName,
    role: l10n.settingAverageCitySpeedKmhRole,
    help: l10n.settingAverageCitySpeedKmhHelp,
  ),
  'average_highway_speed_kmh' => SettingTexts(
    name: l10n.settingAverageHighwaySpeedKmhName,
    role: l10n.settingAverageHighwaySpeedKmhRole,
    help: l10n.settingAverageHighwaySpeedKmhHelp,
  ),
  'city_highway_transition_km' => SettingTexts(
    name: l10n.settingCityHighwayTransitionKmName,
    role: l10n.settingCityHighwayTransitionKmRole,
    help: l10n.settingCityHighwayTransitionKmHelp,
  ),
  'currency' => SettingTexts(
    name: l10n.settingCurrencyName,
    role: l10n.settingCurrencyRole,
    help: l10n.settingCurrencyHelp,
  ),
  'birthday_gift_enabled' => SettingTexts(
    name: l10n.settingBirthdayGiftEnabledName,
    role: l10n.settingBirthdayGiftEnabledRole,
    help: l10n.settingBirthdayGiftEnabledHelp,
  ),
  'birthday_gift_cap' => SettingTexts(
    name: l10n.settingBirthdayGiftCapName,
    role: l10n.settingBirthdayGiftCapRole,
    help: l10n.settingBirthdayGiftCapHelp,
  ),
  'customer_restaurant_radius_km' => SettingTexts(
    name: l10n.settingCustomerRestaurantRadiusKmName,
    role: l10n.settingCustomerRestaurantRadiusKmRole,
    help: l10n.settingCustomerRestaurantRadiusKmHelp,
  ),
  'customer_restaurant_prefilter_radius_km' => SettingTexts(
    name: l10n.settingCustomerRestaurantPrefilterRadiusKmName,
    role: l10n.settingCustomerRestaurantPrefilterRadiusKmRole,
    help: l10n.settingCustomerRestaurantPrefilterRadiusKmHelp,
  ),
  'privacy_policy_url' => SettingTexts(
    name: l10n.settingPrivacyPolicyUrlName,
    role: l10n.settingPrivacyPolicyUrlRole,
    help: l10n.settingPrivacyPolicyUrlHelp,
  ),
  'terms_of_service_url' => SettingTexts(
    name: l10n.settingTermsOfServiceUrlName,
    role: l10n.settingTermsOfServiceUrlRole,
    help: l10n.settingTermsOfServiceUrlHelp,
  ),
  'min_order_scheduling_minutes' => SettingTexts(
    name: l10n.settingMinOrderSchedulingMinutesName,
    role: l10n.settingMinOrderSchedulingMinutesRole,
    help: l10n.settingMinOrderSchedulingMinutesHelp,
  ),
  'number_of_orders_to_be_trusted' => SettingTexts(
    name: l10n.settingNumberOfOrdersToBeTrustedName,
    role: l10n.settingNumberOfOrdersToBeTrustedRole,
    help: l10n.settingNumberOfOrdersToBeTrustedHelp,
  ),
  'operator_sees_customer_names' => SettingTexts(
    name: l10n.settingOperatorSeesCustomerNamesName,
    role: l10n.settingOperatorSeesCustomerNamesRole,
    help: l10n.settingOperatorSeesCustomerNamesHelp,
  ),
  'restaurant_customer_phone' => SettingTexts(
    name: l10n.settingRestaurantCustomerPhoneName,
    role: l10n.settingRestaurantCustomerPhoneRole,
    help: l10n.settingRestaurantCustomerPhoneHelp,
  ),
  'otp_validity_minutes' => SettingTexts(
    name: l10n.settingOtpValidityMinutesName,
    role: l10n.settingOtpValidityMinutesRole,
    help: l10n.settingOtpValidityMinutesHelp,
  ),
  'otp_resend_wait_seconds' => SettingTexts(
    name: l10n.settingOtpResendWaitSecondsName,
    role: l10n.settingOtpResendWaitSecondsRole,
    help: l10n.settingOtpResendWaitSecondsHelp,
  ),
  'max_saved_addresses' => SettingTexts(
    name: l10n.settingMaxSavedAddressesName,
    role: l10n.settingMaxSavedAddressesRole,
    help: l10n.settingMaxSavedAddressesHelp,
  ),
  'max_items_per_order' => SettingTexts(
    name: l10n.settingMaxItemsPerOrderName,
    role: l10n.settingMaxItemsPerOrderRole,
    help: l10n.settingMaxItemsPerOrderHelp,
  ),
  'max_quantity_per_item' => SettingTexts(
    name: l10n.settingMaxQuantityPerItemName,
    role: l10n.settingMaxQuantityPerItemRole,
    help: l10n.settingMaxQuantityPerItemHelp,
  ),
  'max_items_per_shop_order' => SettingTexts(
    name: l10n.settingMaxItemsPerShopOrderName,
    role: l10n.settingMaxItemsPerShopOrderRole,
    help: l10n.settingMaxItemsPerShopOrderHelp,
  ),
  'max_quantity_per_shop_item' => SettingTexts(
    name: l10n.settingMaxQuantityPerShopItemName,
    role: l10n.settingMaxQuantityPerShopItemRole,
    help: l10n.settingMaxQuantityPerShopItemHelp,
  ),
  'missing_item_answer_minutes' => SettingTexts(
    name: l10n.settingMissingItemAnswerMinutesName,
    role: l10n.settingMissingItemAnswerMinutesRole,
    help: l10n.settingMissingItemAnswerMinutesHelp,
  ),
  'amount_rounding_step' => SettingTexts(
    name: l10n.settingAmountRoundingStepName,
    role: l10n.settingAmountRoundingStepRole,
    help: l10n.settingAmountRoundingStepHelp,
  ),
  'loyalty_coupon_validity_days' => SettingTexts(
    name: l10n.settingLoyaltyCouponValidityDaysName,
    role: l10n.settingLoyaltyCouponValidityDaysRole,
    help: l10n.settingLoyaltyCouponValidityDaysHelp,
  ),
  'default_delivery_time_minutes' => SettingTexts(
    name: l10n.settingDefaultDeliveryTimeMinutesName,
    role: l10n.settingDefaultDeliveryTimeMinutesRole,
    help: l10n.settingDefaultDeliveryTimeMinutesHelp,
  ),
  'route_cache_minutes' => SettingTexts(
    name: l10n.settingRouteCacheMinutesName,
    role: l10n.settingRouteCacheMinutesRole,
    help: l10n.settingRouteCacheMinutesHelp,
  ),
  'max_route_lookups_per_day' => SettingTexts(
    name: l10n.settingMaxRouteLookupsPerDayName,
    role: l10n.settingMaxRouteLookupsPerDayRole,
    help: l10n.settingMaxRouteLookupsPerDayHelp,
  ),
  'max_route_lookups_per_customer_per_day' => SettingTexts(
    name: l10n.settingMaxRouteLookupsPerCustomerPerDayName,
    role: l10n.settingMaxRouteLookupsPerCustomerPerDayRole,
    help: l10n.settingMaxRouteLookupsPerCustomerPerDayHelp,
  ),
  'no_driver_alert_minutes' => SettingTexts(
    name: l10n.settingNoDriverAlertMinutesName,
    role: l10n.settingNoDriverAlertMinutesRole,
    help: l10n.settingNoDriverAlertMinutesHelp,
  ),
  'max_no_driver_reminders' => SettingTexts(
    name: l10n.settingMaxNoDriverRemindersName,
    role: l10n.settingMaxNoDriverRemindersRole,
    help: l10n.settingMaxNoDriverRemindersHelp,
  ),
  'wait_for_driver_before_preparing' => SettingTexts(
    name: l10n.settingWaitForDriverBeforePreparingName,
    role: l10n.settingWaitForDriverBeforePreparingRole,
    help: l10n.settingWaitForDriverBeforePreparingHelp,
  ),
  'no_driver_customer_minutes' => SettingTexts(
    name: l10n.settingNoDriverCustomerMinutesName,
    role: l10n.settingNoDriverCustomerMinutesRole,
    help: l10n.settingNoDriverCustomerMinutesHelp,
  ),
  'max_delivery_fee_added' => SettingTexts(
    name: l10n.settingMaxDeliveryFeeAddedName,
    role: l10n.settingMaxDeliveryFeeAddedRole,
    help: l10n.settingMaxDeliveryFeeAddedHelp,
  ),
  'scheduled_delivery_opens_minutes' => SettingTexts(
    name: l10n.settingScheduledDeliveryOpensMinutesName,
    role: l10n.settingScheduledDeliveryOpensMinutesRole,
    help: l10n.settingScheduledDeliveryOpensMinutesHelp,
  ),
  'no_driver_cancel_minutes' => SettingTexts(
    name: l10n.settingNoDriverCancelMinutesName,
    role: l10n.settingNoDriverCancelMinutesRole,
    help: l10n.settingNoDriverCancelMinutesHelp,
  ),
  'stuck_order_reminder_minutes' => SettingTexts(
    name: l10n.settingStuckOrderReminderMinutesName,
    role: l10n.settingStuckOrderReminderMinutesRole,
    help: l10n.settingStuckOrderReminderMinutesHelp,
  ),
  'stuck_order_max_reminders' => SettingTexts(
    name: l10n.settingStuckOrderMaxRemindersName,
    role: l10n.settingStuckOrderMaxRemindersRole,
    help: l10n.settingStuckOrderMaxRemindersHelp,
  ),
  'stuck_order_operator_minutes' => SettingTexts(
    name: l10n.settingStuckOrderOperatorMinutesName,
    role: l10n.settingStuckOrderOperatorMinutesRole,
    help: l10n.settingStuckOrderOperatorMinutesHelp,
  ),
  'stuck_order_max_operator_alerts' => SettingTexts(
    name: l10n.settingStuckOrderMaxOperatorAlertsName,
    role: l10n.settingStuckOrderMaxOperatorAlertsRole,
    help: l10n.settingStuckOrderMaxOperatorAlertsHelp,
  ),
  'stuck_order_cancel_minutes' => SettingTexts(
    name: l10n.settingStuckOrderCancelMinutesName,
    role: l10n.settingStuckOrderCancelMinutesRole,
    help: l10n.settingStuckOrderCancelMinutesHelp,
  ),
  'restaurant_adds_for_driver' => SettingTexts(
    name: l10n.settingRestaurantAddsForDriverName,
    role: l10n.settingRestaurantAddsForDriverRole,
    help: l10n.settingRestaurantAddsForDriverHelp,
  ),
  'max_restaurant_adds_for_driver' => SettingTexts(
    name: l10n.settingMaxRestaurantAddsForDriverName,
    role: l10n.settingMaxRestaurantAddsForDriverRole,
    help: l10n.settingMaxRestaurantAddsForDriverHelp,
  ),
  'max_arrival_notices' => SettingTexts(
    name: l10n.settingMaxArrivalNoticesName,
    role: l10n.settingMaxArrivalNoticesRole,
    help: l10n.settingMaxArrivalNoticesHelp,
  ),
  'driver_bonus_enabled' => SettingTexts(
    name: l10n.settingDriverBonusEnabledName,
    role: l10n.settingDriverBonusEnabledRole,
    help: l10n.settingDriverBonusEnabledHelp,
  ),
  'driver_bonus_max_per_order' => SettingTexts(
    name: l10n.settingDriverBonusMaxPerOrderName,
    role: l10n.settingDriverBonusMaxPerOrderRole,
    help: l10n.settingDriverBonusMaxPerOrderHelp,
  ),
  'driver_bonus_max_per_operator_per_day' => SettingTexts(
    name: l10n.settingDriverBonusMaxPerOperatorPerDayName,
    role: l10n.settingDriverBonusMaxPerOperatorPerDayRole,
    help: l10n.settingDriverBonusMaxPerOperatorPerDayHelp,
  ),
  'driver_bonus_max_per_day' => SettingTexts(
    name: l10n.settingDriverBonusMaxPerDayName,
    role: l10n.settingDriverBonusMaxPerDayRole,
    help: l10n.settingDriverBonusMaxPerDayHelp,
  ),
  'rain_fee_enabled' => SettingTexts(
    name: l10n.settingRainFeeEnabledName,
    role: l10n.settingRainFeeEnabledRole,
    help: l10n.settingRainFeeEnabledHelp,
  ),
  'map_default_latitude' => SettingTexts(
    name: l10n.settingMapDefaultLatitudeName,
    role: l10n.settingMapDefaultLatitudeRole,
    help: l10n.settingMapDefaultLatitudeHelp,
  ),
  'map_default_longitude' => SettingTexts(
    name: l10n.settingMapDefaultLongitudeName,
    role: l10n.settingMapDefaultLongitudeRole,
    help: l10n.settingMapDefaultLongitudeHelp,
  ),
  'app_mapbox_access_token' => SettingTexts(
    name: l10n.settingAppMapboxAccessTokenName,
    role: l10n.settingAppMapboxAccessTokenRole,
    help: l10n.settingAppMapboxAccessTokenHelp,
  ),
  'local_timezone' => SettingTexts(
    name: l10n.settingLocalTimezoneName,
    role: l10n.settingLocalTimezoneRole,
    help: l10n.settingLocalTimezoneHelp,
  ),
  'best_seller_count' => SettingTexts(
    name: l10n.settingBestSellerCountName,
    role: l10n.settingBestSellerCountRole,
    help: l10n.settingBestSellerCountHelp,
  ),
  'best_seller_days' => SettingTexts(
    name: l10n.settingBestSellerDaysName,
    role: l10n.settingBestSellerDaysRole,
    help: l10n.settingBestSellerDaysHelp,
  ),
  'best_seller_min_orders' => SettingTexts(
    name: l10n.settingBestSellerMinOrdersName,
    role: l10n.settingBestSellerMinOrdersRole,
    help: l10n.settingBestSellerMinOrdersHelp,
  ),
  'loyalty_enabled' => SettingTexts(
    name: l10n.settingLoyaltyEnabledName,
    role: l10n.settingLoyaltyEnabledRole,
    help: l10n.settingLoyaltyEnabledHelp,
  ),
  'loyalty_earn_rate' => SettingTexts(
    name: l10n.settingLoyaltyEarnRateName,
    role: l10n.settingLoyaltyEarnRateRole,
    help: l10n.settingLoyaltyEarnRateHelp,
  ),
  'loyalty_redeem_rate' => SettingTexts(
    name: l10n.settingLoyaltyRedeemRateName,
    role: l10n.settingLoyaltyRedeemRateRole,
    help: l10n.settingLoyaltyRedeemRateHelp,
  ),
  'loyalty_min_redeem_points' => SettingTexts(
    name: l10n.settingLoyaltyMinRedeemPointsName,
    role: l10n.settingLoyaltyMinRedeemPointsRole,
    help: l10n.settingLoyaltyMinRedeemPointsHelp,
  ),
  'loyalty_tiers' => SettingTexts(
    name: l10n.settingLoyaltyTiersName,
    role: l10n.settingLoyaltyTiersRole,
    help: l10n.settingLoyaltyTiersHelp,
  ),
  'max_coupons_per_category' => SettingTexts(
    name: l10n.settingMaxCouponsPerCategoryName,
    role: l10n.settingMaxCouponsPerCategoryRole,
    help: l10n.settingMaxCouponsPerCategoryHelp,
  ),
  'max_coupon_categories' => SettingTexts(
    name: l10n.settingMaxCouponCategoriesName,
    role: l10n.settingMaxCouponCategoriesRole,
    help: l10n.settingMaxCouponCategoriesHelp,
  ),
  'google_play_url' => SettingTexts(
    name: l10n.settingGooglePlayUrlName,
    role: l10n.settingGooglePlayUrlRole,
    help: l10n.settingGooglePlayUrlHelp,
  ),
  'customer_apk_path' => SettingTexts(
    name: l10n.settingCustomerApkPathName,
    role: l10n.settingCustomerApkPathRole,
    help: l10n.settingCustomerApkPathHelp,
  ),
  _ => null,
};

/// The values of the setting [key] when it has only a few, as the manager reads
/// them; null for any other. The server refuses any other value.
Map<String, String>? settingChoices(AppLocalizations l10n, String key) =>
    switch (key) {
      'restaurant_customer_phone' => {
        'in_progress': l10n.settingRestaurantCustomerPhoneInProgress,
        'always': l10n.settingRestaurantCustomerPhoneAlways,
        'never': l10n.settingRestaurantCustomerPhoneNever,
      },
      _ => null,
    };

/// A setting's name; one the app has none for shows its key, made readable.
String settingName(AppLocalizations l10n, String key) =>
    settingTexts(l10n, key)?.name ?? readableKey(key);

/// The unit written after the number a setting holds, [count]; null for one
/// without. The server's keys name theirs.
String? settingUnit(AppLocalizations l10n, String key, num count) =>
    switch (key) {
      'fixed_delivery_fee' ||
      'price_per_meter' ||
      'minimum_delivery_fee' ||
      'maximum_delivery_fee' ||
      'amount_rounding_step' ||
      'birthday_gift_cap' ||
      'loyalty_redeem_rate' ||
      'max_delivery_fee_added' ||
      'max_restaurant_adds_for_driver' ||
      'driver_bonus_max_per_order' ||
      'driver_bonus_max_per_operator_per_day' ||
      'driver_bonus_max_per_day' => l10n.currency,
      _ when key.endsWith('_percentage') => '%',
      _ when key.endsWith('_km') => l10n.km,
      _ when key.endsWith('_kg') => l10n.kilogramsAbbr,
      _ when key.endsWith('_grams') => l10n.gramsAbbr,
      _ when key.endsWith('_kmh') => l10n.kmPerHourAbbr,
      _ when key.endsWith('_minutes') => l10n.minutesAbbr,
      _ when key.endsWith('_seconds') => l10n.secondsAbbr,
      _ when key.endsWith('_days') => l10n.daysUnit(count),
      _ => null,
    };

/// The [value] of the setting [key] as the manager reads it: "20 DZD", "Never",
/// "100, 200, 500".
String settingValue(AppLocalizations l10n, String key, String value) {
  if (value.isEmpty) return l10n.emptyInParentheses;
  if (key == 'loyalty_tiers') return tiersText(value);

  final number = num.tryParse(value);
  if (number == null) return value;
  final zero = number != 0
      ? null
      : switch (key) {
          'minimum_delivery_fee' || 'maximum_delivery_fee' => l10n.settingNone,
          'no_driver_cancel_minutes' ||
          'stuck_order_cancel_minutes' => l10n.settingNever,
          'max_no_driver_reminders' => l10n.settingNoLimit,
          _ => null,
        };
  final unit = settingUnit(l10n, key, number);
  // The number and its unit never part at the end of a line
  return zero ?? (unit == null ? value : '$value\u00A0$unit');
}

/// The redemption tiers as the manager reads and types them: "[100,200]", the
/// server's list, reads "100, 200".
String tiersText(String list) =>
    list.replaceAll(RegExp(r'[\[\]\s]'), '').replaceAll(',', ', ');

/// The server's list of the tiers [typed], "100, 200"; null when one is not a
/// whole number above 0.
String? tiersValue(String typed) {
  final tiers = [
    for (final tier in typed.split(RegExp(r'[,،;\s]+')))
      if (tier.isNotEmpty) parseTypedAmount(tier),
  ];
  if (tiers.isEmpty || tiers.any((t) => t == null || t <= 0 || t % 1 != 0)) {
    return null;
  }
  return '[${tiers.map((t) => t!.toInt()).join(',')}]';
}

/// A key the app has no name for, made readable: "max_items" reads
/// "Max Items".
String readableKey(String raw) => raw
    .replaceAll('_', ' ')
    .split(' ')
    .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
    .join(' ');
