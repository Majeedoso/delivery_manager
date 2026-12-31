import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/utils/app_navigator.dart';
import 'package:delivery_manager/features/campaigns/data/models/campaign_model.dart';
import 'package:delivery_manager/features/campaigns/domain/entities/campaign.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_bloc.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_event.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_state.dart';
import 'package:delivery_manager/features/campaigns/presentation/screens/campaign_screen.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_bloc.dart';
import 'package:delivery_manager/features/coupons/presentation/controller/coupons_state.dart';
import 'package:delivery_manager/features/coupons/presentation/screens/add_edit_coupon_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/api_json.dart';
import '../../../../helpers/fakes.dart';
import '../../../../helpers/locator.dart';
import '../../../../helpers/platform.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';
import '../../../../helpers/routes.dart';

/// A campaign's page (the owner's ask, 2026-12-09): what its codes brought
/// together (orders, customers, money, what came afterwards, the platform's
/// balance, the days, the restaurants) and a line per code, 10 at a time as it
/// is scrolled; changed in a dialog, a new code or several at once made in the
/// coupon form with the campaign filled in, copied or shared from here, its
/// orders a tap away.
void main() {
  late MockCampaignsBloc campaigns;
  late StreamController<CampaignsState> states;
  final en = lookupAppLocalizations(const Locale('en'));
  final dzd = en.currency;

  CampaignDetails detailsOf(Map<String, dynamic> json) =>
      CampaignDetailsModel.fromJson(json['data'] as Map<String, dynamic>);

  final ramadan = detailsOf(
    campaignDetailsJson(
      codes: [
        campaignCodeJson(
          results: campaignResultsJson(
            orders: 5,
            delivered: 4,
            failed: 1,
            customers: 5,
            newCustomers: 3,
            afterCustomers: 2,
            afterOrders: 2,
            byDay: null,
            restaurants: null,
          ),
        ),
      ],
    ),
  );

  CampaignsState shown(CampaignDetails details) => CampaignsState(
    detailsStatus: CampaignsStatus.loaded,
    details: details,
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
    whenListen(
      campaigns,
      states.stream,
      initialState: state ?? shown(ramadan),
    );
    return pumpPage(
      tester,
      const CampaignScreen(id: 8),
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

  /// The line of the code [code].
  Finder lineOf(String code) =>
      find.ancestor(of: find.text(code), matching: find.byType(Card));

  /// [value] beside [label], on the same line of the results.
  Finder resultLine(String label, String value) => find.descendant(
    of: find
        .ancestor(of: find.text(label).first, matching: find.byType(Row))
        .first,
    matching: find.text(value),
  );

  testWidgets('it reads the campaign', (tester) async {
    await pump(tester);

    expect(added(), [const LoadCampaignEvent(8)]);
  });

  group('the campaign', () {
    testWidgets('its name, words, codes and days', (tester) async {
      await pump(tester);

      expect(find.widgetWithText(AppBar, 'Ramadan'), findsOneWidget);
      expect(find.text('Facebook and the flyers'), findsOneWidget);
      expect(
        find.text('${en.campaignCodesCount(1)} · ${en.activeCodesCount(1)}'),
        findsOneWidget,
      );
      expect(find.text('Mar 1, 2026 – Mar 30, 2026'), findsOneWidget);
    });

    testWidgets('one use for each customer is said', (tester) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            campaignDetailsJson(
              campaign: campaignJson(
                oncePerCustomer: true,
                codesCount: 1,
                activeCodesCount: 1,
              ),
            ),
          ),
        ),
      );

      expect(
        find.text('1 code · Active: 1 · Once per customer'),
        findsOneWidget,
      );
    });

    testWidgets('what its codes brought together', (tester) async {
      await pump(tester);

      expect(find.text('12'), findsOneWidget, reason: 'placed');
      expect(find.text('9 (75%)'), findsOneWidget, reason: 'completed');
      expect(resultLine(en.orderGroupCurrent, '1'), findsOneWidget);
      expect(resultLine(en.resultsFailed, '2'), findsOneWidget);
      expect(find.text('6 (60%)'), findsOneWidget, reason: 'new customers');
      expect(find.text('36000 $dzd'), findsOneWidget, reason: 'sales');
      expect(find.text('4000 $dzd'), findsOneWidget, reason: 'per order');
      expect(find.text('2700 $dzd'), findsOneWidget);
      expect(find.text('500 $dzd'), findsOneWidget);
      expect(find.text('4 (40%)'), findsOneWidget, reason: 'came back');
      expect(find.text('21000 $dzd'), findsOneWidget);
      expect(find.text('3700 $dzd'), findsOneWidget, reason: 'the balance');
      expect(find.text('450 $dzd'), findsOneWidget, reason: 'per new customer');
      expect(find.text(en.afterwardsInfo), findsOneWidget);
      expect(find.text(en.platformBalanceInfo), findsOneWidget);
    });

    testWidgets('the days, and the restaurants with the most orders', (
      tester,
    ) async {
      await pump(tester);
      await tester.scrollUntilVisible(find.text('Tacos Hydra'), 300);

      expect(find.text('Mar 1'), findsOneWidget);
      expect(find.text('Mar 4'), findsOneWidget);
      // 5, 4 and 3 orders: each bar its share of the busiest day
      expect(
        tester
            .widgetList<FractionallySizedBox>(find.byType(FractionallySizedBox))
            .map((bar) => bar.widthFactor),
        [1.0, 0.8, 0.6],
      );
      expect(find.text('Pizzeria Le Phare'), findsOneWidget);
      expect(find.text('Tacos Hydra'), findsOneWidget);
    });

    testWidgets('a shop among the restaurants says Store', (tester) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            campaignDetailsJson(
              results: campaignResultsJson(
                restaurants: [
                  {
                    'id': 9,
                    'name': 'Superette Nour',
                    'store_type': 'store',
                    'orders': 4,
                  },
                ],
              ),
            ),
          ),
        ),
      );

      await tester.scrollUntilVisible(
        find.text(en.storeNamed('Superette Nour')),
        300,
      );
    });

    // In a fixed 72-px column "Dec 10" took two lines on a phone
    for (final locale in const [Locale('fr'), Locale('ar')]) {
      testWidgets('a day\'s date takes one line, as its count does, in '
          '${locale.languageCode}', (tester) async {
        await pump(
          tester,
          locale: locale,
          state: shown(
            detailsOf(
              campaignDetailsJson(
                results: campaignResultsJson(
                  byDay: const [
                    {'date': '2026-12-10', 'orders': 23},
                  ],
                ),
              ),
            ),
          ),
        );
        // As the page writes it ("10 déc.")
        final day = DateFormat.MMMd(
          locale.languageCode,
        ).format(DateTime(2026, 12, 10));
        await tester.scrollUntilVisible(find.text(day), 300);

        // Arabic letters stand a little taller (34 px for 32): two lines
        // would be twice as tall
        expect(
          tester.getSize(find.text(day)).height,
          lessThan(tester.getSize(find.text('23')).height * 1.5),
        );
      });
    }

    testWidgets('a balance the discount took below zero is said in red', (
      tester,
    ) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            campaignDetailsJson(
              results: campaignResultsJson(
                discountPlatform: 9000,
                platformEarned: 1000,
                afterPlatformEarned: 500,
              ),
            ),
          ),
        ),
      );

      final balance = tester.widget<Text>(find.text('-7500 $dzd'));
      expect(balance.style?.color, Colors.red.shade900);
    });

    testWidgets('not used yet: says so, with no numbers', (tester) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            campaignDetailsJson(
              results: campaignResultsJson(
                orders: 0,
                delivered: 0,
                failed: 0,
                customers: 0,
                newCustomers: 0,
                byDay: const [],
                restaurants: const [],
              ),
              codes: [],
            ),
          ),
        ),
      );

      expect(find.text(en.notUsedYet), findsOneWidget);
      expect(find.text(en.platformBalance), findsNothing);
      expect(find.text(en.noCodesInCampaign), findsOneWidget);
    });

    testWidgets('changed in a dialog, its words kept', (tester) async {
      await pump(tester);
      added();

      await tester.tap(find.byTooltip(en.editCampaign));
      await tester.pumpAndSettle();
      expect(find.text(en.editCampaign), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Ramadan'),
        'Ramadan 2026',
      );
      // Off, as it is for the campaigns of before
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
      await tester.tap(find.text(en.oncePerCustomer));
      await tester.pumpAndSettle();
      await tester.tap(find.text(en.save));
      await tester.pumpAndSettle();

      expect(added(), [
        const SaveCampaignEvent(
          CampaignDraft(
            id: 8,
            name: 'Ramadan 2026',
            description: 'Facebook and the flyers',
            oncePerCustomer: true,
          ),
        ),
      ]);
    });

    testWidgets('a rename that fails is said once', (tester) async {
      await pump(tester);
      added();

      states.add(
        shown(ramadan).copyWith(actionFailure: 'Network connection error'),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text(en.errorConnectionError), findsOneWidget);
      expect(added(), [const ClearCampaignsFailureEvent()]);
    });

    testWidgets('its orders are a tap away', (tester) async {
      final routes = RouteLog();
      await pump(tester, routes: routes);

      await tester.tap(find.text(en.seeItsOrders));
      await tester.pumpAndSettle();

      expect(routes.last.name, AppRoutes.orders);
      expect(routes.lastArguments, {'campaignId': 8, 'label': 'Ramadan'});
    });
  });

  group('its codes', () {
    testWidgets('a line per code: its discount, and what it brought alone', (
      tester,
    ) async {
      await pump(tester);
      await tester.scrollUntilVisible(find.text('FB10'), 300);

      final line = lineOf('FB10');
      expect(
        find.descendant(
          of: line,
          matching: find.text(
            '10% · ${en.orderSubtotal} · ${en.active}',
          ),
        ),
        findsOneWidget,
      );
      for (final (value, label) in [
        ('5', en.orders),
        ('3', en.newCustomers),
        ('2', en.afterwards),
      ]) {
        expect(find.descendant(of: line, matching: find.text(value)), findsOne);
        expect(find.descendant(of: line, matching: find.text(label)), findsOne);
      }
    });

    // "Commandes" read "Commande" over "s" on a phone: a word alone wider
    // than its third of the line is broken where it runs out
    for (final locale in const [Locale('fr'), Locale('ar')]) {
      testWidgets('the names of its numbers keep their words whole, in '
          '${locale.languageCode}', (tester) async {
        final l10n = lookupAppLocalizations(locale);
        await pump(tester, locale: locale);
        await tester.scrollUntilVisible(find.text('FB10'), 300);

        for (final label in [l10n.orders, l10n.newCustomers, l10n.afterwards]) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(of: lineOf('FB10'), matching: find.text(label)),
          );
          final lines = paragraph
              .getBoxesForSelection(
                TextSelection(baseOffset: 0, extentOffset: label.length),
              )
              .map((box) => box.top.round())
              .toSet();
          expect(
            lines.length,
            lessThanOrEqualTo(label.split(' ').length),
            reason: '"$label" takes more lines than it has words',
          );
        }
      });
    }

    testWidgets('a restaurant\'s code says who pays its discount', (
      tester,
    ) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            campaignDetailsJson(
              codes: [
                campaignCodeJson(
                  code: 'PIZZA200',
                  type: 'fixed',
                  value: 200,
                  issuerType: 'restaurant',
                  status: 'disabled',
                ),
              ],
            ),
          ),
        ),
      );
      await tester.scrollUntilVisible(find.text('PIZZA200'), 300);

      expect(
        find.text(
          '200 $dzd · ${en.orderSubtotal} · ${en.disabled} · ${en.restaurant}',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a tap opens what it brought; back, the campaign is read '
        'again', (tester) async {
      final routes = RouteLog();
      await pump(tester, routes: routes);
      added();
      await tester.scrollUntilVisible(find.text('FB10'), 300);

      await tester.tap(find.text('FB10'));
      await tester.pumpAndSettle();
      expect(routes.last.name, AppRoutes.couponResults);
      expect(routes.lastArguments, {'id': 31});

      navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
      expect(added(), [const LoadCampaignEvent(8, codeId: 31)]);
    });

    // "Commandes" and "Nouveaux clients" touched, and read as one word
    testWidgets('its numbers leave their names room in French', (tester) async {
      await pump(tester, locale: const Locale('fr'));
      final fr = lookupAppLocalizations(const Locale('fr'));
      Finder named(String label) =>
          find.descendant(of: lineOf('FB10'), matching: find.text(label));
      await tester.scrollUntilVisible(named(fr.afterwards), 300);

      final names = [fr.orders, fr.newCustomers, fr.afterwards];
      for (var i = 1; i < names.length; i++) {
        expect(
          tester.getTopLeft(named(names[i])).dx -
              tester.getTopRight(named(names[i - 1])).dx,
          greaterThan(7),
        );
      }
    });

    testWidgets('one is copied from its line, and stays closed', (
      tester,
    ) async {
      final routes = RouteLog();
      await pump(tester, routes: routes);
      await tester.scrollUntilVisible(find.byTooltip(en.copyCode), 300);

      await tester.tap(find.byTooltip(en.copyCode));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(clipboard.text, 'FB10');
      expect(find.text('FB10 copied'), findsOneWidget);
      expect(routes.names, isNot(contains(AppRoutes.couponResults)));
    });

    testWidgets('copied one after the other, the last is said at once', (
      tester,
    ) async {
      await pump(
        tester,
        state: shown(
          detailsOf(
            campaignDetailsJson(
              codes: [
                campaignCodeJson(),
                campaignCodeJson(id: 32, code: 'INSTA10'),
              ],
            ),
          ),
        ),
      );
      await tester.scrollUntilVisible(find.text('INSTA10'), 300);

      for (final code in ['FB10', 'INSTA10']) {
        await tester.tap(
          find.descendant(
            of: lineOf(code),
            matching: find.byTooltip(en.copyCode),
          ),
        );
        await tester.pump(const Duration(milliseconds: 400));
      }
      await tester.pump(const Duration(milliseconds: 400));

      expect(clipboard.text, 'INSTA10');
      expect(find.text('INSTA10 copied'), findsOneWidget);
    });

    group('10 at a time', () {
      CampaignDetails ofTotal(int total, {int read = 10}) => detailsOf(
        campaignDetailsJson(
          total: total,
          codes: [
            for (var id = 1; id <= read; id++)
              campaignCodeJson(id: id, code: 'CODE$id'),
          ],
        ),
      );

      Future<void> toTheEnd(WidgetTester tester) async {
        for (var i = 0; i < 6; i++) {
          await tester.drag(find.byType(ListView), const Offset(0, -1500));
          await tester.pump();
        }
      }

      testWidgets('the end of the page asks for the next ones, once', (
        tester,
      ) async {
        await pump(tester, state: shown(ofTotal(25)));
        expect(added(), [const LoadCampaignEvent(8)]);

        await toTheEnd(tester);
        await tester.pumpAndSettle();

        expect(added(), [const LoadMoreCodesEvent()]);
      });

      testWidgets('nothing more is asked once they are all there', (
        tester,
      ) async {
        await pump(tester, state: shown(ofTotal(10)));
        added();

        await toTheEnd(tester);

        verifyNever(() => campaigns.add(any()));
      });

      testWidgets('a wheel turns under them while they come', (tester) async {
        await pump(
          tester,
          state: shown(ofTotal(25)).copyWith(isLoadingMore: true),
          settle: false,
        );
        added();

        await toTheEnd(tester);

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        verifyNever(() => campaigns.add(any()));
      });

      // The scroll asks once and waits for its answer: one asked while the
      // page is read again is dropped, and would leave it waiting for good
      testWidgets('they are asked for again once the page is read again', (
        tester,
      ) async {
        final first = shown(ofTotal(25));
        await pump(tester, state: first);
        await toTheEnd(tester);
        added();

        Future<void> scrollIn(CampaignsState state) async {
          states.add(state);
          await tester.pump();
          await tester.pump();
          await tester.drag(find.byType(ListView), const Offset(0, 100));
          await tester.pump();
        }

        await scrollIn(first.copyWith(isLoadingMore: true));
        await scrollIn(first.copyWith(detailsStatus: CampaignsStatus.loading));
        verifyNever(() => campaigns.add(any()));

        await scrollIn(first);
        expect(added(), [const LoadMoreCodesEvent()]);
      });
    });

    // The owner's ask, 2026-12-30: many at once, to hand out
    group('made together', () {
      final flyers = detailsOf(
        campaignDetailsJson(
          total: 5,
          batches: [
            campaignBatchJson(
              madeAt: '2026-03-05T18:30:00.000000Z',
              type: 'fixed_amount',
              value: 200,
              discountTarget: 'delivery_fee',
              codes: ['FB10', 'INSTA10', 'FLYER10'],
            ),
            campaignBatchJson(),
          ],
        ),
      );

      /// The card of the codes made together that says [words].
      Finder cardOf(String words) =>
          find.ancestor(of: find.text(words), matching: find.byType(Card));
      const typed = '3 codes · 200 DZD · Delivery Fee';
      const madeUp = '2 codes · 10% · Order Subtotal';

      testWidgets('each time has its card: how many, the discount, when; the '
          'last first', (tester) async {
        await pump(tester, state: shown(flyers));

        final moment = DateFormat.yMMMd('en').add_Hm();
        for (final (words, madeAt) in [
          (typed, DateTime.utc(2026, 3, 5, 18, 30)),
          (madeUp, DateTime.utc(2026, 2, 28, 9, 5)),
        ]) {
          expect(
            find.descendant(
              of: cardOf(words),
              matching: find.text('Made on ${moment.format(madeAt.toLocal())}'),
            ),
            findsOneWidget,
          );
        }
        expect(
          tester.getTopLeft(cardOf(typed)).dy,
          lessThan(tester.getTopLeft(cardOf(madeUp)).dy),
        );
      });

      testWidgets('none: no card', (tester) async {
        await pump(tester);

        expect(find.text(en.copyAll), findsNothing);
        expect(find.text(en.fileForExcel), findsNothing);
      });

      testWidgets('Copy all copies that time\'s, one per line', (tester) async {
        await pump(tester, state: shown(flyers));

        await tester.tap(
          find.descendant(of: cardOf(typed), matching: find.text(en.copyAll)),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        expect(clipboard.text, 'FB10\nINSTA10\nFLYER10');
        expect(find.text('3 codes copied'), findsOneWidget);
      });

      Future<void> share(WidgetTester tester, {CampaignDetails? of}) async {
        await pump(tester, state: shown(of ?? flyers));
        await tester.tap(
          find.descendant(
            of: cardOf(madeUp),
            matching: find.text(en.fileForExcel),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }

      testWidgets('File for Excel shares them as one column, named after the '
          'campaign', (tester) async {
        await share(tester);

        final sent = shareSheet.shared.single;
        expect(sent.fileNameOverrides, ['Ramadan.csv']);
        expect(sent.files!.single.mimeType, 'text/csv');
        expect(
          await sent.files!.single.readAsString(),
          'Code\r\nHANYA7K4RWX2F\r\nHANYA3RY9FHKW',
        );
      });

      testWidgets('a name a file cannot carry is written with dashes', (
        tester,
      ) async {
        await share(
          tester,
          of: detailsOf(
            campaignDetailsJson(
              campaign: campaignJson(name: 'رمضان 03/2026: "Facebook"?'),
              batches: [campaignBatchJson()],
            ),
          ),
        );

        expect(shareSheet.shared.single.fileNameOverrides, [
          'رمضان 03-2026- -Facebook--.csv',
        ]);
      });

      testWidgets('a phone that refuses to share is said', (tester) async {
        shareSheet.error = Exception('no app');
        await share(tester);

        expect(find.text(en.fileNotShared), findsOneWidget);
      });
    });

    group('a new code', () {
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

      for (final (kind, target) in [
        (en.restaurantCoupons, 'subtotal'),
        (en.deliveryCoupons, 'delivery_fee'),
        (en.globalCoupons, 'final_total'),
      ]) {
        testWidgets('of $target opens the coupon form in the campaign', (
          tester,
        ) async {
          await pump(tester);

          await tester.tap(find.text(en.newCode));
          await tester.pumpAndSettle();
          expect(find.text(en.whichKindOfCode), findsOneWidget);
          await tester.tap(find.text(kind));
          await tester.pumpAndSettle();

          final form = tester.widget<AddEditCouponScreen>(
            find.byType(AddEditCouponScreen),
          );
          expect(form.discountTarget, target);
          expect(form.campaignId, 8);
          expect(form.campaignName, 'Ramadan');
          expect(form.coupon, isNull);
          expect(form.several, isFalse);
        });

        testWidgets('several of $target open it for several', (tester) async {
          await pump(tester);

          await tester.tap(find.text(en.severalCodes));
          await tester.pumpAndSettle();
          await tester.tap(find.text(kind));
          await tester.pumpAndSettle();

          final form = tester.widget<AddEditCouponScreen>(
            find.byType(AddEditCouponScreen),
          );
          expect(form.discountTarget, target);
          expect(form.campaignId, 8);
          expect(form.several, isTrue);
        });
      }

      testWidgets('saved, the campaign is read again', (tester) async {
        await pump(tester);
        added();

        await tester.tap(find.text(en.newCode));
        await tester.pumpAndSettle();
        await tester.tap(find.text(en.globalCoupons));
        await tester.pumpAndSettle();
        navigatorKey.currentState!.pop(true);
        await tester.pumpAndSettle();

        expect(added(), [const LoadCampaignEvent(8)]);
      });

      testWidgets('left without saving, nothing is read', (tester) async {
        await pump(tester);
        added();

        await tester.tap(find.text(en.newCode));
        await tester.pumpAndSettle();
        await tester.tap(find.text(en.globalCoupons));
        await tester.pumpAndSettle();
        navigatorKey.currentState!.pop();
        await tester.pumpAndSettle();

        verifyNever(() => campaigns.add(any()));
      });

      // Their answer may be lost on the way though they were made
      testWidgets('several, left without an answer: read all the same', (
        tester,
      ) async {
        await pump(tester);
        added();

        await tester.tap(find.text(en.severalCodes));
        await tester.pumpAndSettle();
        await tester.tap(find.text(en.globalCoupons));
        await tester.pumpAndSettle();
        navigatorKey.currentState!.pop();
        await tester.pumpAndSettle();

        expect(added(), [const LoadCampaignEvent(8)]);
      });
    });
  });

  group('while it is read', () {
    testWidgets('a wheel turns', (tester) async {
      await pump(tester, state: const CampaignsState(), settle: false);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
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

      expect(added(), [const LoadCampaignEvent(8)]);
    });
  });

  final long = detailsOf(
    campaignDetailsJson(
      campaign: campaignJson(
        name: 'Ramadan 2026: Facebook, Instagram et les flyers de la fac',
        description:
            'Une campagne pour les étudiants de Bab Ezzouar et de Hydra, avec '
            'un code par canal',
        oncePerCustomer: true,
        codesCount: 1512,
        activeCodesCount: 1511,
        brought: false,
      ),
      batches: [
        campaignBatchJson(
          madeAt: '2026-12-30T22:45:00.000000Z',
          type: 'fixed_amount',
          value: 1500,
          discountTarget: 'final_total',
          codes: [
            for (var i = 0; i < 500; i++)
              'RAMADAN26${i.toString().padLeft(8, 'K')}',
          ],
        ),
      ],
      results: campaignResultsJson(
        orders: 12345,
        delivered: 11000,
        failed: 1000,
        customers: 9876,
        newCustomers: 5432,
        discountPlatform: 1234567,
        discountRestaurants: 765432,
        sales: 98765432,
        platformEarned: 8765432,
        afterCustomers: 4321,
        afterOrders: 23456,
        afterSales: 87654321,
        afterPlatformEarned: 7654321,
        byDay: const [
          {'date': '2026-09-12', 'orders': 1234},
          {'date': '2026-12-31', 'orders': 99},
        ],
        restaurants: const [
          {
            'id': 3,
            'name': 'Supérette Le Phare du Port d\'Alger et de la Pêcherie',
            'store_type': 'store',
            'orders': 4321,
          },
        ],
      ),
      codes: [
        campaignCodeJson(
          // The longest one the server takes
          code: 'RAMADAN${'2026FACEBOOK' * 4}'.substring(0, 50),
          discountTarget: 'final_total',
          type: 'fixed',
          value: 1500,
          issuerType: 'restaurant',
          status: 'disabled',
        ),
      ],
    ),
  );

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('long names and big numbers fit a phone in '
        '${locale.languageCode}', (tester) async {
      await pump(tester, state: shown(long), locale: locale);
      expect(tester.takeException(), isNull);

      for (var i = 0; i < 8; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -600));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      final l10n = lookupAppLocalizations(locale);
      await tester.tap(find.byTooltip(l10n.editCampaign));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, 6000));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.newCode));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('can be read in dark mode', (tester) async {
    await pump(tester, state: shown(long), themeMode: ThemeMode.dark);
    expectReadable(tester);
  });
}
