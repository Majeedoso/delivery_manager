import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/features/dashboard/data/models/app_dashboard_model.dart';
import 'package:delivery_manager/features/dashboard/domain/entities/app_dashboard.dart';
import 'package:delivery_manager/features/dashboard/presentation/controller/dashboard_bloc.dart';
import 'package:delivery_manager/features/dashboard/presentation/controller/dashboard_event.dart';
import 'package:delivery_manager/features/dashboard/presentation/controller/dashboard_state.dart';
import 'package:delivery_manager/features/dashboard/presentation/screens/dashboard_category_screen.dart';
import 'package:delivery_manager/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:delivery_manager/features/dashboard/presentation/setting_texts.dart';
import 'package:delivery_manager/features/dashboard/presentation/settings_topics.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/api_json.dart';
import '../../helpers/fakes.dart';
import '../../helpers/locator.dart';
import '../../helpers/pump.dart';
import '../../helpers/readable.dart';
import '../../helpers/routes.dart';

/// Every setting of the server, its type there and a value.
const serverSettings = {
  'amount_rounding_step': ('integer', '5'),
  'app_mapbox_access_token': ('string', 'pk.eyJ1IjoiZXhhbXBsZSJ9.eyJ1IjoiZXhhbXBsZSJ9.eyJ1IjoiZXhhbXBsZSJ9.signature'),
  'average_city_speed_kmh': ('decimal', '30'),
  'average_highway_speed_kmh': ('decimal', '60'),
  'best_seller_count': ('integer', '3'),
  'best_seller_days': ('integer', '30'),
  'best_seller_min_orders': ('integer', '5'),
  'birthday_gift_cap': ('integer', '2000'),
  'birthday_gift_enabled': ('boolean', '1'),
  'city_highway_transition_km': ('decimal', '5'),
  'contact_address': ('string', 'Rue Didouche Mourad, Alger'),
  'contact_email': ('string', 'contact@example.com'),
  'contact_phone': ('string', '+213 555 12 34 56'),
  'contact_website': ('string', 'www.example.com'),
  'currency': ('string', 'DZD'),
  'customer_apk_path': ('string', 'downloads/Hanya.apk'),
  'customer_restaurant_prefilter_radius_km': ('string', '600'),
  'customer_restaurant_radius_km': ('string', '20'),
  'default_delivery_time_minutes': ('integer', '30'),
  'default_driver_max_weight_kg': ('integer', '15'),
  'default_item_weight_grams': ('integer', '500'),
  'driver_bonus_enabled': ('boolean', '0'),
  'driver_bonus_max_per_day': ('integer', '600'),
  'driver_bonus_max_per_operator_per_day': ('integer', '300'),
  'driver_bonus_max_per_order': ('integer', '100'),
  'fixed_delivery_fee': ('decimal', '20'),
  'google_play_url': ('string', ''),
  'local_timezone': ('string', 'Africa/Algiers'),
  'loyalty_coupon_validity_days': ('integer', '30'),
  'loyalty_earn_rate': ('number', '0.1'),
  'loyalty_enabled': ('boolean', '1'),
  'loyalty_min_redeem_points': ('number', '100'),
  'loyalty_redeem_rate': ('number', '0.5'),
  'loyalty_tiers': ('json', '[100,200,500,700,1000,2000]'),
  'map_default_latitude': ('decimal', '36.7538'),
  'map_default_longitude': ('decimal', '-0.6331'),
  'max_arrival_notices': ('integer', '3'),
  'max_coupon_categories': ('integer', '3'),
  'max_coupons_per_category': ('integer', '1'),
  'max_delivery_distance_km': ('decimal', '15'),
  'max_delivery_fee_added': ('integer', '100'),
  'max_driver_concurrent_orders': ('integer', '6'),
  'max_items_per_order': ('integer', '20'),
  'max_items_per_shop_order': ('integer', '50'),
  'max_no_driver_reminders': ('integer', '6'),
  'max_quantity_per_item': ('integer', '10'),
  'max_quantity_per_shop_item': ('integer', '50'),
  'max_restaurant_adds_for_driver': ('integer', '500'),
  'max_route_lookups_per_customer_per_day': ('integer', '200'),
  'max_route_lookups_per_day': ('integer', '3000'),
  'max_saved_addresses': ('integer', '10'),
  'maximum_delivery_fee': ('decimal', '0'),
  'min_order_scheduling_minutes': ('integer', '30'),
  'minimum_delivery_fee': ('decimal', '0'),
  'missing_item_answer_minutes': ('integer', '10'),
  'no_driver_alert_minutes': ('integer', '10'),
  'no_driver_cancel_minutes': ('integer', '120'),
  'no_driver_customer_minutes': ('integer', '5'),
  'number_of_orders_to_be_trusted': ('integer', '2'),
  'operator_sees_customer_names': ('boolean', '1'),
  'otp_resend_wait_seconds': ('integer', '120'),
  'otp_validity_minutes': ('integer', '10'),
  'price_per_meter': ('decimal', '0.02'),
  'privacy_policy_url': ('string', 'https://example.com/privacy-policy'),
  'rain_fee_enabled': ('boolean', '0'),
  'restaurant_adds_for_driver': ('boolean', '1'),
  'restaurant_customer_phone': ('string', 'always'),
  'route_cache_minutes': ('integer', '10'),
  'scheduled_delivery_opens_minutes': ('integer', '15'),
  'stuck_order_cancel_minutes': ('integer', '10'),
  'stuck_order_max_operator_alerts': ('integer', '3'),
  'stuck_order_max_reminders': ('integer', '2'),
  'stuck_order_operator_minutes': ('integer', '10'),
  'stuck_order_reminder_minutes': ('integer', '5'),
  'system_manager_delivery_fee_percentage': ('decimal', '20'),
  'system_manager_order_percentage': ('decimal', '10'),
  'terms_of_service_url': ('string', 'https://example.com/terms-of-service'),
  'wait_for_driver_before_preparing': ('boolean', '1'),
  'weight_limit_enabled': ('boolean', '0'),
};

/// The platform's settings, arranged by topic (the owner's ask, 2026-12-24):
/// what goes together in one place, each value with its unit and never its
/// type, changed with a tap; and a search over all of them.
void main() {
  late MockDashboardBloc dashboard;
  late StreamController<DashboardState> states;
  late RouteLog routes;
  final en = lookupAppLocalizations(const Locale('en'));
  final fr = lookupAppLocalizations(const Locale('fr'));

  final all = [
    for (final (index, MapEntry(:key, value: (type, value)))
        in serverSettings.entries.indexed)
      AppDashboardModel.fromJson(
        settingJson(id: index + 1, key: key, type: type, value: value),
      ),
  ];
  int idOf(String key) => all.firstWhere((s) => s.key == key).id;

  /// The server's settings with [value] as the one of [key].
  List<AppDashboard> withValue(String key, String value) => [
    for (final setting in all)
      if (setting.key == key)
        AppDashboardModel.fromJson(
          settingJson(
            id: setting.id,
            key: key,
            type: setting.type,
            value: value,
          ),
        )
      else
        setting,
  ];

  final unknown = AppDashboardModel.fromJson(
    settingJson(
      id: 900,
      key: 'night_surcharge',
      value: '15',
      type: 'integer',
      category: 'night_service',
      description: 'Surcharge at night',
    ),
  );

  DashboardState loaded(List<AppDashboard> settings) => DashboardState(
    settings: settings,
    settingsStatus: DashboardSettingsStatus.loaded,
  );

  setUpAll(registerFallbacks);

  setUp(() {
    dashboard = MockDashboardBloc();
    states = StreamController<DashboardState>.broadcast();
    addTearDown(states.close);
    routes = RouteLog();
  });

  Future<void> pump(
    WidgetTester tester,
    Widget page, {
    DashboardState? state,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
    bool settle = true,
  }) {
    whenListen(dashboard, states.stream, initialState: state ?? loaded(all));
    return pumpPage(
      tester,
      page,
      locale: locale,
      themeMode: themeMode,
      settle: settle,
      routes: routes,
      blocs: [BlocProvider<DashboardBloc>.value(value: dashboard)],
    );
  }

  DashboardCategoryScreen topic(String id) =>
      DashboardCategoryScreen(category: id);

  List<DashboardEvent> added() =>
      verify(() => dashboard.add(captureAny())).captured.cast<DashboardEvent>();

  Finder row(String key) => find.byWidgetPredicate(
    (w) => w is Semantics && w.properties.identifier == 'setting.row.$key',
  );
  Finder inRow(String key, Finder what) =>
      find.descendant(of: row(key), matching: what);

  Future<void> scrollTo(WidgetTester tester, Finder what) async {
    await tester.scrollUntilVisible(
      what,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String words) async {
    await tester.enterText(find.byType(TextField), words);
    await tester.pumpAndSettle();
  }

  group('the arrangement', () {
    List<(String, String)> places(AppLocalizations l10n, String key) => [
      for (final topic in settingsTopics(l10n, all))
        for (final section in topic.sections)
          for (final setting in section.settings)
            if (setting.key == key) (topic.id, section.title),
    ];

    test('each setting of the server is in one place, and has its texts in the '
        'three languages', () {
      expect(serverSettings, hasLength(79));
      for (final language in ['en', 'fr', 'ar']) {
        final l10n = lookupAppLocalizations(Locale(language));
        for (final key in serverSettings.keys) {
          expect(places(l10n, key), hasLength(1), reason: '$language $key');
          expect(
            places(l10n, key).single.$2,
            isNot(l10n.settingsSectionOther),
            reason: '$language $key',
          );
          final texts = settingTexts(l10n, key);
          expect(texts, isNotNull, reason: '$language $key');
          expect(
            [texts!.name, texts.role, texts.help].every((t) => t.isNotEmpty),
            isTrue,
            reason: '$language $key',
          );
        }
      }
    });

    test('a page that names two settings the same way would not tell them '
        'apart', () {
      for (final language in ['en', 'fr', 'ar']) {
        final l10n = lookupAppLocalizations(Locale(language));
        for (final topic in settingsTopics(l10n, all)) {
          final names = [
            for (final section in topic.sections)
              for (final setting in section.settings)
                settingName(l10n, setting.key),
          ];
          expect(names.toSet(), hasLength(names.length), reason: topic.id);
        }
      }
    });

    test('one added on the server since is under General', () {
      final general = settingsTopics(en, [...all, unknown]).last;

      expect(general.id, 'general');
      expect(general.sections.last.title, en.settingsSectionOther);
      expect(general.sections.last.settings, [unknown]);
    });

    test('a section whose settings the server does not have yet is left '
        'out', () {
      final orders = settingsTopics(en, [
        for (final setting in all)
          if (!setting.key.startsWith('stuck_order')) setting,
      ]).firstWhere((topic) => topic.id == 'orders');

      expect(
        orders.sections.map((section) => section.title),
        isNot(contains(en.settingsSectionLate)),
      );
    });

    test('the values: with their unit, or in words', () {
      String shown(String key, String value) =>
          settingValue(en, key, value).replaceAll('\u00A0', ' ');

      expect(shown('system_manager_order_percentage', '10'), '10 %');
      expect(shown('price_per_meter', '0.02'), '0.02 DZD');
      expect(shown('max_delivery_distance_km', '15'), '15 km');
      // A text to the server
      expect(shown('customer_restaurant_radius_km', '20'), '20 km');
      expect(shown('default_driver_max_weight_kg', '15'), '15 kg');
      expect(shown('default_item_weight_grams', '500'), '500 g');
      expect(shown('average_city_speed_kmh', '30'), '30 km/h');
      expect(shown('otp_validity_minutes', '10'), '10 min');
      expect(shown('otp_resend_wait_seconds', '120'), '120 s');
      expect(shown('best_seller_days', '1'), '1 day');
      expect(shown('best_seller_days', '30'), '30 days');
      expect(shown('max_items_per_order', '20'), '20');
      expect(shown('minimum_delivery_fee', '0'), en.settingNone);
      expect(shown('maximum_delivery_fee', '500'), '500 DZD');
      expect(shown('no_driver_cancel_minutes', '0'), en.settingNever);
      expect(shown('stuck_order_cancel_minutes', '0'), en.settingNever);
      expect(shown('max_no_driver_reminders', '0'), en.settingNoLimit);
      expect(shown('driver_bonus_max_per_order', '0'), '0 DZD');
      expect(shown('loyalty_tiers', '[100, 200,500]'), '100, 200, 500');
      expect(shown('contact_address', ''), en.emptyInParentheses);
    });

    test('the redemption tiers as they are typed', () {
      expect(tiersValue('100, 200, 500'), '[100,200,500]');
      expect(tiersValue(' 100 200,\u060C 500, '), '[100,200,500]');
      expect(tiersValue('\u0661\u0660\u0660\u060C \u0662\u0660\u0660'), '[100,200]');
      for (final wrong in ['', '100, abc', '0', '-5', '12.5']) {
        expect(tiersValue(wrong), isNull, reason: wrong);
      }
    });
  });

  group('the topics', () {
    testWidgets('asks for every setting on arrival', (tester) async {
      await pump(tester, const DashboardScreen());

      expect(added(), [const LoadSettingsEvent()]);
    });

    testWidgets('each opens its page; what was changed there is read again', (
      tester,
    ) async {
      await pump(tester, const DashboardScreen());
      added();

      for (final topic in settingsTopics(en, all)) {
        await scrollTo(tester, find.text(topic.name));
        await tester.tap(find.text(topic.name));
        await tester.pumpAndSettle();
        expect(routes.names.last, AppRoutes.dashboardCategory);
        expect(routes.lastArguments, {'category': topic.id});
        verifyNever(() => dashboard.add(any()));

        routes.navigator!.pop();
        await tester.pumpAndSettle();
        expect(added(), [const LoadSettingsEvent()]);
      }
    });

    testWidgets('each says what is in it', (tester) async {
      await pump(tester, const DashboardScreen());

      expect(
        find.text('Price · By hour · In the rain'),
        findsOneWidget,
      );
    });

    testWidgets('while they are read again, they stay', (tester) async {
      await pump(
        tester,
        const DashboardScreen(),
        state: DashboardState(
          settings: all,
          settingsStatus: DashboardSettingsStatus.loading,
        ),
      );

      expect(find.text(en.settingsTopicCommissions), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('could not be read: why, in the manager\'s language, and a '
        'retry', (tester) async {
      await pump(
        tester,
        const DashboardScreen(),
        locale: const Locale('fr'),
        state: const DashboardState(
          settingsStatus: DashboardSettingsStatus.error,
          errorMessage: 'Network connection error',
        ),
      );
      added();

      expect(find.text(fr.errorConnectionError), findsOneWidget);
      await tester.tap(find.text(fr.retry));
      await tester.pump();
      expect(added(), [const LoadSettingsEvent(refresh: true)]);
    });

    testWidgets('loading: a spinner', (tester) async {
      await pump(
        tester,
        const DashboardScreen(),
        state: const DashboardState(
          settingsStatus: DashboardSettingsStatus.loading,
        ),
        settle: false,
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('nothing yet', (tester) async {
      await pump(tester, const DashboardScreen(), state: loaded([]));
      expect(find.text(en.noSettingsFound), findsOneWidget);
    });

    testWidgets('can be read in dark mode', (tester) async {
      await pump(tester, const DashboardScreen(), themeMode: ThemeMode.dark);

      expectReadable(tester);
    });

    for (final locale in const [Locale('fr'), Locale('ar')]) {
      testWidgets('fits a phone in ${locale.languageCode}, its search too', (
        tester,
      ) async {
        await pump(tester, const DashboardScreen(), locale: locale);
        expectWholeWords(tester);
        expect(tester.takeException(), isNull);

        await search(tester, lookupAppLocalizations(locale).orders);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('the search', () {
    testWidgets('finds the settings of a section, and says where they are', (
      tester,
    ) async {
      await pump(tester, const DashboardScreen());

      await search(tester, 'late');

      expect(find.text('Orders · Late orders'), findsOneWidget);
      expect(row('stuck_order_reminder_minutes'), findsOneWidget);
      expect(row('max_items_per_order'), findsNothing);
      expect(find.text(en.settingsTopicGeneral), findsNothing);
    });

    testWidgets('in the manager\'s language, without accents or capitals', (
      tester,
    ) async {
      await pump(tester, const DashboardScreen(), locale: const Locale('fr'));

      await search(tester, 'VALIDITE codes');

      expect(row('otp_validity_minutes'), findsOneWidget);
    });

    testWidgets('finds a page a topic leads to', (tester) async {
      await pump(tester, const DashboardScreen());

      await search(tester, 'driver commissions');
      await tester.tap(find.text(en.driverCommissions));
      await tester.pumpAndSettle();

      expect(routes.names.last, AppRoutes.driverCommissions);
    });

    testWidgets('changes a setting on the spot, and no keyboard comes back', (
      tester,
    ) async {
      await pump(tester, const DashboardScreen());
      added();

      await search(tester, 'fixed');
      await tester.tap(find.text(en.settingFixedDeliveryFeeName));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '25');
      await tester.tap(find.text(en.confirm));
      await tester.pumpAndSettle();

      expect(added(), [
        UpdateSettingEvent(id: idOf('fixed_delivery_fee'), value: '25'),
      ]);
      expect(tester.testTextInput.isVisible, isFalse);
    });

    testWidgets('finds nothing: says so, and is cleared', (tester) async {
      await pump(tester, const DashboardScreen());

      await search(tester, 'zzz');
      expect(find.text(en.noSettingsFound), findsOneWidget);

      await tester.tap(find.byTooltip(en.clear));
      await tester.pumpAndSettle();
      expect(find.text(en.settingsTopicCommissions), findsOneWidget);
    });
  });

  group('a topic\'s page', () {
    testWidgets('asks for the settings on arrival', (tester) async {
      await pump(tester, topic('delivery_fee'));

      expect(added(), [const LoadSettingsEvent()]);
    });

    // The owner's example: "the settings related to order commission all in
    // one place"
    testWidgets('Commissions: both rates and both pages of agreed ones', (
      tester,
    ) async {
      await pump(tester, topic('commissions'));

      expect(find.text(en.settingsTopicCommissions), findsOneWidget);
      expect(
        inRow('system_manager_order_percentage', find.text('10\u00A0%')),
        findsOneWidget,
      );
      expect(
        inRow('system_manager_delivery_fee_percentage', find.text('20\u00A0%')),
        findsOneWidget,
      );
      for (final (title, route) in [
        (en.restaurantCommissions, AppRoutes.restaurantCommissions),
        (en.driverCommissions, AppRoutes.driverCommissions),
      ]) {
        await tester.tap(find.text(title));
        await tester.pumpAndSettle();
        expect(routes.names.last, route);
        routes.navigator!.pop();
        await tester.pumpAndSettle();
      }
    });

    for (final (id, title, route) in [
      ('delivery_fee', en.deliveryFeeSessions, AppRoutes.deliveryFeeSessions),
      ('delivery_fee', en.rainFee, AppRoutes.rainFee),
      ('drivers', en.driverWeightLimits, AppRoutes.driverWeightLimits),
      ('distances', en.deliveryAreas, AppRoutes.deliveryAreas),
    ]) {
      testWidgets('$id leads to "$title"', (tester) async {
        await pump(tester, topic(id));

        await scrollTo(tester, find.text(title));
        // A row of its own to a screen reader, not the card with the others
        expect(tester.getSemantics(find.text(title)).hasChildren, isFalse);
        await tester.tap(find.text(title));
        await tester.pumpAndSettle();

        expect(routes.names.last, route);
      });
    }

    // The owner's ask: "no need to tell me the type of the value"
    testWidgets('says no type and no key, on a row nor in its window', (
      tester,
    ) async {
      await pump(tester, topic('delivery_fee'));

      void neither() {
        for (final text in ['Number', 'decimal', 'Type', 'Key']) {
          expect(find.textContaining(text), findsNothing, reason: text);
        }
        expect(find.textContaining('fixed_delivery_fee'), findsNothing);
      }

      neither();
      await tester.tap(find.text(en.settingFixedDeliveryFeeName));
      await tester.pumpAndSettle();
      neither();
    });

    testWidgets('a long value is written whole under its name', (tester) async {
      await pump(tester, topic('distances'));

      final token = find.text(serverSettings['app_mapbox_access_token']!.$2);
      await scrollTo(tester, token);

      expect(token, findsOneWidget);
    });

    testWidgets('in Arabic, a phone number keeps its order', (tester) async {
      await pump(tester, topic('contact'), locale: const Locale('ar'));

      expect(
        tester.widget<Text>(find.text('+213 555 12 34 56')).textDirection,
        TextDirection.ltr,
      );
    });

    // M22: the help said the commission was "deducted when calculating what
    // the driver owes the restaurant"; the driver owes the whole subtotal
    testWidgets('the commission\'s help says who owes it', (tester) async {
      await pump(tester, topic('commissions'));

      await tester.tap(find.text(en.settingSystemManagerOrderPercentageName));
      await tester.pumpAndSettle();

      final help = en.settingSystemManagerOrderPercentageHelp;
      expect(find.text(help), findsOneWidget);
      expect(help, contains('owed by the restaurant to the platform'));
      expect(help, isNot(contains('deducted')));
    });

    test('the page of the drivers\' limits names the switch that starts '
        'them', () {
      for (final language in ['en', 'fr', 'ar']) {
        final l10n = lookupAppLocalizations(Locale(language));
        expect(
          l10n.driverWeightLimitsHelp,
          contains(l10n.settingWeightLimitEnabledName),
        );
      }
    });

    test('the price per metre\'s help says the sessions come first', () {
      expect(en.settingPricePerMeterHelp, contains(en.deliveryFeeSessions));
    });

    testWidgets('a setting the app has no texts for: its key, readable, and '
        'the server\'s explanation', (tester) async {
      await pump(tester, topic('general'), state: loaded([...all, unknown]));

      await scrollTo(tester, find.text('Night Surcharge'));
      expect(find.text(en.settingsSectionOther), findsOneWidget);
      await tester.tap(find.text('Night Surcharge'));
      await tester.pumpAndSettle();
      expect(find.text('Surcharge at night'), findsOneWidget);
    });

    testWidgets('could not be read: why, and a retry', (tester) async {
      await pump(
        tester,
        topic('delivery_fee'),
        locale: const Locale('fr'),
        state: const DashboardState(
          settingsStatus: DashboardSettingsStatus.error,
          errorMessage: 'Request timeout',
        ),
      );
      added();

      expect(find.text(fr.errorNetworkTimeout), findsOneWidget);
      await tester.tap(find.text(fr.retry));
      await tester.pump();
      expect(added(), [const LoadSettingsEvent(refresh: true)]);
    });

    for (final id in settingsTopics(en, const []).map((topic) => topic.id)) {
      for (final (language, mode) in [
        ('en', ThemeMode.dark),
        ('fr', ThemeMode.light),
        ('ar', ThemeMode.light),
      ]) {
        testWidgets('$id can be read and fits a phone, $language, '
            '${mode.name}', (tester) async {
          await pump(
            tester,
            topic(id),
            locale: Locale(language),
            themeMode: mode,
          );

          // To its foot, each row built on the way
          final page = find.byType(Scrollable).first;
          for (var i = 0; i < 8; i++) {
            expectReadable(tester);
            expectWholeWords(tester);
            expect(tester.takeException(), isNull);
            await tester.drag(page, const Offset(0, -500));
            await tester.pumpAndSettle();
          }
        });
      }
    }
  });

  // The owner's ask (2026-11-22): the promotions were switched by typing "1"
  // or "0"
  group('a yes-or-no setting', () {
    const key = 'loyalty_enabled';

    testWidgets('is switched off at once', (tester) async {
      await pump(tester, topic('offers'), state: loaded(withValue(key, '1')));
      added();

      final button = inRow(key, find.byType(Switch));
      expect(tester.widget<Switch>(button).value, isTrue);
      await tester.tap(button);
      await tester.pump();

      expect(added(), [UpdateSettingEvent(id: idOf(key), value: '0')]);
    });

    testWidgets('is switched on, however "off" was written', (tester) async {
      await pump(
        tester,
        topic('offers'),
        state: loaded(withValue(key, 'false')),
      );
      added();

      await tester.tap(inRow(key, find.byType(Switch)));
      await tester.pump();

      expect(added(), [UpdateSettingEvent(id: idOf(key), value: '1')]);
    });

    testWidgets('a tap on its name explains it, and nothing is typed', (
      tester,
    ) async {
      await pump(tester, topic('offers'));

      await tester.tap(find.text(en.settingLoyaltyEnabledName));
      await tester.pumpAndSettle();

      expect(find.text(en.settingLoyaltyEnabledHelp), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.text(en.ok));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('while it is sent, it waits instead of its switch', (
      tester,
    ) async {
      await pump(
        tester,
        topic('offers'),
        settle: false,
        state: DashboardState(
          settings: all,
          settingsStatus: DashboardSettingsStatus.loaded,
          updatingSettingId: idOf(key),
          updateStatus: DashboardUpdateStatus.loading,
        ),
      );

      expect(inRow(key, find.byType(Switch)), findsNothing);
      expect(
        inRow(key, find.byType(CircularProgressIndicator)),
        findsOneWidget,
      );
    });
  });

  group('a setting with a few values', () {
    const key = 'restaurant_customer_phone';

    testWidgets('shows them on its row and sends the one tapped', (
      tester,
    ) async {
      await pump(tester, topic('orders'));
      added();

      expect(
        tester
            .widget<RadioGroup<String>>(find.byType(RadioGroup<String>))
            .groupValue,
        'always',
      );
      expect(find.byType(RadioListTile<String>), findsNWidgets(3));
      final never = find.text(en.settingRestaurantCustomerPhoneNever);
      await scrollTo(tester, never);
      await tester.tap(never);
      await tester.pump();

      expect(added(), [UpdateSettingEvent(id: idOf(key), value: 'never')]);
    });

    testWidgets('a tap on its name explains it, and nothing is typed', (
      tester,
    ) async {
      await pump(tester, topic('orders'));

      await tester.tap(find.text(en.settingRestaurantCustomerPhoneName));
      await tester.pumpAndSettle();

      expect(find.text(en.settingRestaurantCustomerPhoneHelp), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('always'), findsNothing);
    });
  });

  group('a change', () {
    Future<void> open(WidgetTester tester, String key, {Locale? locale}) async {
      final l10n = lookupAppLocalizations(locale ?? const Locale('en'));
      final name = find.text(settingName(l10n, key));
      await scrollTo(tester, name);
      await tester.tap(name);
      await tester.pumpAndSettle();
    }

    Future<void> confirm(WidgetTester tester, String typed) async {
      await tester.enterText(find.byType(TextField), typed);
      await tester.tap(find.text(en.confirm));
      await tester.pumpAndSettle();
    }

    testWidgets('one tap: the value, its unit and its explanation, then the '
        'new one is sent', (tester) async {
      await pump(tester, topic('delivery_fee'));
      added();

      await open(tester, 'fixed_delivery_fee');
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, '20');
      expect(field.decoration!.suffixText, 'DZD');
      expect(find.text(en.settingFixedDeliveryFeeHelp), findsOneWidget);
      await confirm(tester, ' 200 ');

      expect(find.byType(AlertDialog), findsNothing);
      expect(added(), [
        UpdateSettingEvent(id: idOf('fixed_delivery_fee'), value: '200'),
      ]);
    });

    for (final (id, key, typed, sent) in [
      // A French keyboard's comma, an Arabic one's digits
      ('commissions', 'system_manager_order_percentage', '12,5', '12.5'),
      ('delivery_fee', 'price_per_meter', '٠٫٠٣', '0.03'),
      ('distances', 'customer_restaurant_radius_km', '25', '25'),
      ('distances', 'map_default_longitude', '-0.6331', '-0.6331'),
      ('offers', 'loyalty_tiers', '100, 300', '[100,300]'),
      // M25: its help says to empty it to hide the address line
      ('contact', 'contact_address', '', ''),
      ('general', 'local_timezone', 'Africa/Tunis', 'Africa/Tunis'),
    ]) {
      testWidgets('$key: "$typed" is sent as "$sent"', (tester) async {
        await pump(tester, topic(id));
        added();

        await open(tester, key);
        await confirm(tester, typed);

        expect(added(), [UpdateSettingEvent(id: idOf(key), value: sent)]);
      });
    }

    for (final (id, key, typed, why) in [
      ('delivery_fee', 'fixed_delivery_fee', '', en.enterNumber),
      ('delivery_fee', 'fixed_delivery_fee', 'abc', en.enterNumber),
      ('distances', 'customer_restaurant_radius_km', '', en.enterNumber),
      ('offers', 'loyalty_tiers', '100, x', en.enterPointAmounts),
    ]) {
      testWidgets('$key: "$typed" is not sent, and says why', (tester) async {
        await pump(tester, topic(id));
        added();

        await open(tester, key);
        await confirm(tester, typed);

        expect(find.text(why), findsOneWidget);
        verifyNever(() => dashboard.add(any()));
      });
    }

    testWidgets('in Arabic, the number stands away from its unit', (
      tester,
    ) async {
      const locale = Locale('ar');
      await pump(tester, topic('delivery_fee'), locale: locale);

      await open(tester, 'fixed_delivery_fee', locale: locale);

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.textDirection, TextDirection.ltr);
      expect(field.textAlign, TextAlign.right);
    });

    testWidgets('while it is sent, the setting waits', (tester) async {
      await pump(
        tester,
        topic('delivery_fee'),
        state: DashboardState(
          settings: all,
          settingsStatus: DashboardSettingsStatus.loaded,
          updateStatus: DashboardUpdateStatus.loading,
          updatingSettingId: idOf('fixed_delivery_fee'),
        ),
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.text(en.settingFixedDeliveryFeeName));
      await tester.pump();
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('saved: said once, and followed by this app at once', (
      tester,
    ) async {
      await pump(tester, topic('delivery_fee'));

      states.add(
        DashboardState(
          settings: all,
          settingsStatus: DashboardSettingsStatus.loaded,
          updateStatus: DashboardUpdateStatus.success,
          updatedSettingId: 1,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(en.settingUpdatedSuccessfully), findsOneWidget);
      expect(publicSettings.refreshes, 1);
    });

    testWidgets('refused: the server\'s reason', (tester) async {
      await pump(tester, topic('delivery_fee'));

      states.add(
        DashboardState(
          settings: all,
          settingsStatus: DashboardSettingsStatus.loaded,
          updateStatus: DashboardUpdateStatus.error,
          updateErrorMessage: 'Value must be a valid number for type: decimal',
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Value must be a valid number for type: decimal'),
        findsOneWidget,
      );
    });

    for (final (locale, mode) in const [
      (Locale('en'), ThemeMode.dark),
      (Locale('fr'), ThemeMode.light),
      (Locale('ar'), ThemeMode.light),
    ]) {
      testWidgets('its window can be read and fits a phone, '
          '${locale.languageCode}, ${mode.name}', (tester) async {
        await pump(
          tester,
          topic('drivers'),
          locale: locale,
          themeMode: mode,
        );

        await open(tester, 'no_driver_alert_minutes', locale: locale);
        expectReadable(tester);
        expectWholeWords(tester);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
