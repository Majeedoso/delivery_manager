import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/utils/app_navigator.dart';
import 'package:delivery_manager/features/kinds/data/models/kind_model.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_bloc.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_event.dart';
import 'package:delivery_manager/features/kinds/presentation/controller/kinds_state.dart';
import 'package:delivery_manager/features/kinds/presentation/screens/kinds_screen.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/api_json.dart';
import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';
import '../../../../helpers/routes.dart';

/// The manager's Kinds page (the owner's ask, 2026-12-24): the pictures of
/// the customer's home, in its order; dragged to another place, switched on
/// or off, edited by a tap, added by the +.
void main() {
  late MockKindsBloc bloc;
  late StreamController<KindsState> states;
  final en = lookupAppLocalizations(const Locale('en'));

  final restaurants = KindModel.fromJson(kindJson());
  final stores = KindModel.fromJson(
    kindJson(
      id: 2,
      nameAr: 'المتاجر',
      nameFr: 'Magasins',
      nameEn: 'Stores',
      storeType: 'store',
      isActive: false,
      placesCount: 0,
    ),
  );

  KindsState listOf(
    List<Kind> kinds, {
    bool isSaving = false,
    String? actionFailure,
  }) => KindsState(
    status: KindsStatus.loaded,
    kinds: kinds,
    isSaving: isSaving,
    actionFailure: actionFailure,
  );

  setUpAll(registerFallbacks);

  setUp(() {
    bloc = MockKindsBloc();
    states = StreamController<KindsState>.broadcast();
  });

  tearDown(() => states.close());

  Future<void> pump(
    WidgetTester tester, {
    KindsState? state,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
    RouteLog? routes,
    bool settle = true,
  }) {
    whenListen(
      bloc,
      states.stream,
      initialState: state ?? listOf([restaurants, stores]),
    );
    return pumpPage(
      tester,
      const KindsScreen(),
      locale: locale,
      themeMode: themeMode,
      routes: routes,
      settle: settle,
      blocs: [BlocProvider<KindsBloc>.value(value: bloc)],
    );
  }

  /// The events the page added, oldest first (each read once).
  List<KindsEvent> added() =>
      verify(() => bloc.add(captureAny())).captured.cast<KindsEvent>();

  final switches = find.byType(Switch);

  /// Drags the first kind by its handle under the second.
  Future<void> dragFirstDown(WidgetTester tester) async {
    final drag = await tester.startGesture(
      tester.getCenter(find.byIcon(Icons.drag_handle).first),
    );
    await tester.pump();
    await drag.moveBy(const Offset(0, 60));
    await tester.pump();
    await drag.moveBy(const Offset(0, 60));
    await tester.pumpAndSettle();
    await drag.up();
    await tester.pumpAndSettle();
  }

  testWidgets('it opens on every kind: its name, its places, its switch', (
    tester,
  ) async {
    await pump(tester);

    expect(added(), [const LoadKindsEvent()]);
    expect(find.text(en.kinds), findsOneWidget);
    expect(find.text(en.kindsHint), findsOneWidget);
    expect(find.text('Restaurants'), findsOneWidget);
    expect(find.text('7 places'), findsOneWidget);
    expect(find.text('Stores'), findsOneWidget);
    expect(find.text('No place yet'), findsOneWidget);
    expect(tester.widgetList<Switch>(switches).map((one) => one.value), [
      true,
      false,
    ]);
  });

  testWidgets('its switch hides a kind or shows it', (tester) async {
    await pump(tester);
    added();

    await tester.tap(switches.first);
    await tester.tap(switches.last);

    expect(added(), const [
      SaveKindEvent(KindDraft(id: 1, isActive: false)),
      SaveKindEvent(KindDraft(id: 2, isActive: true)),
    ]);
  });

  testWidgets('its handle drags it to another place', (tester) async {
    await pump(tester);
    added();

    await dragFirstDown(tester);

    expect(added(), const [MoveKindEvent(0, 1)]);
  });

  testWidgets('while a change is on its way, nothing else can change', (
    tester,
  ) async {
    await pump(tester, state: listOf([restaurants, stores], isSaving: true));
    added();

    expect(
      tester.widgetList<Switch>(switches).map((one) => one.onChanged),
      everyElement(isNull),
    );
    await dragFirstDown(tester);
    verifyNever(() => bloc.add(any()));
  });

  testWidgets('a refusal is said, and the list stays', (tester) async {
    await pump(tester);

    states.add(
      listOf([restaurants], actionFailure: 'At least one must stay visible'),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('At least one must stay visible'), findsOneWidget);
    expect(find.text('Restaurants'), findsOneWidget);
  });

  testWidgets('a tap opens its form, the + an empty one', (tester) async {
    final routes = RouteLog();
    await pump(tester, routes: routes);

    await tester.tap(find.text('Stores'));
    await tester.pumpAndSettle();
    expect(routes.last.name, AppRoutes.kind);
    expect(routes.last.arguments, stores);
    navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(routes.last.name, AppRoutes.kind);
    expect(routes.last.arguments, isNull);
  });

  testWidgets('the form closed with the list it saved: it is shown', (
    tester,
  ) async {
    await pump(tester, routes: RouteLog());
    added();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    navigatorKey.currentState!.pop(<Kind>[restaurants, stores]);
    await tester.pumpAndSettle();

    expect(added(), [
      KindsSavedEvent([restaurants, stores]),
    ]);
  });

  testWidgets('the form left without saving changes nothing', (tester) async {
    await pump(tester, routes: RouteLog());
    added();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();

    verifyNever(() => bloc.add(any()));
  });

  testWidgets('not read: why, and Retry reads again', (tester) async {
    await pump(
      tester,
      state: const KindsState(
        status: KindsStatus.error,
        errorMessage: 'Server down',
      ),
    );
    added();

    await tester.tap(find.text(en.retry));
    expect(added(), [const LoadKindsEvent()]);
  });

  testWidgets('can be read in dark mode', (tester) async {
    await pump(tester, themeMode: ThemeMode.dark);

    expectReadable(tester);
  });

  for (final (locale, name) in const [
    (Locale('fr'), 'Magasins'),
    (Locale('ar'), 'المتاجر'),
  ]) {
    testWidgets('fits a phone in ${locale.languageCode}, each kind named in '
        'its language', (tester) async {
      final l10n = lookupAppLocalizations(locale);
      final long = KindModel.fromJson(
        kindJson(
          id: 3,
          nameAr: 'محلات المواد الغذائية والخضر',
          nameFr: 'Alimentation, fruits, légumes',
          placesCount: 1234,
        ),
      );
      await pump(tester, state: listOf([stores, long]), locale: locale);

      expect(find.text(name), findsOneWidget);
      expect(find.text(long.nameIn(locale.languageCode)), findsOneWidget);
      expect(find.text(l10n.kindsHint), findsOneWidget);
      expect(find.text(l10n.placesCount(0)), findsOneWidget);
    });
  }
}
