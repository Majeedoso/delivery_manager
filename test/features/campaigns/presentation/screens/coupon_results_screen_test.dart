import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/utils/app_navigator.dart';
import 'package:delivery_manager/features/campaigns/data/models/campaign_model.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_bloc.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_event.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_state.dart';
import 'package:delivery_manager/features/campaigns/presentation/screens/coupon_results_screen.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_bloc.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_state.dart';
import 'package:delivery_manager/features/coupons/presentation/screens/add_edit_coupon_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/api_json.dart';
import '../../../../helpers/fakes.dart';
import '../../../../helpers/locator.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';
import '../../../../helpers/routes.dart';

/// What one code brought (the owner's ask, 2026-12-09), opened from its
/// campaign's page or its coupon card: the code, its campaign, the same
/// numbers as a campaign's; changed in the coupon form, its orders a tap
/// away.
void main() {
  late MockCampaignsBloc campaigns;
  late StreamController<CampaignsState> states;
  final en = lookupAppLocalizations(const Locale('en'));

  CampaignsState shown(Map<String, dynamic> json) => CampaignsState(
    detailsStatus: CampaignsStatus.loaded,
    couponResults: CouponResultsModel.fromJson(
      json['data'] as Map<String, dynamic>,
    ),
  );

  final fb10 = shown(
    couponResultsJson(
      coupon: couponJson(code: 'FB10', campaign: {'id': 8, 'name': 'Ramadan'}),
    ),
  );

  setUpAll(registerFallbacks);

  setUp(() {
    campaigns = MockCampaignsBloc();
    states = StreamController<CampaignsState>.broadcast();
  });

  tearDown(() => states.close());

  Future<void> pump(
    WidgetTester tester, {
    CampaignsState? state,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
    RouteLog? routes,
    bool settle = true,
  }) {
    whenListen(campaigns, states.stream, initialState: state ?? fb10);
    return pumpPage(
      tester,
      const CouponResultsScreen(couponId: 31),
      locale: locale,
      themeMode: themeMode,
      routes: routes,
      settle: settle,
      blocs: [BlocProvider<CampaignsBloc>.value(value: campaigns)],
    );
  }

  /// The events the page added, oldest first (each read once).
  List<CampaignsEvent> added() =>
      verify(() => campaigns.add(captureAny())).captured.cast<CampaignsEvent>();

  testWidgets('it reads what the code brought', (tester) async {
    await pump(tester);

    expect(added(), [const LoadCouponResultsEvent(31)]);
  });

  testWidgets('the code, its days, its campaign and its numbers', (
    tester,
  ) async {
    await pump(tester);

    expect(find.widgetWithText(AppBar, en.resultsOf('FB10')), findsOneWidget);
    expect(
      find.text('10% · ${en.orderSubtotal} · ${en.active}'),
      findsOneWidget,
    );
    expect(find.text('Sep 25, 2026 – Oct 31, 2026'), findsOneWidget);
    expect(find.text('Ramadan'), findsOneWidget);
    expect(find.text('9 (75%)'), findsOneWidget);
    expect(find.text('3700 ${en.currency}'), findsOneWidget);
  });

  testWidgets('says what the restaurants paid only when they paid some', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text(en.discountPaidByRestaurants), findsOneWidget);

    states.add(
      shown(
        couponResultsJson(
          coupon: couponJson(code: 'FB10'),
          results: campaignResultsJson(discountRestaurants: 0),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(en.discountPaidByPlatform), findsOneWidget);
    expect(find.text(en.discountPaidByRestaurants), findsNothing);
  });

  testWidgets('a restaurant\'s code outside any campaign', (tester) async {
    await pump(
      tester,
      state: shown(
        couponResultsJson(
          coupon: couponJson(
            code: 'PIZZA200',
            type: 'fixed',
            value: 200,
            discountTarget: 'delivery_fee',
            issuerType: 'restaurant',
          ),
        ),
      ),
    );

    expect(
      find.text(
        '200 ${en.currency} · ${en.deliveryFee} · ${en.active} · '
        '${en.restaurant}',
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.campaign_outlined), findsNothing);
  });

  testWidgets('its orders are a tap away', (tester) async {
    final routes = RouteLog();
    await pump(tester, routes: routes);

    await tester.tap(find.text(en.seeItsOrders));
    await tester.pumpAndSettle();

    expect(routes.last.name, AppRoutes.orders);
    expect(routes.lastArguments, {'couponId': 31, 'label': 'FB10'});
  });

  group('changed in the coupon form', () {
    late MockCouponsBloc coupons;

    setUp(() {
      coupons = MockCouponsBloc();
      whenListen(
        coupons,
        const Stream<CouponsState>.empty(),
        initialState: const CouponsState(),
      );
      registerBloc<CouponsBloc>(coupons);
    });

    testWidgets('Edit opens the form on the coupon; saved, it is read again', (
      tester,
    ) async {
      await pump(tester);
      added();

      await tester.tap(find.text(en.edit));
      await tester.pumpAndSettle();
      final form = tester.widget<AddEditCouponScreen>(
        find.byType(AddEditCouponScreen),
      );
      expect(form.coupon?.code, 'FB10');
      expect(form.discountTarget, 'subtotal');

      navigatorKey.currentState!.pop(true);
      await tester.pumpAndSettle();
      expect(added(), [const LoadCouponResultsEvent(31)]);
    });

    testWidgets('left without saving, nothing is read', (tester) async {
      await pump(tester);
      added();

      await tester.tap(find.text(en.edit));
      await tester.pumpAndSettle();
      navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();

      verifyNever(() => campaigns.add(any()));
    });
  });

  testWidgets('a wheel turns while it is read', (tester) async {
    await pump(tester, state: const CampaignsState(), settle: false);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.widgetWithText(AppBar, en.results), findsOneWidget);
  });

  testWidgets('one that cannot be read says why, and tries again', (
    tester,
  ) async {
    await pump(
      tester,
      state: const CampaignsState(
        detailsStatus: CampaignsStatus.error,
        detailsError: 'Network connection error',
      ),
    );
    added();

    expect(find.text(en.errorConnectionError), findsOneWidget);
    await tester.tap(find.text(en.retry));
    await tester.pump();

    expect(added(), [const LoadCouponResultsEvent(31)]);
  });

  final long = shown(
    couponResultsJson(
      coupon: couponJson(
        code: 'RAMADAN2026FB',
        type: 'fixed',
        value: 1500,
        discountTarget: 'final_total',
        issuerType: 'restaurant',
        status: 'disabled',
        campaign: {
          'id': 8,
          'name': 'Ramadan 2026: Facebook, Instagram et les flyers de la fac',
        },
      ),
      results: campaignResultsJson(
        orders: 12345,
        delivered: 11000,
        failed: 1000,
        customers: 9876,
        newCustomers: 5432,
        discountPlatform: 1234567,
        sales: 98765432,
        platformEarned: 8765432,
        afterSales: 87654321,
      ),
    ),
  );

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('long names and big numbers fit a phone in '
        '${locale.languageCode}', (tester) async {
      await pump(tester, state: long, locale: locale);
      expect(tester.takeException(), isNull);

      for (var i = 0; i < 6; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -600));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('can be read in dark mode', (tester) async {
    await pump(tester, state: long, themeMode: ThemeMode.dark);
    expectReadable(tester);
  });
}
