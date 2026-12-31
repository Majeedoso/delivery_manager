import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/features/dashboard/domain/entities/app_dashboard.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// A page a section leads to, under its settings.
typedef SettingsPage = ({
  IconData icon,
  String title,
  String hint,
  String route,
});

/// Settings that go together, in one card.
typedef SettingsSection = ({
  String title,
  List<AppDashboard> settings,
  List<SettingsPage> pages,
});

/// A page of the platform settings.
typedef SettingsTopic = ({
  String id,
  String picture,
  String name,
  List<SettingsSection> sections,
});

/// The platform's [settings] by topic, then by section, what goes together in
/// one place (the owner's ask, 2026-12-24): the server's own groups mixed 30
/// settings under "Delivery". A setting is placed here by its key; one the app
/// does not know (added on the server since) is under General, "Other".
List<SettingsTopic> settingsTopics(
  AppLocalizations l10n,
  List<AppDashboard> settings,
) {
  // Each section takes its settings out: "Other", the last one, gets the rest
  final left = {for (final setting in settings) setting.key: setting};

  SettingsSection section(
    String title,
    List<String> keys, [
    List<SettingsPage> pages = const [],
  ]) => (
    title: title,
    settings: [for (final key in keys) ?left.remove(key)],
    pages: pages,
  );

  SettingsTopic topic(
    String id,
    String picture,
    String name,
    List<SettingsSection> sections,
  ) => (
    id: id,
    picture: picture,
    name: name,
    // A server not updated yet may not have a section's settings
    sections: [
      for (final section in sections)
        if (section.settings.isNotEmpty || section.pages.isNotEmpty) section,
    ],
  );

  return [
    topic(
      'commissions',
      'assets/images/fluent/money_bag.png',
      l10n.settingsTopicCommissions,
      [
        section(l10n.settingsSectionForEveryone, [
          'system_manager_order_percentage',
          'system_manager_delivery_fee_percentage',
        ]),
        section(
          l10n.settingsSectionAgreed,
          [],
          [
            (
              icon: Icons.storefront_outlined,
              title: l10n.restaurantCommissions,
              hint: l10n.restaurantCommissionsEntryHint,
              route: AppRoutes.restaurantCommissions,
            ),
            (
              icon: Icons.delivery_dining_outlined,
              title: l10n.driverCommissions,
              hint: l10n.driverCommissionsEntryHint,
              route: AppRoutes.driverCommissions,
            ),
          ],
        ),
      ],
    ),
    topic(
      'delivery_fee',
      'assets/images/fluent/coin.png',
      l10n.deliveryFee,
      [
        section(l10n.settingsSectionPrice, [
          'fixed_delivery_fee',
          'price_per_meter',
          'minimum_delivery_fee',
          'maximum_delivery_fee',
          'amount_rounding_step',
        ]),
        section(
          l10n.settingsSectionByHour,
          [],
          [
            (
              icon: Icons.schedule,
              title: l10n.deliveryFeeSessions,
              hint: l10n.deliveryFeeSessionsEntryHint,
              route: AppRoutes.deliveryFeeSessions,
            ),
          ],
        ),
        section(
          l10n.settingsSectionRain,
          ['rain_fee_enabled'],
          [
            (
              icon: Icons.water_drop_outlined,
              title: l10n.rainFee,
              hint: l10n.rainFeeEntryHint,
              route: AppRoutes.rainFee,
            ),
          ],
        ),
      ],
    ),
    topic(
      'drivers',
      'assets/images/fluent/motor_scooter.png',
      l10n.drivers,
      [
        section(l10n.settingsSectionDeliveries, [
          'max_driver_concurrent_orders',
          'max_arrival_notices',
        ]),
        section(
          l10n.settingsSectionWeight,
          [
            'weight_limit_enabled',
            'default_driver_max_weight_kg',
            'default_item_weight_grams',
          ],
          [
            (
              icon: Icons.scale_outlined,
              title: l10n.driverWeightLimits,
              hint: l10n.driverWeightLimitsEntryHint,
              route: AppRoutes.driverWeightLimits,
            ),
          ],
        ),
        section(l10n.settingsSectionFindingDriver, [
          'wait_for_driver_before_preparing',
          'no_driver_customer_minutes',
          'no_driver_alert_minutes',
          'max_no_driver_reminders',
          'no_driver_cancel_minutes',
        ]),
        section(l10n.settingsSectionExtraForDriver, [
          'max_delivery_fee_added',
          'restaurant_adds_for_driver',
          'max_restaurant_adds_for_driver',
        ]),
        section(l10n.settingsSectionBonus, [
          'driver_bonus_enabled',
          'driver_bonus_max_per_order',
          'driver_bonus_max_per_operator_per_day',
          'driver_bonus_max_per_day',
        ]),
      ],
    ),
    topic(
      'orders',
      'assets/images/fluent/shopping_bags.png',
      l10n.orders,
      [
        section(l10n.settingsSectionNewCustomers, [
          'number_of_orders_to_be_trusted',
        ]),
        section(l10n.settingsSectionCustomerDetails, [
          'operator_sees_customer_names',
          'restaurant_customer_phone',
        ]),
        section(l10n.settingsSectionOrderSize, [
          'max_items_per_order',
          'max_quantity_per_item',
          'max_items_per_shop_order',
          'max_quantity_per_shop_item',
        ]),
        section(l10n.settingsSectionScheduled, [
          'min_order_scheduling_minutes',
          'scheduled_delivery_opens_minutes',
        ]),
        section(l10n.settingsSectionMissingDish, [
          'missing_item_answer_minutes',
        ]),
        section(l10n.settingsSectionLate, [
          'stuck_order_reminder_minutes',
          'stuck_order_max_reminders',
          'stuck_order_operator_minutes',
          'stuck_order_max_operator_alerts',
          'stuck_order_cancel_minutes',
        ]),
      ],
    ),
    topic(
      'distances',
      'assets/images/fluent/world_map.png',
      l10n.settingsTopicDistances,
      [
        section(
          l10n.settingsSectionHowFar,
          [
            'max_delivery_distance_km',
            'customer_restaurant_radius_km',
            'customer_restaurant_prefilter_radius_km',
          ],
          [
            (
              icon: Icons.place_outlined,
              title: l10n.deliveryAreas,
              hint: l10n.deliveryAreasHelp,
              route: AppRoutes.deliveryAreas,
            ),
          ],
        ),
        section(l10n.settingsSectionNoRoute, [
          'default_delivery_time_minutes',
          'average_city_speed_kmh',
          'average_highway_speed_kmh',
          'city_highway_transition_km',
        ]),
        section(l10n.settingsSectionMap, [
          'map_default_latitude',
          'map_default_longitude',
          'app_mapbox_access_token',
        ]),
        section(l10n.settingsSectionRoads, [
          'route_cache_minutes',
          'max_route_lookups_per_day',
          'max_route_lookups_per_customer_per_day',
        ]),
      ],
    ),
    topic(
      'offers',
      'assets/images/fluent/wrapped_gift.png',
      l10n.settingsTopicOffers,
      [
        section(l10n.settingsSectionLoyalty, [
          'loyalty_enabled',
          'loyalty_earn_rate',
          'loyalty_redeem_rate',
          'loyalty_min_redeem_points',
          'loyalty_tiers',
          'loyalty_coupon_validity_days',
        ]),
        section(l10n.settingsSectionBirthday, [
          'birthday_gift_enabled',
          'birthday_gift_cap',
        ]),
        section(l10n.settingsSectionCoupons, [
          'max_coupons_per_category',
          'max_coupon_categories',
        ]),
        section(l10n.settingsSectionBestSellers, [
          'best_seller_count',
          'best_seller_days',
          'best_seller_min_orders',
        ]),
      ],
    ),
    topic(
      'contact',
      'assets/images/fluent/telephone_receiver.png',
      l10n.settingsTopicContact,
      [
        section(l10n.settingsSectionContactDetails, [
          'contact_email',
          'contact_phone',
          'contact_website',
          'contact_address',
        ]),
        section(l10n.settingsSectionLegal, [
          'privacy_policy_url',
          'terms_of_service_url',
        ]),
        section(l10n.settingsSectionDownload, [
          'google_play_url',
          'customer_apk_path',
        ]),
      ],
    ),
    topic(
      'general',
      'assets/images/fluent/gear.png',
      l10n.settingsTopicGeneral,
      [
        section(l10n.settingsSectionCodes, [
          'otp_validity_minutes',
          'otp_resend_wait_seconds',
        ]),
        section(l10n.settingsSectionCustomerAccounts, ['max_saved_addresses']),
        section(l10n.settingsSectionCountry, ['currency', 'local_timezone']),
        section(l10n.settingsSectionOther, left.keys.toList()),
      ],
    ),
  ];
}
