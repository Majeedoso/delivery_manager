import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' show Left, Right;
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/services/notification_service.dart';
import 'package:delivery_manager/core/utils/app_navigator.dart';
import 'package:delivery_manager/core/utils/enums.dart';
import 'package:delivery_manager/features/auth/domain/entities/user.dart';
import 'package:delivery_manager/features/auth/presentation/controller/auth_bloc.dart';
import 'package:delivery_manager/features/auth/presentation/controller/auth_state.dart';
import 'package:delivery_manager/features/bank/domain/repositories/base_bank_repository.dart';
import 'package:delivery_manager/features/bank/domain/usecases/get_transactions_usecase.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_event.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_state.dart';
import 'package:delivery_manager/features/home/presentation/screens/main_screen.dart';
import 'package:delivery_manager/features/messages/domain/entities/conversation.dart';
import 'package:delivery_manager/features/messages/domain/usecases/messages_usecases.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart';

import '../../helpers/fakes.dart';
import '../../helpers/locator.dart';
import '../../helpers/platform.dart';
import '../../helpers/pump.dart';
import '../../helpers/readable.dart';
import '../../helpers/routes.dart';

/// The manager's home: a door to each part of the app, while signed in.
void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  late MockAuthBloc auth;
  late StreamController<AuthState> states;

  const signedIn = AuthState(
    requestState: RequestState.loaded,
    user: User(
      id: 1,
      name: 'Karim Haddad',
      email: 'karim@example.dz',
      phone: '0550123456',
      role: UserRole.manager,
      status: 'active',
    ),
    isAuthenticated: true,
  );

  late MockGetTransactionsUseCase payments;
  late MockGetConversationsUseCase conversations;
  late MockCatalogSyncBloc checks;
  late StreamController<CatalogSyncState> checksStates;

  void unread(int number) => when(() => conversations(1)).thenAnswer(
    (_) async => Right(
      ConversationsPage(
        conversations: const [],
        unread: number,
        hasMore: false,
      ),
    ),
  );

  void waiting(int number) => when(() => payments(any())).thenAnswer(
    (_) async => Right(
      PaginatedTransactions(
        transactions: const [],
        currentPage: 1,
        totalPages: 1,
        hasMore: false,
        total: number,
      ),
    ),
  );

  setUpAll(registerFallbacks);

  setUp(() {
    auth = MockAuthBloc();
    states = StreamController<AuthState>.broadcast();
    registerUseCase<GetTransactionsUseCase>(
      payments = MockGetTransactionsUseCase(),
    );
    waiting(0);
    registerUseCase<GetConversationsUseCase>(
      conversations = MockGetConversationsUseCase(),
    );
    unread(0);
    checksStates = StreamController<CatalogSyncState>.broadcast();
    registerService<CatalogSyncBloc>(checks = MockCatalogSyncBloc());
    whenListen(
      checks,
      checksStates.stream,
      initialState: const CatalogSyncState(),
    );
  });

  tearDown(() {
    states.close();
    checksStates.close();
  });

  Future<void> pump(
    WidgetTester tester, {
    AuthState state = signedIn,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
    RouteLog? routes,
  }) {
    whenListen(auth, states.stream, initialState: state);
    return pumpPage(
      tester,
      const MainScreen(),
      locale: locale,
      themeMode: themeMode,
      routes: routes,
      blocs: [BlocProvider<AuthBloc>.value(value: auth)],
    );
  }

  testWidgets('each door opens its part of the app', (tester) async {
    final routes = RouteLog();
    await pump(tester, routes: routes);

    for (final (door, route) in [
      (en.bank, AppRoutes.bank),
      (en.statistics, AppRoutes.statistics),
      // The messages with the other apps (the owner's ask, 2027-01-01)
      (en.messages, AppRoutes.messages),
      // Every order (the owner's ask, 2026-12-09)
      (en.orders, AppRoutes.orders),
      (en.coupons, AppRoutes.coupons),
      // Advertising campaigns (the owner's ask, 2026-12-09)
      (en.campaigns, AppRoutes.campaigns),
      // The products the shops choose from (the owner's ask, 2026-12-23)
      (en.catalog, AppRoutes.catalog),
      // Those products checked in the shops (the owner's plan, 2027-01-02)
      (en.scan, AppRoutes.scan),
      // The other apps Online, Offline or Preview (the owner's ask, 2026-12-25)
      (en.appsStatus, AppRoutes.appsStatus),
      // The pictures of the customer's home (the owner's ask, 2026-12-24)
      (en.kinds, AppRoutes.kinds),
      // The restaurants and stores hidden from customers (the owner's ask, 2026-12-25)
      (en.placesTitle, AppRoutes.places),
      (en.userManagement, AppRoutes.users),
      (en.dashboard, AppRoutes.dashboard),
      // Decision 4 of manager_suite_report.md: no page for them
      (en.deliveryAreas, AppRoutes.deliveryAreas),
      (en.profile, AppRoutes.profile),
      (en.settings, AppRoutes.settings),
      (en.aboutApp, AppRoutes.about),
    ]) {
      await tester.ensureVisible(find.text(door));
      await tester.pumpAndSettle();
      await tester.tap(find.text(door));
      await tester.pumpAndSettle();

      expect(routes.last.name, route, reason: door);
      navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
    }
  });

  // The owner's ask, 2026-12-24: what goes together in one place
  testWidgets('the doors stand under their titles', (tester) async {
    await pump(tester);

    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    final titles = [
      en.homeDailyWork,
      en.homeOffers,
      en.homePlaces,
      en.homePlatform,
      en.homeMyApp,
    ];
    for (final (index, doors) in [
      [en.orders, en.bank, en.statistics, en.messages],
      [en.coupons, en.campaigns],
      [en.placesTitle, en.kinds, en.catalog, en.scan],
      [en.userManagement, en.deliveryAreas, en.dashboard, en.appsStatus],
      [en.profile, en.settings, en.aboutApp],
    ].indexed) {
      for (final door in doors) {
        expect(top(door), greaterThan(top(titles[index])), reason: door);
        if (index + 1 < titles.length) {
          expect(top(door), lessThan(top(titles[index + 1])), reason: door);
        }
      }
    }
  });

  // The owner's choice, 2026-12-31: nothing told the manager that a payment
  // waited for an answer
  Finder number(String text) =>
      find.descendant(of: find.byType(Badge), matching: find.text(text));

  group('the payments that wait', () {
    testWidgets('are counted on the Bank button', (tester) async {
      waiting(2);
      await pump(tester);

      expect(number('2'), findsOneWidget);
    });

    testWidgets('none: no number', (tester) async {
      await pump(tester);

      expect(number('0'), findsNothing);
    });

    testWidgets('are counted again on return, on a message, and when the app '
        'comes back', (tester) async {
      await pump(tester);

      waiting(1);
      NotificationService.announcePaymentMessage();
      await tester.pumpAndSettle();
      expect(number('1'), findsOneWidget);

      waiting(120);
      leaveAndComeBack(tester);
      await tester.pumpAndSettle();
      expect(number('99+'), findsOneWidget);

      await tester.tap(find.text(en.bank));
      await tester.pumpAndSettle();
      waiting(0);
      navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
      expect(
        tester.widgetList<Badge>(find.byType(Badge)).map(
          (badge) => badge.isLabelVisible,
        ),
        everyElement(isFalse),
      );
    });

    testWidgets('not read: the last number stays', (tester) async {
      waiting(2);
      await pump(tester);

      when(
        () => payments(any()),
      ).thenAnswer((_) async => const Left(ServerFailure('down')));
      leaveAndComeBack(tester);
      await tester.pumpAndSettle();

      expect(number('2'), findsOneWidget);
    });
  });

  // The owner's choice, 2027-01-01: an alert, and the number of answers not
  // read on the Messages button
  group('the answers not read', () {
    testWidgets('are counted on the Messages button, and said', (
      tester,
    ) async {
      unread(3);
      final semantics = tester.ensureSemantics();
      await pump(tester);

      final door = tester.getRect(
        find.ancestor(
          of: find.text(en.messages),
          matching: find.byType(InkWell),
        ),
      );
      expect(door.contains(tester.getCenter(number('3'))), isTrue);
      expect(
        find.bySemanticsLabel(RegExp('3 unread messages')),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('are counted again on a message', (tester) async {
      await pump(tester);
      unread(1);

      NotificationService.announcePaymentMessage();
      await tester.pumpAndSettle();

      expect(number('1'), findsOneWidget);
    });

    testWidgets('not counted: the last number stays', (tester) async {
      unread(3);
      await pump(tester);

      when(
        () => conversations(1),
      ).thenAnswer((_) async => const Left(ServerFailure('down')));
      leaveAndComeBack(tester);
      await tester.pumpAndSettle();

      expect(number('3'), findsOneWidget);
    });
  });

  group('the checks made in the shops', () {
    testWidgets('are counted on the Scan button until they are sent, as the '
        'home opens and on each return', (tester) async {
      await pump(tester);
      verify(() => checks.add(const SendChecksEvent())).called(1);
      checksStates.add(
        const CatalogSyncState(
          outbox: Outbox(
            waiting: 4,
            refused: [RefusedCheck(uuid: 'a', label: 'Cola', reason: 'No')],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(number('5'), findsOneWidget);

      checksStates.add(const CatalogSyncState());
      await tester.pumpAndSettle();
      expect(number('5'), findsNothing);

      leaveAndComeBack(tester);
      await tester.pumpAndSettle();
      verify(() => checks.add(const SendChecksEvent())).called(1);
    });

    testWidgets('need an Android phone', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      await pump(tester);
      expect(find.text(en.catalog), findsOneWidget);
      expect(find.text(en.scan), findsNothing);
      verifyNever(() => checks.add(any()));
      debugDefaultTargetPlatformOverride = null;
    });
  });

  testWidgets('asks once to show the alerts, the first time', (tester) async {
    permissions.statuses[Permission.notification] = PermissionStatus.denied;
    await pump(tester);
    expect(permissions.requested, [Permission.notification]);

    await tester.pumpWidget(const SizedBox());
    await pump(tester);
    expect(permissions.requested, hasLength(1), reason: 'refused is refused');
  });

  // M45: three doors were named in English whatever the language
  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('every door named in ${locale.languageCode}', (tester) async {
      final l10n = lookupAppLocalizations(locale);
      await pump(tester, locale: locale);

      for (final door in [
        l10n.orders,
        l10n.messages,
        l10n.coupons,
        l10n.campaigns,
        l10n.catalog,
        l10n.scan,
        l10n.appsStatus,
        l10n.kinds,
        l10n.placesTitle,
        l10n.userManagement,
        l10n.dashboard,
        l10n.deliveryAreas,
      ]) {
        expect(find.text(door), findsOneWidget, reason: door);
      }
      for (final english in [
        'Orders',
        'Coupons',
        'Campaigns',
        'Catalog',
        'Scan',
        'Apps status',
        'Kinds of places',
        'Restaurants & Stores',
        'User Management',
        'Platform settings',
        'Delivery Zones',
      ]) {
        if (english == l10n.coupons) continue; // French says "Coupons" too
        expect(find.text(english), findsNothing, reason: english);
      }
    });
  }

  testWidgets('signed out: back to the sign-in page', (tester) async {
    final routes = RouteLog();
    await pump(tester, routes: routes);

    states.add(
      const AuthState(
        requestState: RequestState.loaded,
        isAuthenticated: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(routes.last.name, AppRoutes.login);
  });

  testWidgets('no account read: says so', (tester) async {
    await pump(
      tester,
      state: const AuthState(requestState: RequestState.loading),
    );

    expect(find.text(en.noUserDataAvailable), findsOneWidget);
  });

  testWidgets('can be read in dark mode', (tester) async {
    await pump(tester, themeMode: ThemeMode.dark);

    expectReadable(tester);
  });

  for (final locale in const [Locale('en'), Locale('fr'), Locale('ar')]) {
    testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
      await pump(tester, locale: locale);

      expectWholeWords(tester);
      expect(tester.takeException(), isNull);
    });
  }
}
