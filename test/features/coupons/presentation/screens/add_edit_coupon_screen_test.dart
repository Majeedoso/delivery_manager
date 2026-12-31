import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:clock/clock.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/utils/app_navigator.dart';
import 'package:delivery_manager/features/coupons/data/models/coupon_model.dart';
import 'package:delivery_manager/features/coupons/data/models/delivery_zone_model.dart';
import 'package:delivery_manager/features/coupons/domain/entities/coupon.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_bloc.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_event.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_state.dart';
import 'package:delivery_manager/features/coupons/presentation/screens/add_edit_coupon_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/api_json.dart';
import '../../../../helpers/fakes.dart';
import '../../../../helpers/fixtures.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';
import '../../../../helpers/routes.dart';

/// A coupon's form, new or to change: its code and discount, for which
/// restaurant and zones, from when to when, how often and from what order; or
/// several codes at once for a campaign, made up by the server or typed.
void main() {
  late MockCouponsBloc coupons;
  late StreamController<CouponsState> states;
  late RouteLog routes;
  final fr = lookupAppLocalizations(const Locale('fr'));

  final rentree = CouponModel.fromJson(
    couponJson(
      zones: [
        {'id': 3, 'name': 'Bab Ezzouar'},
      ],
    ),
  );
  // Everything a coupon can hold: a customer, a campaign, its conditions
  final forAmina = CouponModel.fromJson(
    couponJson(
      code: 'AMINA10',
      discountTarget: 'final_total',
      maxDishes: 2,
      maxOrderValue: 4000,
      isFirstOrderOnly: true,
      isStackable: true,
      campaign: {'id': 8, 'name': 'Ramadan'},
      customer: {'id': 52, 'name': 'Amina Saidi', 'phone': '0555000111'},
    ),
  );
  const longShop = 'Supérette Le Phare du Port d\'Alger et de la Pêcherie';
  final babEzzouar = DeliveryZoneModel.fromJson(couponZoneJson());
  final hydra = DeliveryZoneModel.fromJson(
    couponZoneJson(id: 5, name: 'Hydra', description: null),
  );
  final ready = CouponsState(
    deliveryZones: [babEzzouar, hydra],
    restaurants: [
      managerRestaurantJson(),
      managerRestaurantJson(id: 9, name: 'Tacos Hydra'),
    ],
  );

  setUpAll(registerFallbacks);

  setUp(() {
    coupons = MockCouponsBloc();
    states = StreamController<CouponsState>.broadcast();
    addTearDown(states.close);
    routes = RouteLog();
  });

  /// Tests run on the fixed day: a new coupon starts today.
  void testForm(String description, Future<void> Function(WidgetTester) body) =>
      testWidgets(
        description,
        (tester) => withClock(Clock.fixed(testNow), () => body(tester)),
      );

  /// Opens the form as the coupons list does; its result is what it pops.
  Future<Future<bool?>> open(
    WidgetTester tester, {
    Coupon? coupon,
    String discountTarget = 'subtotal',
    int? campaignId,
    String? campaignName,
    bool several = false,
    CouponsState? state,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) {
    whenListen(coupons, states.stream, initialState: state ?? ready);
    return pumpOpener<bool>(
      tester,
      (context) => Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => BlocProvider<CouponsBloc>.value(
            value: coupons,
            child: AddEditCouponScreen(
              coupon: coupon,
              discountTarget: discountTarget,
              campaignId: campaignId,
              campaignName: campaignName,
              several: several,
            ),
          ),
        ),
      ),
      locale: locale,
      themeMode: themeMode,
      routes: routes,
    );
  }

  /// The events the form added, oldest first (each read once).
  List<CouponsEvent> added() =>
      verify(() => coupons.add(captureAny())).captured.cast<CouponsEvent>();

  Finder field(String hint) => find.widgetWithText(TextFormField, hint);

  Future<void> pick(WidgetTester tester, String shown, String choice) async {
    await scrollTo(tester, find.text(shown));
    await tester.tap(find.text(shown));
    await tester.pumpAndSettle();
    await tester.tap(find.text(choice).last);
    await tester.pumpAndSettle();
  }

  /// The app bar's back arrow (pageBack looks for its English tooltip).
  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester, String button) async {
    await tester.tap(find.text(button));
    await tester.pumpAndSettle();
  }

  testForm('asks for the zones and the restaurants it offers', (tester) async {
    await open(tester);

    expect(added(), [
      const LoadDeliveryZonesEvent(),
      const LoadRestaurantsEvent(),
    ]);
  });

  group('a new coupon', () {
    testForm('is not sent without a code and a discount', (tester) async {
      await open(tester);
      added();

      await save(tester, 'Create');
      expect(find.text('Please enter a coupon code'), findsOneWidget);
      expect(find.text('Required'), findsOneWidget);

      await tester.enterText(field('e.g. SUMMER20'), 'AB');
      await tester.enterText(field('Value'), '150');
      await save(tester, 'Create');
      expect(find.text('Code must be at least 3 characters'), findsOneWidget);
      expect(find.text('Max 100%'), findsOneWidget);

      verifyNever(() => coupons.add(any()));
    });

    testForm('is sent with what was filled in', (tester) async {
      await open(tester);
      added();

      await tester.enterText(field('e.g. SUMMER20'), 'nuit20');
      await tester.enterText(field('Value'), '300');
      await pick(tester, 'Percentage', 'Fixed Amount');
      await pick(tester, 'Draft', 'Active');
      await pick(tester, 'All Restaurants & Stores (Global)', 'Tacos Hydra');
      await scrollTo(tester, find.text('Hydra'));
      await tester.tap(find.text('Hydra'));
      await tester.pump();
      await tester.enterText(field('Total uses'), '200');
      await tester.enterText(field('Per customer'), '1');
      await tester.enterText(field('Min order (DZD)'), '1000');
      await tester.enterText(field('Max discount (DZD)'), '300');
      await tester.enterText(
        field('Internal note about this coupon...'),
        '  Late evenings  ',
      );
      await save(tester, 'Create');

      expect(added(), [
        CreateCouponEvent(
          code: 'NUIT20',
          type: 'fixed_amount',
          value: 300,
          status: 'active',
          startDate: testNow,
          endDate: testNow.add(const Duration(days: 30)),
          restaurantId: 9,
          maxUsesTotal: 200,
          maxUsesPerCustomer: 1,
          minOrderValue: 1000,
          maxDiscountAmount: 300,
          description: 'Late evenings',
          deliveryZoneIds: const [5],
        ),
      ]);
    });

    testForm('its order conditions, on every kind: the most dishes and the '
        'largest order', (tester) async {
      await open(tester, discountTarget: 'final_total');
      added();

      await tester.enterText(field('Max dishes in the order'), '1');
      await tester.enterText(field('Max order (DZD)'), '3000');
      await tester.enterText(field('e.g. SUMMER20'), 'unplat');
      await tester.enterText(field('Value'), '20');
      await save(tester, 'Create');

      expect(added(), [
        CreateCouponEvent(
          code: 'UNPLAT',
          type: 'percentage',
          value: 20,
          status: 'draft',
          startDate: testNow,
          endDate: testNow.add(const Duration(days: 30)),
          discountTarget: 'final_total',
          deliveryZoneIds: const [],
          maxDishes: 1,
          maxOrderValue: 3000,
        ),
      ]);
    });

    testForm('a largest order below the smallest is not sent', (tester) async {
      await open(tester);
      added();

      await tester.enterText(field('e.g. SUMMER20'), 'midi15');
      await tester.enterText(field('Value'), '15');
      await tester.enterText(field('Min order (DZD)'), '2000');
      await tester.enterText(field('Max order (DZD)'), '1500');
      await save(tester, 'Create');

      await scrollTo(tester, find.text('Must be at least the min order'));
      verifyNever(() => coupons.add(any()));
    });

    testForm('its rules: beside another coupon, on a first order only, for '
        'one customer, in a campaign', (tester) async {
      await open(tester);
      added();

      await scrollTo(tester, find.text('Can be combined'));
      await tester.tap(find.text('Can be combined'));
      await scrollTo(tester, find.text('First order only'));
      await tester.tap(find.text('First order only'));
      await tester.pump();
      await scrollTo(tester, find.text('Choose a customer'));
      await tester.tap(find.text('Choose a customer'));
      await tester.pumpAndSettle();
      expect(routes.names.last, AppRoutes.customerPicker);
      navigatorKey.currentState!.pop((
        id: 52,
        name: 'Amina Saidi',
        phone: '0555000111',
      ));
      await tester.pumpAndSettle();
      expect(find.text('Amina Saidi'), findsOneWidget);
      // Any campaign, the oldest too: the picker searches them all
      await scrollTo(tester, find.text('Choose a campaign'));
      await tester.tap(find.text('Choose a campaign'));
      await tester.pumpAndSettle();
      expect(routes.names.last, AppRoutes.campaignPicker);
      navigatorKey.currentState!.pop((id: 8, name: 'Ramadan'));
      await tester.pumpAndSettle();
      expect(find.text('Ramadan'), findsOneWidget);
      await tester.enterText(field('e.g. SUMMER20'), 'bienvenue');
      await tester.enterText(field('Value'), '10');
      await save(tester, 'Create');

      expect(added(), [
        CreateCouponEvent(
          code: 'BIENVENUE',
          type: 'percentage',
          value: 10,
          status: 'draft',
          startDate: testNow,
          endDate: testNow.add(const Duration(days: 30)),
          deliveryZoneIds: const [],
          isStackable: true,
          isFirstOrderOnly: true,
          customerId: 52,
          campaignId: 8,
        ),
      ]);
    });

    // On a phone the keyboard came back on the last field typed in, the form
    // scrolled up to it and the campaign just chosen was out of sight
    testForm('a choice made in a picker leaves the keyboard closed', (
      tester,
    ) async {
      await open(tester);
      bool typing() => tester.testTextInput.isVisible;

      for (final (choose, picked) in <(String, Object)>[
        ('Choose a customer', (id: 52, name: 'Amina Saidi', phone: '0555000111')),
        ('Choose a campaign', (id: 8, name: 'Ramadan')),
      ]) {
        await tester.enterText(field('Max order (DZD)'), '3000');
        // The form's scroll to the caret, before the one to the button
        await tester.pumpAndSettle();
        expect(typing(), isTrue);
        await scrollTo(tester, find.text(choose));
        await tester.tap(find.text(choose));
        await tester.pumpAndSettle();
        navigatorKey.currentState!.pop(picked);
        await tester.pumpAndSettle();

        expect(typing(), isFalse, reason: 'back from "$choose"');
      }
    });

    testForm('a new code of a campaign is in it', (tester) async {
      await open(tester, campaignId: 8, campaignName: 'Ramadan');
      added();

      await scrollTo(tester, find.text('Ramadan'));
      await tester.enterText(field('e.g. SUMMER20'), 'fb10');
      await tester.enterText(field('Value'), '10');
      await save(tester, 'Create');

      expect((added().single as CreateCouponEvent).campaignId, 8);
    });

    testForm('of the page\'s kind: what the discount applies to', (
      tester,
    ) async {
      await open(tester, discountTarget: 'delivery_fee');
      expect(find.text('Delivery Fee'), findsOneWidget);
    });

    // M17: "Final Total (Global)" was English in every language
    testForm('a global coupon, in the manager\'s language', (tester) async {
      await open(
        tester,
        discountTarget: 'final_total',
        locale: const Locale('fr'),
      );

      expect(find.text(fr.finalTotalGlobal), findsOneWidget);
      expect(find.text('Final Total (Global)'), findsNothing);
    });
  });

  // The owner's ask, 2026-12-30: not one by one
  group('several codes for a campaign', () {
    Future<Future<bool?>> openSeveral(
      WidgetTester tester, {
      String discountTarget = 'subtotal',
      Locale locale = const Locale('en'),
      ThemeMode themeMode = ThemeMode.light,
    }) => open(
      tester,
      discountTarget: discountTarget,
      campaignId: 8,
      campaignName: 'Ramadan',
      several: true,
      locale: locale,
      themeMode: themeMode,
    );

    final count = find.byKey(const ValueKey('coupon.count'));
    final prefix = find.byKey(const ValueKey('coupon.prefix'));
    final typed = find.byKey(const ValueKey('coupon.codes'));

    /// The uses of each code, as the form holds them.
    String uses(WidgetTester tester) => tester
        .widget<TextFormField>(
          find.widgetWithText(TextFormField, 'Uses of each code'),
        )
        .controller!
        .text;

    String? errorOf(WidgetTester tester, Finder field) =>
        tester.state<FormFieldState<String>>(field).errorText;

    /// Answers the question asked before they are made.
    Future<void> answer(WidgetTester tester, String button) async {
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(button),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> typeMyself(WidgetTester tester) async {
      await tester.tap(find.text('Type the codes myself'));
      await tester.pumpAndSettle();
    }

    testForm('made up: how many and their start, asked once, then sent; each '
        'works once', (tester) async {
      await openSeveral(tester);
      added();
      expect(find.widgetWithText(AppBar, 'Several codes'), findsOneWidget);

      await tester.enterText(count, '50');
      await tester.enterText(prefix, 'hanya');
      await tester.enterText(field('Value'), '10');
      await save(tester, 'Create');

      expect(find.text('Create 50 codes?'), findsOneWidget);
      expect(
        find.text(
          '10% · Order Subtotal\n'
          'Uses of each code: 1\n'
          'Sep 30, 2026 – Oct 30, 2026',
        ),
        findsOneWidget,
      );
      await answer(tester, 'Cancel');
      verifyNever(() => coupons.add(any()));

      await save(tester, 'Create');
      await answer(tester, 'Create');
      expect(added(), [
        CreateCouponEvent(
          count: 50,
          prefix: 'HANYA',
          type: 'percentage',
          value: 10,
          status: 'active',
          startDate: testNow,
          endDate: testNow.add(const Duration(days: 30)),
          deliveryZoneIds: const [],
          maxUsesTotal: 1,
          campaignId: 8,
        ),
      ]);
    });

    testForm('typed: one per line, as many uses as wanted', (tester) async {
      await openSeveral(tester, discountTarget: 'delivery_fee');
      added();

      await typeMyself(tester);
      expect(count, findsNothing);
      expect(prefix, findsNothing);
      // Commas too, an Arabic keyboard's among them, and blank lines
      await tester.enterText(typed, 'fb10\n INSTA10, flyer10،radio10\n\n');
      await tester.enterText(field('Value'), '200');
      await pick(tester, 'Percentage', 'Fixed Amount');
      await save(tester, 'Create');

      expect(find.text('Create 4 codes?'), findsOneWidget);
      expect(
        find.text(
          '200 DZD · Delivery Fee\n'
          'Uses of each code: no limit\n'
          'Sep 30, 2026 – Oct 30, 2026',
        ),
        findsOneWidget,
      );
      await answer(tester, 'Create');
      expect(added(), [
        CreateCouponEvent(
          codes: const ['FB10', 'INSTA10', 'FLYER10', 'RADIO10'],
          type: 'fixed_amount',
          value: 200,
          status: 'active',
          startDate: testNow,
          endDate: testNow.add(const Duration(days: 30)),
          discountTarget: 'delivery_fee',
          deliveryZoneIds: const [],
          campaignId: 8,
        ),
      ]);
    });

    testForm('the uses follow the choice, and can be changed', (tester) async {
      await openSeveral(tester);
      added();
      expect(uses(tester), '1');

      await typeMyself(tester);
      expect(uses(tester), isEmpty);
      await typeMyself(tester);
      expect(uses(tester), '1');

      await tester.enterText(count, '20');
      await tester.enterText(field('Value'), '10');
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Uses of each code'),
        '3',
      );
      await save(tester, 'Create');
      expect(find.textContaining('Uses of each code: 3'), findsOneWidget);
      await answer(tester, 'Create');

      final sent = added().single as CreateCouponEvent;
      expect((sent.count, sent.prefix, sent.maxUsesTotal), (20, null, 3));
    });

    testForm('they are alike: the restaurant, the zones and the rules are '
        'theirs too', (tester) async {
      await openSeveral(tester);
      added();

      await tester.enterText(count, '20');
      await tester.enterText(field('Value'), '10');
      await pick(tester, 'All Restaurants & Stores (Global)', 'Tacos Hydra');
      await scrollTo(tester, find.text('Hydra'));
      await tester.tap(find.text('Hydra'));
      await tester.pump();
      await tester.enterText(field('Per customer'), '1');
      await tester.enterText(field('Min order (DZD)'), '1000');
      await scrollTo(tester, find.text('First order only'));
      await tester.tap(find.text('First order only'));
      await tester.enterText(
        field('Internal note about this coupon...'),
        'For the fair',
      );
      await save(tester, 'Create');
      await answer(tester, 'Create');

      expect(added(), [
        CreateCouponEvent(
          count: 20,
          type: 'percentage',
          value: 10,
          status: 'active',
          startDate: testNow,
          endDate: testNow.add(const Duration(days: 30)),
          restaurantId: 9,
          maxUsesTotal: 1,
          maxUsesPerCustomer: 1,
          minOrderValue: 1000,
          description: 'For the fair',
          deliveryZoneIds: const [5],
          isFirstOrderOnly: true,
          campaignId: 8,
        ),
      ]);
    });

    testForm('no status, no customer and no campaign to choose', (
      tester,
    ) async {
      await openSeveral(tester);

      expect(find.text('Draft'), findsNothing);
      expect(find.text('e.g. SUMMER20'), findsNothing);
      expect(find.text('Choose a customer'), findsNothing);
      expect(find.text('Ramadan'), findsNothing);
      expect(find.text('First order only'), findsOneWidget);
    });

    for (final wrong in ['', '0', '501']) {
      testForm('"$wrong" is not how many', (tester) async {
        await openSeveral(tester);
        added();

        await tester.enterText(count, wrong);
        await tester.enterText(field('Value'), '10');
        await save(tester, 'Create');

        expect(errorOf(tester, count), 'From 1 to 500');
        verifyNever(() => coupons.add(any()));
      });
    }

    testForm('the start takes letters and digits only, 10 at most', (
      tester,
    ) async {
      await openSeveral(tester);
      added();

      await tester.enterText(prefix, 'été-2026 promo spéciale');
      await tester.enterText(count, '500');
      await tester.enterText(field('Value'), '10');
      await save(tester, 'Create');
      await answer(tester, 'Create');

      expect((added().single as CreateCouponEvent).prefix, 'T2026PROMO');
    });

    for (final (what, text, said) in [
      ('none', ' \n', 'Please enter a coupon code'),
      (
        'a wrong one',
        'FB10\nAB\nÉTÉ2026\nINSTA-10',
        '3 to 50 letters or digits, nothing else: AB, ÉTÉ2026, INSTA-10',
      ),
      (
        'one too long',
        'FB10\n${'A' * 51}',
        '3 to 50 letters or digits, nothing else: ${'A' * 51}',
      ),
      (
        'one typed twice',
        'FB10\nINSTA10\nfb10\nFB10',
        'Typed more than once: FB10',
      ),
      (
        'more than 500',
        [for (var i = 0; i < 501; i++) 'CODE$i'].join('\n'),
        'At most 500 codes at a time',
      ),
    ]) {
      testForm('typed, $what: it is said', (tester) async {
        await openSeveral(tester);
        added();

        await typeMyself(tester);
        await tester.enterText(typed, text);
        await tester.enterText(field('Value'), '10');
        await save(tester, 'Create');

        expect(errorOf(tester, typed), said);
        expect(find.byType(AlertDialog), findsNothing);
        verifyNever(() => coupons.add(any()));
      });
    }

    // Each in the language the server answers in
    for (final (language, said) in [
      ('en', 'These codes already exist: FB10, FLYER10'),
      ('fr', 'Ces codes existent déjà : FB10, FLYER10'),
      ('ar', 'هذه الرموز موجودة من قبل: FB10, FLYER10'),
    ]) {
      testForm('codes already taken are named in $language, and what was typed '
          'stays', (tester) async {
        final l10n = lookupAppLocalizations(Locale(language));
        await openSeveral(tester, locale: Locale(language));
        await tester.tap(find.text(l10n.typeCodesMyself));
        await tester.pumpAndSettle();
        await tester.enterText(typed, 'FB10\nINSTA10\nFLYER10');

        states.add(
          ready.copyWith(
            operationStatus: CouponOperationStatus.failure,
            operationMessage: said,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(said), findsOneWidget);
        expect(find.text('FB10\nINSTA10\nFLYER10'), findsOneWidget);
      });
    }

    testForm('left with codes typed: asks first', (tester) async {
      await openSeveral(tester);
      await typeMyself(tester);
      await tester.enterText(typed, 'FB10');
      await tester.pump();

      await back(tester);

      expect(find.text('Discard Changes?'), findsOneWidget);
    });

    for (final (language, themeMode) in const [
      ('fr', ThemeMode.light),
      ('ar', ThemeMode.light),
      ('ar', ThemeMode.dark),
    ]) {
      testForm('fits a phone in $language and can be read in ${themeMode.name} '
          'mode, its question too', (tester) async {
        final l10n = lookupAppLocalizations(Locale(language));
        await openSeveral(
          tester,
          discountTarget: 'final_total',
          locale: Locale(language),
          themeMode: themeMode,
        );
        void check() {
          expect(tester.takeException(), isNull);
          expectReadable(tester);
        }

        check();
        await save(tester, l10n.create);
        check();
        await tester.tap(find.text(l10n.typeCodesMyself));
        await tester.pumpAndSettle();
        await tester.enterText(typed, 'AB\n${'RAMADAN2026' * 5}');
        await tester.enterText(field(l10n.value), '15');
        await save(tester, l10n.create);
        check();

        await tester.enterText(typed, 'RAMADAN2026FACEBOOK\nRAMADAN2026INSTA');
        await save(tester, l10n.create);
        expect(find.text(l10n.createCodesQuestion(2)), findsOneWidget);
        check();
        await answer(tester, l10n.cancel);

        await scrollTo(tester, find.text(l10n.firstOrderOnly));
        check();
      });
    }
  });

  group('a coupon to change', () {
    testForm('shows what it is, and sends what was changed', (tester) async {
      await open(tester, coupon: rentree);
      added();

      expect(find.text('Edit Coupon'), findsOneWidget);
      expect(find.text('RENTREE10'), findsOneWidget);
      expect(find.text('Pizzeria Le Phare'), findsOneWidget);
      expect(find.text('1 zone selected'), findsOneWidget);

      await tester.enterText(field('Value'), '15');
      await pick(tester, 'Active', 'Disabled');
      await save(tester, 'Update');

      expect(added(), [
        UpdateCouponEvent(
          id: 31,
          code: 'RENTREE10',
          type: 'percentage',
          value: 15,
          status: 'disabled',
          startDate: DateTime.utc(2026, 9, 25),
          endDate: DateTime.utc(2026, 10, 31),
          restaurantId: 4,
          discountTarget: 'subtotal',
          maxUsesTotal: 100,
          maxUsesPerCustomer: 1,
          minOrderValue: 1500,
          maxDiscountAmount: 500,
          description: 'The first orders of the school year',
          deliveryZoneIds: const [3],
          isStackable: false,
          isFirstOrderOnly: false,
        ),
      ]);
    });

    testForm('keeps its customer, its campaign and its conditions; "Every '
        'customer" opens it to all', (tester) async {
      await open(tester, coupon: forAmina);
      added();

      await scrollTo(tester, find.text('Amina Saidi'));
      expect(find.text('Ramadan'), findsOneWidget);
      await save(tester, 'Update');
      final kept = added().single as UpdateCouponEvent;
      expect(
        (
          kept.customerId,
          kept.campaignId,
          kept.maxDishes,
          kept.maxOrderValue,
          kept.isStackable,
          kept.isFirstOrderOnly,
        ),
        (52, 8, 2, 4000, true, true),
      );

      await scrollTo(tester, find.text('Every customer'));
      await tester.tap(find.text('Every customer'));
      await tester.pump();
      await scrollTo(tester, find.text('No campaign'));
      await tester.tap(find.text('No campaign'));
      await tester.pump();
      expect(find.text('Choose a campaign'), findsOneWidget);
      await save(tester, 'Update');
      final freed = added().single as UpdateCouponEvent;
      expect((freed.customerId, freed.campaignId), (null, null));
    });

    // The account is gone: the id is still the coupon's, never dropped
    testForm('for a customer whose account is gone, still for them', (
      tester,
    ) async {
      await open(tester, coupon: CouponModel.fromJson(couponJson(customerId: 52)));
      added();

      await scrollTo(tester, find.text('#52'));
      await save(tester, 'Update');

      expect((added().single as UpdateCouponEvent).customerId, 52);
    });

    testForm('one dish only reads as at most 1 dish', (tester) async {
      await open(
        tester,
        coupon: CouponModel.fromJson(couponJson(isSingleDish: true)),
      );
      added();

      await scrollTo(tester, field('Max dishes in the order'));
      expect(
        find.descendant(
          of: field('Max dishes in the order'),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
      await save(tester, 'Update');

      expect((added().single as UpdateCouponEvent).maxDishes, 1);
    });

    // It started before today: the calendar refused to open on it
    testForm('one that has started keeps its start in the calendar', (
      tester,
    ) async {
      await open(tester, coupon: rentree);

      await tester.tap(find.text('Sep 25, 2026'));
      await tester.pumpAndSettle();

      expect(find.byType(DatePickerDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testForm('its zones: picked and unpicked, counted in the manager\'s '
        'language', (tester) async {
      await open(tester, coupon: rentree, locale: const Locale('fr'));

      expect(find.text('1 zone sélectionnée'), findsOneWidget);
      await scrollTo(tester, find.text('Hydra'));
      await tester.tap(find.text('Hydra'));
      await tester.pump();
      expect(find.text('2 zones sélectionnées'), findsOneWidget);
      expect(find.textContaining('selected'), findsNothing);
    });
  });

  group('saving', () {
    testForm('saved, the form closes and says so to the list', (tester) async {
      final result = await open(tester, coupon: rentree);

      states.add(
        ready.copyWith(operationStatus: CouponOperationStatus.success),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AddEditCouponScreen), findsNothing);
      expect(await result, isTrue);
    });

    // After the save the list reloads, and its first state still carries
    // success: the closed form's listener must not run again and pop the list
    // too (it did, landing the manager two screens back on the coupons home).
    testForm('saving does not pop the list when it reloads', (tester) async {
      whenListen(coupons, states.stream, initialState: ready);
      // The real stack: the coupons home, its restaurant-coupons list, the form.
      await pumpPage(tester, const Scaffold(body: Text('home')), routes: routes);
      navigatorKey.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('list')),
        ),
      );
      await tester.pumpAndSettle();
      navigatorKey.currentState!.push(
        MaterialPageRoute<bool>(
          builder: (_) => BlocProvider<CouponsBloc>.value(
            value: coupons,
            child: const AddEditCouponScreen(discountTarget: 'subtotal'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AddEditCouponScreen), findsOneWidget);

      states.add(
        ready.copyWith(operationStatus: CouponOperationStatus.success),
      );
      states.add(
        ready.copyWith(
          operationStatus: CouponOperationStatus.success,
          isLoading: true,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AddEditCouponScreen), findsNothing); // the form closed
      expect(find.text('list'), findsOneWidget); // the list stayed
    });

    testForm('while it is sent, the button waits', (tester) async {
      await open(tester, coupon: rentree);

      states.add(
        ready.copyWith(operationStatus: CouponOperationStatus.loading),
      );
      await tester.pump();
      await tester.pump();

      expect(find.text('Update'), findsNothing);
      expect(
        tester
            .widget<TextButton>(
              find.ancestor(
                of: find.byType(CircularProgressIndicator),
                matching: find.byType(TextButton),
              ),
            )
            .onPressed,
        isNull,
      );
    });

    testForm('a refusal says the server\'s reason, and stays', (tester) async {
      await open(tester, coupon: rentree);

      states.add(
        ready.copyWith(
          operationStatus: CouponOperationStatus.failure,
          operationMessage: 'One or more selected zones are not available.',
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('One or more selected zones are not available.'),
        findsOneWidget,
      );
      expect(find.byType(AddEditCouponScreen), findsOneWidget);
    });

    // M19: the network's failures were said in English
    testForm('a failed one is said in the manager\'s language', (tester) async {
      await open(tester, coupon: rentree, locale: const Locale('fr'));

      states.add(
        ready.copyWith(
          operationStatus: CouponOperationStatus.failure,
          operationMessage: 'Network connection error',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(fr.errorConnectionError), findsOneWidget);
    });
  });

  group('leaving with changes', () {
    testForm('asks first: staying keeps them, discarding leaves', (
      tester,
    ) async {
      await open(tester);
      await tester.enterText(field('e.g. SUMMER20'), 'NUIT20');
      await tester.pump();

      await back(tester);
      expect(find.text('Discard Changes?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(AddEditCouponScreen), findsOneWidget);

      await back(tester);
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.byType(AddEditCouponScreen), findsNothing);
    });

    testForm('in French, the two answers are told apart', (tester) async {
      await open(tester, locale: const Locale('fr'));
      await tester.enterText(field(fr.couponCodeHint), 'NUIT20');
      await tester.pump();

      await back(tester);

      final answers = tester
          .widgetList<TextButton>(
            find.descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(TextButton),
            ),
          )
          .map((b) => ((b.child as Text).data))
          .toList();
      expect(answers, hasLength(2));
      expect(
        answers.toSet(),
        hasLength(2),
        reason: 'both read "Annuler": staying and losing the changes',
      );
    });

    testForm('without changes, it just leaves', (tester) async {
      await open(tester, coupon: rentree);

      await back(tester);

      expect(find.byType(AddEditCouponScreen), findsNothing);
    });
  });

  group('the zones and the restaurants', () {
    // M16: the zones page found no bloc (an error page); now it has its own,
    // and back from it the form asks for the zones again
    testForm('"Manage zones" opens the zones page; back, the zones are '
        'asked for again', (tester) async {
      await open(tester);
      added();

      await scrollTo(tester, find.byTooltip('Manage Zones'));
      await tester.tap(find.byTooltip('Manage Zones'));
      await tester.pumpAndSettle();
      expect(routes.names.last, AppRoutes.deliveryZones);

      navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
      expect(added(), [const LoadDeliveryZonesEvent()]);
    });

    testForm('no zone yet: a way to make them', (tester) async {
      await open(tester, state: CouponsState(restaurants: ready.restaurants));
      added();

      await scrollTo(tester, find.text('Manage Zones'));
      await tester.tap(find.text('Manage Zones'));
      await tester.pumpAndSettle();

      expect(routes.names.last, AppRoutes.deliveryZones);
    });

    testForm('could not be read: why, in the manager\'s language, and a '
        'retry for each', (tester) async {
      await open(
        tester,
        locale: const Locale('fr'),
        state: const CouponsState(
          zonesErrorMessage: 'Network connection error',
          restaurantsErrorMessage: 'Request timeout',
        ),
      );
      added();

      Finder retryBeside(String said) => find.descendant(
        of: find
            .ancestor(of: find.text(said), matching: find.byType(Row))
            .first,
        matching: find.text(fr.retry),
      );

      await scrollTo(tester, find.text(fr.errorNetworkTimeout));
      await tester.tap(retryBeside(fr.errorNetworkTimeout));
      await tester.pump();
      expect(added(), [const LoadRestaurantsEvent(refresh: true)]);

      await scrollTo(tester, find.text(fr.errorConnectionError));
      await tester.tap(retryBeside(fr.errorConnectionError));
      await tester.pump();
      expect(added(), [const LoadDeliveryZonesEvent()]);
      expect(find.text('Network connection error'), findsNothing);
    });

    testForm('no restaurant: the coupon will be for all', (tester) async {
      await open(tester, state: CouponsState(deliveryZones: [babEzzouar]));

      await scrollTo(
        tester,
        find.text(
          'No restaurants or stores available. This coupon will be global.',
        ),
      );
    });

    // One list (the owner's word, 2026-12-24): the word tells a shop
    for (final (which, listed) in [
      (
        'among the restaurants',
        managerRestaurantJson(
          id: 9,
          name: longShop,
          storeType: 'store',
        ),
      ),
      ('that is not in the list', managerRestaurantJson()),
    ]) {
      testForm('a coupon\'s shop $which says Store, a long name fitting the '
          'phone', (tester) async {
        await open(
          tester,
          coupon: CouponModel.fromJson(
            couponJson(
              restaurant: {'id': 9, 'name': longShop, 'store_type': 'store'},
            ),
          ),
          state: CouponsState(
            deliveryZones: [babEzzouar],
            restaurants: [listed],
          ),
          locale: const Locale('fr'),
        );

        await scrollTo(tester, find.text(fr.storeNamed(longShop)));
        expect(tester.takeException(), isNull);
      });
    }

    testForm('a coupon\'s restaurant that is not in the list keeps its '
        'name', (tester) async {
      await open(
        tester,
        coupon: rentree,
        state: CouponsState(
          deliveryZones: [babEzzouar],
          restaurants: [managerRestaurantJson(id: 9, name: 'Tacos Hydra')],
        ),
      );

      await scrollTo(tester, find.text('Pizzeria Le Phare'));
    });
  });

  group('can be read', () {
    testForm('in dark mode', (tester) async {
      await open(tester, coupon: forAmina, themeMode: ThemeMode.dark);
      expectReadable(tester);

      await scrollTo(tester, find.text('Hydra'));
      expectReadable(tester);
      await scrollTo(tester, find.text('Amina Saidi'));
      expectReadable(tester);
      await scrollTo(tester, find.text('The first orders of the school year'));
      expectReadable(tester);
    });

    testForm('in light mode', (tester) async {
      await open(tester, coupon: rentree);
      expectReadable(tester);
    });
  });

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testForm('fits a phone in ${locale.languageCode}', (tester) async {
      await open(tester, coupon: forAmina, locale: locale);
      expect(tester.takeException(), isNull);

      await scrollTo(tester, find.text('Amina Saidi'));
      expect(tester.takeException(), isNull);

      await scrollTo(tester, find.text('The first orders of the school year'));
      expect(tester.takeException(), isNull);
    });
  }
}
