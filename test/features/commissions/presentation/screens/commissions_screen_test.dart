import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/features/commissions/data/models/commission_model.dart';
import 'package:delivery_manager/features/commissions/domain/entities/commission.dart';
import 'package:delivery_manager/features/commissions/presentation/controller/commissions_bloc.dart';
import 'package:delivery_manager/features/commissions/presentation/controller/commissions_event.dart';
import 'package:delivery_manager/features/commissions/presentation/controller/commissions_state.dart';
import 'package:delivery_manager/features/commissions/presentation/screens/commissions_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/api_json.dart';
import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';

/// "Restaurant and store commissions" and "Driver commissions" (Settings →
/// Financials): each pays the global rate, or one the manager agreed with
/// them, 0 for none (the owner's ask, 2026-12-06). "Drivers' weight limits"
/// (Drivers → Weight) is the same page in kilograms (2026-12-31).
void main() {
  late MockCommissionsBloc commissions;
  late StreamController<CommissionsState> states;
  final en = lookupAppLocalizations(const Locale('en'));
  final fr = lookupAppLocalizations(const Locale('fr'));
  const restaurants = CommissionParty.restaurants;
  const drivers = CommissionParty.drivers;

  Commission restaurant(int id, String name, {num? own}) =>
      CommissionModel.fromJson(
        commissionJson(id: id, name: name, own: own, effective: own ?? 10),
        restaurants,
      );

  final phare = restaurant(4, 'Pizzeria Le Phare');
  final zoubida = restaurant(5, 'Chez Zoubida', own: 0);
  final tajine = restaurant(6, 'Le Tajine Bleu', own: 12.5);
  final loaded = CommissionsState(
    status: CommissionsStatus.loaded,
    items: [phare, zoubida, tajine],
    globalPercentage: 10,
  );

  setUpAll(registerFallbacks);

  setUp(() {
    commissions = MockCommissionsBloc();
    states = StreamController<CommissionsState>.broadcast();
  });

  tearDown(() => states.close());

  Future<void> pump(
    WidgetTester tester, {
    CommissionParty party = restaurants,
    CommissionsState? state,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
    bool settle = true,
  }) {
    whenListen(commissions, states.stream, initialState: state ?? loaded);
    return pumpPage(
      tester,
      CommissionsScreen(party: party),
      locale: locale,
      themeMode: themeMode,
      settle: settle,
      blocs: [BlocProvider<CommissionsBloc>.value(value: commissions)],
    );
  }

  /// The events the page added, oldest first (each read once).
  List<CommissionsEvent> added() => verify(
    () => commissions.add(captureAny()),
  ).captured.cast<CommissionsEvent>();

  Finder inDialog(Finder finder) =>
      find.descendant(of: find.byType(AlertDialog), matching: finder);

  Future<void> open(WidgetTester tester, String name) async {
    await tester.tap(find.text(name));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(inDialog(find.text(en.save)));
    await tester.pumpAndSettle();
  }

  testWidgets('each restaurant: its name and the rate it pays, its own or '
      'the global one', (tester) async {
    await pump(tester);

    expect(find.text(en.restaurantCommissions), findsOneWidget);
    expect(find.text(en.restaurantCommissionsHelp), findsOneWidget);
    expect(find.text('Pizzeria Le Phare'), findsOneWidget);
    expect(find.text(en.commissionGlobalRate('10')), findsOneWidget);
    expect(find.text(en.commissionOwnRate('0')), findsOneWidget);
    expect(find.text(en.commissionOwnRate('12.5')), findsOneWidget);
  });

  // One list (the owner's word, 2026-12-24): the word tells a shop
  testWidgets('a shop among them says Store, its dialog too', (tester) async {
    await pump(
      tester,
      state: CommissionsState(
        status: CommissionsStatus.loaded,
        items: [
          phare,
          CommissionModel.fromJson(
            commissionJson(id: 9, name: 'Superette Nour', storeType: 'store'),
            restaurants,
          ),
        ],
        globalPercentage: 10,
      ),
    );
    final named = en.storeNamed('Superette Nour');

    await open(tester, named);

    expect(inDialog(find.text(named)), findsOneWidget);
  });

  group('the drivers\' page', () {
    final karim = CommissionModel.fromJson(
      commissionJson(driver: true, id: 12, name: 'Karim', own: 15, effective: 15),
      drivers,
    );

    testWidgets('says it is the drivers\', on the delivery fee', (
      tester,
    ) async {
      await pump(
        tester,
        party: drivers,
        state: CommissionsState(
          status: CommissionsStatus.loaded,
          items: [karim],
          globalPercentage: 20,
        ),
      );

      expect(find.text(en.driverCommissions), findsOneWidget);
      expect(find.text(en.driverCommissionsHelp), findsOneWidget);
      expect(find.text(en.searchDriversByName), findsOneWidget);
      expect(find.text(en.commissionOwnRate('15')), findsOneWidget);
      expect(find.text(en.restaurantCommissions), findsNothing);
    });

    testWidgets('a rate set there is a driver\'s', (tester) async {
      await pump(
        tester,
        party: drivers,
        state: CommissionsState(
          status: CommissionsStatus.loaded,
          items: [karim],
          globalPercentage: 20,
        ),
      );
      await open(tester, 'Karim');

      expect(inDialog(find.text(en.useGlobalCommission('20'))), findsOneWidget);
      await tester.enterText(inDialog(find.byType(TextField)), '0');
      await save(tester);

      expect(added(), [
        const SetCommissionEvent(party: drivers, id: 12, percentage: 0),
      ]);
    });

    testWidgets('a search there is among the drivers', (tester) async {
      await pump(tester, party: drivers);

      await tester.enterText(find.byType(TextField), 'kar');
      await tester.pump(const Duration(milliseconds: 600));

      expect(added(), [
        const LoadCommissionsEvent(party: drivers, search: 'kar'),
      ]);
    });

    testWidgets('no driver: says so', (tester) async {
      await pump(
        tester,
        party: drivers,
        state: const CommissionsState(status: CommissionsStatus.loaded),
      );

      expect(find.text(en.noDriversFound), findsOneWidget);
    });
  });

  group('the drivers\' weight limits', () {
    const weights = CommissionParty.driverWeights;
    final scooter = CommissionModel.fromJson(weightLimitJson(), weights);
    final car = CommissionModel.fromJson(
      weightLimitJson(id: 13, name: 'Samir', own: 60, effective: 60),
      weights,
    );

    Future<void> pumpWeights(WidgetTester tester) => pump(
      tester,
      party: weights,
      state: CommissionsState(
        status: CommissionsStatus.loaded,
        items: [scooter, car],
        globalPercentage: 15,
      ),
    );

    testWidgets('each driver: the general limit or their own, in kilograms', (
      tester,
    ) async {
      await pumpWeights(tester);

      expect(find.text(en.driverWeightLimits), findsOneWidget);
      expect(find.text(en.driverWeightLimitsHelp), findsOneWidget);
      expect(find.text(en.searchDriversByName), findsOneWidget);
      expect(find.text(en.weightLimitGeneral('15')), findsOneWidget);
      expect(find.text(en.weightLimitOwn('60')), findsOneWidget);
      expect(find.textContaining('%'), findsNothing);
    });

    testWidgets('one of their own is set, then the general one again', (
      tester,
    ) async {
      await pumpWeights(tester);
      await open(tester, 'Karim');
      expect(
        inDialog(find.text(en.useGeneralWeightLimit('15'))),
        findsOneWidget,
      );
      await tester.tap(inDialog(find.byType(Switch)));
      await tester.pumpAndSettle();
      expect(inDialog(find.text(en.weightLimitLabel)), findsOneWidget);
      await tester.enterText(inDialog(find.byType(TextField)), '40');
      await save(tester);

      await open(tester, 'Samir');
      await tester.tap(inDialog(find.byType(Switch)));
      await tester.pumpAndSettle();
      await save(tester);

      expect(added(), [
        const SetCommissionEvent(party: weights, id: 12, percentage: 40),
        const SetCommissionEvent(party: weights, id: 13),
      ]);
    });

    testWidgets('takes whole kilograms, from 1 to 1000', (tester) async {
      await pumpWeights(tester);
      for (final (typed, isTaken) in [
        ('', false),
        ('0', false),
        ('2,5', false),
        ('1001', false),
        ('1', true),
        ('1000', true),
      ]) {
        await open(tester, 'Samir');
        await tester.enterText(inDialog(find.byType(TextField)), typed);
        await save(tester);

        expect(
          find.text(en.weightLimitInvalid),
          isTaken ? findsNothing : findsOneWidget,
          reason: '"$typed"',
        );
        if (!isTaken) {
          await tester.tap(inDialog(find.text(en.cancel)));
          await tester.pumpAndSettle();
        }
      }
      expect(added(), [
        const SetCommissionEvent(party: weights, id: 13, percentage: 1),
        const SetCommissionEvent(party: weights, id: 13, percentage: 1000),
      ]);
    });
  });

  group('a rate', () {
    testWidgets('of its own, typed the French way', (tester) async {
      await pump(tester);
      await open(tester, 'Le Tajine Bleu');

      final field = tester.widget<TextField>(inDialog(find.byType(TextField)));
      expect(field.controller!.text, '12.5');

      await tester.enterText(inDialog(find.byType(TextField)), '7,5');
      await save(tester);

      expect(added(), [
        const SetCommissionEvent(party: restaurants, id: 6, percentage: 7.5),
      ]);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('0 is kept: no commission at all', (tester) async {
      await pump(tester);
      await open(tester, 'Chez Zoubida');

      expect(
        tester.widget<Switch>(inDialog(find.byType(Switch))).value,
        isFalse,
      );
      await save(tester);

      expect(added(), [
        const SetCommissionEvent(party: restaurants, id: 5, percentage: 0),
      ]);
    });

    testWidgets('the global one again: its switch, and null is sent', (
      tester,
    ) async {
      await pump(tester);
      await open(tester, 'Le Tajine Bleu');

      expect(inDialog(find.text(en.useGlobalCommission('10'))), findsOneWidget);
      await tester.tap(inDialog(find.byType(Switch)));
      await tester.pumpAndSettle();
      expect(inDialog(find.byType(TextField)), findsNothing);
      await save(tester);

      expect(added(), [const SetCommissionEvent(party: restaurants, id: 6)]);
    });

    testWidgets('a restaurant on the global rate gets one of its own', (
      tester,
    ) async {
      await pump(tester);
      await open(tester, 'Pizzeria Le Phare');

      expect(inDialog(find.byType(TextField)), findsNothing);
      await tester.tap(inDialog(find.byType(Switch)));
      await tester.pumpAndSettle();
      await tester.enterText(inDialog(find.byType(TextField)), '5');
      await save(tester);

      expect(added(), [
        const SetCommissionEvent(party: restaurants, id: 4, percentage: 5),
      ]);
    });

    for (final wrong in ['101', '-1', 'abc', '']) {
      testWidgets('"$wrong" is no percentage: refused, and said why', (
        tester,
      ) async {
        await pump(tester);
        await open(tester, 'Le Tajine Bleu');

        await tester.enterText(inDialog(find.byType(TextField)), wrong);
        await save(tester);

        expect(find.text(en.commissionPercentInvalid), findsOneWidget);
        expect(find.byType(AlertDialog), findsOneWidget);
        verifyNever(() => commissions.add(any()));
      });
    }

    testWidgets('cancelled, nothing is sent', (tester) async {
      await pump(tester);
      await open(tester, 'Le Tajine Bleu');

      await tester.tap(inDialog(find.text(en.cancel)));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      verifyNever(() => commissions.add(any()));
    });

    testWidgets('while one is sent, its row waits', (tester) async {
      // Its spinner turns: the page never settles
      await pump(tester, state: loaded.copyWith(busyId: 4), settle: false);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.text('Pizzeria Le Phare'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('a refusal is said in the manager\'s language, once', (
      tester,
    ) async {
      await pump(tester, locale: const Locale('fr'));

      states.add(loaded.copyWith(actionFailure: 'Network connection error'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text(fr.errorConnectionError), findsOneWidget);
      expect(added(), [const ClearCommissionFailureEvent()]);
      expect(find.text('Chez Zoubida'), findsOneWidget);
    });
  });

  group('the list', () {
    testWidgets('a name searched is asked once the typing stops', (
      tester,
    ) async {
      await pump(tester);

      await tester.enterText(find.byType(TextField), 'ta');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(find.byType(TextField), 'tajine ');
      await tester.pump(const Duration(milliseconds: 600));

      expect(added(), [
        const LoadCommissionsEvent(party: restaurants, search: 'tajine'),
      ]);
    });

    testWidgets('a short page with more behind asks for the next one', (
      tester,
    ) async {
      await pump(tester, state: loaded.copyWith(lastPage: 2));

      expect(added(), [
        const LoadCommissionsEvent(party: restaurants, page: 2),
      ]);
    });

    testWidgets('no restaurant: says so', (tester) async {
      await pump(
        tester,
        state: const CommissionsState(status: CommissionsStatus.loaded),
      );

      expect(find.text(en.noRestaurantsFound), findsOneWidget);
    });

    testWidgets('that cannot be read: says why, and tries again', (
      tester,
    ) async {
      await pump(
        tester,
        party: drivers,
        state: const CommissionsState(
          status: CommissionsStatus.error,
          errorMessage: 'Network connection error',
        ),
      );

      expect(find.text(en.errorConnectionError), findsOneWidget);
      await tester.tap(find.text(en.retry));
      await tester.pump();

      expect(added(), [const LoadCommissionsEvent(party: drivers)]);
    });
  });

  testWidgets('can be read in dark mode, and its dialog', (tester) async {
    await pump(tester, themeMode: ThemeMode.dark);
    expectReadable(tester);

    await open(tester, 'Le Tajine Bleu');
    expectReadable(tester);
  });

  for (final party in CommissionParty.values) {
    for (final locale in const [Locale('fr'), Locale('ar')]) {
      testWidgets('the ${party.name}\' page fits a phone in '
          '${locale.languageCode}', (tester) async {
        await pump(tester, party: party, locale: locale);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Pizzeria Le Phare'));
        await tester.pumpAndSettle();
        await tester.tap(inDialog(find.byType(Switch)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
