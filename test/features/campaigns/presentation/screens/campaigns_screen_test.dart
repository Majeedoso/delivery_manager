import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/utils/app_navigator.dart';
import 'package:delivery_manager/features/campaigns/data/models/campaign_model.dart';
import 'package:delivery_manager/features/campaigns/domain/entities/campaign.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_bloc.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_event.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_state.dart';
import 'package:delivery_manager/features/campaigns/presentation/screens/campaigns_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/api_json.dart';
import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';
import '../../../../helpers/routes.dart';

/// The manager's Campaigns page (the owner's ask, 2026-12-09): the
/// campaigns, the newest first, 10 at a time as it is scrolled, found by
/// their name; each with its codes, their days and what they brought; a new
/// one named in a dialog, whose page then opens.
void main() {
  late MockCampaignsBloc campaigns;
  late StreamController<CampaignsState> states;
  final en = lookupAppLocalizations(const Locale('en'));

  Campaign campaign(Map<String, dynamic> json) => CampaignModel.fromJson(json);
  final ramadan = campaign(campaignJson());

  CampaignsState listOf(
    List<Campaign> list, {
    bool hasMore = false,
    String search = '',
  }) => CampaignsState(
    query: CampaignsQuery(search: search),
    status: CampaignsStatus.loaded,
    campaigns: list,
    hasMore: hasMore,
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
  }) {
    whenListen(
      campaigns,
      states.stream,
      initialState: state ?? listOf([ramadan]),
    );
    return pumpPage(
      tester,
      const CampaignsScreen(),
      locale: locale,
      themeMode: themeMode,
      routes: routes,
      blocs: [BlocProvider<CampaignsBloc>.value(value: campaigns)],
    );
  }

  /// The events the page added, oldest first (each read once).
  List<CampaignsEvent> added() =>
      verify(() => campaigns.add(captureAny())).captured.cast<CampaignsEvent>();

  group('the list', () {
    testWidgets('it opens on every campaign', (tester) async {
      await pump(tester);

      expect(added(), [const LoadCampaignsEvent()]);
    });

    testWidgets('a card: its name, words, codes, days and what they brought', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text('Ramadan'), findsOneWidget);
      expect(find.text('Facebook and the flyers'), findsOneWidget);
      expect(
        find.text(
          '${en.campaignCodesCount(3)} · ${en.activeCodesCount(2)}',
        ),
        findsOneWidget,
      );
      expect(find.text('Mar 1, 2026 – Mar 30, 2026'), findsOneWidget);
      expect(find.text('95'), findsOneWidget);
      expect(find.text(en.orders), findsOneWidget);
      expect(find.text('80'), findsOneWidget);
      expect(find.text(en.customersLabel), findsOneWidget);
      expect(find.text('39000 ${en.currency}'), findsOneWidget);
      expect(find.text(en.discount), findsOneWidget);
    });

    testWidgets('a new one: no code yet, and no days', (tester) async {
      await pump(
        tester,
        state: listOf([
          campaign(
            campaignJson(
              codesCount: 0,
              activeCodesCount: 0,
              startsOn: null,
              endsOn: null,
              orders: 0,
              customers: 0,
              discount: 0,
            ),
          ),
        ]),
      );

      expect(
        find.text('${en.campaignCodesCount(0)} · ${en.activeCodesCount(0)}'),
        findsOneWidget,
      );
      expect(find.textContaining('2026'), findsNothing);
    });

    testWidgets('a tap opens the campaign, and a return reads them again', (
      tester,
    ) async {
      final routes = RouteLog();
      await pump(tester, routes: routes);
      added();

      await tester.tap(find.text('Ramadan'));
      await tester.pumpAndSettle();

      expect(routes.last.name, AppRoutes.campaign);
      expect(routes.lastArguments, {'id': 8});

      navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();

      expect(added(), [const LoadCampaignsEvent()]);
    });

    testWidgets('words typed find the campaigns by name, once typing stops', (
      tester,
    ) async {
      await pump(tester);
      added();

      await tester.enterText(find.byType(TextField), 'R');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(find.byType(TextField), 'Ra ');
      await tester.pump(const Duration(milliseconds: 600));

      expect(added(), [const LoadCampaignsEvent('Ra')]);
    });

    testWidgets('a short page with more behind asks for the next one', (
      tester,
    ) async {
      await pump(tester, state: listOf([ramadan], hasMore: true));

      expect(added(), [
        const LoadCampaignsEvent(),
        const LoadMoreCampaignsEvent(),
      ]);
    });

    testWidgets('the end of a long list asks for the next page once', (
      tester,
    ) async {
      final ten = [
        for (var id = 20; id > 10; id--)
          campaign(campaignJson(id: id, name: 'Campaign $id')),
      ];
      await pump(tester, state: listOf(ten, hasMore: true));
      expect(added(), [const LoadCampaignsEvent()]);

      await tester.fling(find.byType(ListView), const Offset(0, -4000), 3000);
      await tester.pumpAndSettle();
      await tester.fling(find.byType(ListView), const Offset(0, -4000), 3000);
      await tester.pumpAndSettle();

      expect(added(), [const LoadMoreCampaignsEvent()]);
    });

    testWidgets('none yet: says what a campaign is for', (tester) async {
      await pump(tester, state: listOf([]));

      expect(find.text(en.noCampaignsYet), findsOneWidget);
      expect(find.text(en.noCampaignsYetHint), findsOneWidget);
    });

    testWidgets('none with these words: says so', (tester) async {
      await pump(tester, state: listOf([], search: 'Zz'));

      expect(find.text(en.noCampaignsFound), findsOneWidget);
      expect(find.text(en.noCampaignsYet), findsNothing);
    });

    testWidgets('that cannot be read: says why, and tries again', (
      tester,
    ) async {
      await pump(
        tester,
        state: const CampaignsState(
          status: CampaignsStatus.error,
          errorMessage: 'Network connection error',
        ),
      );
      added();

      expect(find.text(en.errorConnectionError), findsOneWidget);
      await tester.tap(find.text(en.retry));
      await tester.pump();

      expect(added(), [const LoadCampaignsEvent()]);
    });

    testWidgets('a failure is said once, and the list stays', (tester) async {
      await pump(tester);
      added();

      states.add(
        listOf([ramadan]).copyWith(actionFailure: 'Network connection error'),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text(en.errorConnectionError), findsOneWidget);
      expect(find.text('Ramadan'), findsOneWidget);
      expect(added(), [const ClearCampaignsFailureEvent()]);
    });
  });

  group('a new campaign', () {
    testWidgets('needs a name', (tester) async {
      await pump(tester);
      added();

      await tester.tap(find.byTooltip(en.newCampaign));
      await tester.pumpAndSettle();
      await tester.tap(find.text(en.save));
      await tester.pumpAndSettle();

      expect(find.text(en.campaignNameRequired), findsOneWidget);
      verifyNever(() => campaigns.add(any(that: isA<SaveCampaignEvent>())));
    });

    testWidgets('is saved with its words, and the dialog closes', (
      tester,
    ) async {
      await pump(tester);
      added();

      await tester.tap(find.byTooltip(en.newCampaign));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, en.campaignName),
        ' Summer ',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, en.descriptionOptional),
        'Flyers at the university',
      );
      await tester.tap(find.text(en.save));
      await tester.pumpAndSettle();

      expect(added(), [
        const SaveCampaignEvent(
          CampaignDraft(
            name: 'Summer',
            description: 'Flyers at the university',
            oncePerCustomer: true,
          ),
        ),
      ]);
      expect(find.text(en.newCampaign), findsNothing);
    });

    testWidgets('is for one use by each customer, unless switched off', (
      tester,
    ) async {
      await pump(tester);
      added();

      await tester.tap(find.byTooltip(en.newCampaign));
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
      expect(find.text(en.oncePerCustomerHint), findsOneWidget);
      await tester.tap(find.text(en.oncePerCustomer));
      await tester.enterText(
        find.widgetWithText(TextFormField, en.campaignName),
        'Summer',
      );
      await tester.tap(find.text(en.save));
      await tester.pumpAndSettle();

      expect(added(), [
        const SaveCampaignEvent(
          CampaignDraft(name: 'Summer', oncePerCustomer: false),
        ),
      ]);
    });

    // Its codes are made there (the owner's ask, 2026-12-30)
    testWidgets('once made, its page opens; a return reads them again', (
      tester,
    ) async {
      final routes = RouteLog();
      await pump(tester, routes: routes);
      added();
      final summer = campaign(campaignJson(id: 21, name: 'Summer'));
      final made = listOf([summer, ramadan]).copyWith(created: summer);

      states.add(made);
      await tester.pumpAndSettle();
      expect(routes.last.name, AppRoutes.campaign);
      expect(routes.lastArguments, {'id': 21});

      navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
      expect(added(), [const LoadCampaignsEvent()]);

      // Said with the campaign still in the state: it does not open again
      states.add(made.copyWith(actionFailure: 'Network connection error'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      states.add(made);
      await tester.pump();

      expect(find.text(en.errorConnectionError), findsOneWidget);
      expect(
        routes.names.where((name) => name == AppRoutes.campaign),
        hasLength(1),
      );
    });

    testWidgets('a name of spaces is no name', (tester) async {
      await pump(tester);
      added();

      await tester.tap(find.byTooltip(en.newCampaign));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, en.campaignName),
        '   ',
      );
      await tester.tap(find.text(en.save));
      await tester.pumpAndSettle();

      expect(find.text(en.campaignNameRequired), findsOneWidget);
      verifyNever(() => campaigns.add(any(that: isA<SaveCampaignEvent>())));
    });

    testWidgets('a description of spaces is saved as none', (tester) async {
      await pump(tester);
      added();

      await tester.tap(find.byTooltip(en.newCampaign));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, en.campaignName),
        'Summer',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, en.descriptionOptional),
        '  ',
      );
      await tester.tap(find.text(en.save));
      await tester.pumpAndSettle();

      expect(added(), [
        const SaveCampaignEvent(
          CampaignDraft(name: 'Summer', oncePerCustomer: true),
        ),
      ]);
    });

    testWidgets('Cancel saves nothing', (tester) async {
      await pump(tester);
      added();

      await tester.tap(find.byTooltip(en.newCampaign));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, en.campaignName),
        'Summer',
      );
      await tester.tap(find.text(en.cancel));
      await tester.pumpAndSettle();

      verifyNever(() => campaigns.add(any()));
    });
  });

  final long = [
    for (var id = 1; id <= 4; id++)
      campaign(
        campaignJson(
          id: id,
          name: 'Ramadan 2026: Facebook, Instagram et les flyers de la fac',
          description:
              'Une campagne pour les étudiants de Bab Ezzouar et de Hydra, '
              'avec un code par canal',
          codesCount: 12,
          activeCodesCount: 11,
          startsOn: '2026-09-12',
          endsOn: '2026-12-31',
          orders: 12345,
          customers: 9876,
          discount: 1234567,
        ),
      ),
  ];

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('long names fit a phone in ${locale.languageCode}', (
      tester,
    ) async {
      await pump(tester, state: listOf(long), locale: locale);
      expect(tester.takeException(), isNull);

      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final l10n = lookupAppLocalizations(locale);
      await tester.tap(find.byTooltip(l10n.newCampaign));
      await tester.pumpAndSettle();
      for (final name in [l10n.campaignName, l10n.descriptionOptional]) {
        final label = tester.renderObject<RenderParagraph>(find.text(name));
        expect(label.didExceedMaxLines, isFalse, reason: name);
      }
      expect(find.text(l10n.oncePerCustomerHint), findsOneWidget);
      await tester.tap(find.text(l10n.save));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('can be read in dark mode', (tester) async {
    await pump(tester, state: listOf(long), themeMode: ThemeMode.dark);
    expectReadable(tester);
  });

  // The coupon form's Campaign field: every campaign, the oldest too, found
  // by its name (the form's list offered the 100 newest)
  group('to choose one for a code', () {
    Future<Future<Object?>> choose(
      WidgetTester tester, {
      Locale locale = const Locale('en'),
      RouteLog? routes,
    }) {
      whenListen(campaigns, states.stream, initialState: listOf([ramadan]));
      return pumpOpener<Object>(
        tester,
        (context) => Navigator.push<Object>(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider<CampaignsBloc>.value(
              value: campaigns,
              child: const CampaignsScreen(picking: true),
            ),
          ),
        ),
        locale: locale,
        routes: routes,
      );
    }

    testWidgets('a tap gives the campaign back, and opens nothing', (
      tester,
    ) async {
      final routes = RouteLog();
      final result = await choose(tester, routes: routes);

      expect(find.text('Choose a campaign'), findsOneWidget);
      await tester.tap(find.text('Ramadan'));
      await tester.pumpAndSettle();

      // Before the wait: a page that opened the campaign would never give
      // anything back
      expect(routes.names, isNot(contains(AppRoutes.campaign)));
      expect(find.byType(CampaignsScreen), findsNothing);
      expect(await result, (id: 8, name: 'Ramadan'));
    });

    testWidgets('one made there opens nothing: it waits in the list', (
      tester,
    ) async {
      final routes = RouteLog();
      final result = await choose(tester, routes: routes);
      final summer = campaign(campaignJson(id: 21, name: 'Summer'));

      states.add(listOf([summer, ramadan]).copyWith(created: summer));
      await tester.pumpAndSettle();
      expect(routes.names, isNot(contains(AppRoutes.campaign)));

      await tester.tap(find.text('Summer'));
      await tester.pumpAndSettle();
      expect(await result, (id: 21, name: 'Summer'));
    });

    testWidgets('they are searched as on the page', (tester) async {
      await choose(tester);
      added();

      await tester.enterText(find.byType(TextField), 'ram');
      await tester.pump(const Duration(milliseconds: 500));

      expect(added(), [const LoadCampaignsEvent('ram')]);
    });

    for (final locale in const [Locale('fr'), Locale('ar')]) {
      testWidgets('its title in ${locale.languageCode}', (tester) async {
        await choose(tester, locale: locale);
        final l10n = lookupAppLocalizations(locale);

        expect(find.text(l10n.chooseCampaign), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
