import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:delivery_manager/core/utils/enums.dart';
import 'package:delivery_manager/core/utils/phone_text.dart';
import 'package:delivery_manager/features/coupons/presentation/screens/customer_picker_screen.dart';
import 'package:delivery_manager/features/users/data/models/user_management_model.dart';
import 'package:delivery_manager/features/users/domain/entities/managed_user.dart';
import 'package:delivery_manager/features/users/presentation/controller/users_bloc.dart';
import 'package:delivery_manager/features/users/presentation/controller/users_event.dart';
import 'package:delivery_manager/features/users/presentation/controller/users_state.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/api_json.dart';
import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/readable.dart';

/// The one customer a coupon is for: the customers' accounts, searched by
/// name or phone, 10 at a time as scrolled; a tap gives one back.
void main() {
  late MockUsersBloc users;
  late StreamController<UsersState> states;
  final fr = lookupAppLocalizations(const Locale('fr'));

  ManagedUser customer(int id, String name, {String phone = '0555000111'}) =>
      UserManagementModel.fromJson(
        managedUserJson(
          id: id,
          name: name,
          email: 'c$id@example.dz',
          phone: phone,
          role: 'customer',
          status: 'active',
        ),
      );

  final amina = customer(52, 'Amina Saidi');
  final karim = customer(53, 'Karim Belkacem', phone: '0661234567');

  UsersState loaded(List<ManagedUser> list, {bool hasMorePages = false}) =>
      UsersState(
        requestState: RequestState.loaded,
        users: list,
        hasMorePages: hasMorePages,
        selectedRole: UserRole.customer,
      );

  setUpAll(registerFallbacks);

  setUp(() {
    users = MockUsersBloc();
    states = StreamController<UsersState>.broadcast();
    addTearDown(states.close);
  });

  /// Opens the picker as the coupon form does; its result is what it pops.
  Future<Future<Object?>> open(
    WidgetTester tester, {
    UsersState? state,
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) {
    whenListen(
      users,
      states.stream,
      initialState: state ?? loaded([amina, karim]),
    );
    return pumpOpener<Object>(
      tester,
      (context) => Navigator.push<Object>(
        context,
        MaterialPageRoute(
          builder: (_) => BlocProvider<UsersBloc>.value(
            value: users,
            child: const CustomerPickerScreen(),
          ),
        ),
      ),
      locale: locale,
      themeMode: themeMode,
    );
  }

  List<UsersEvent> added() =>
      verify(() => users.add(captureAny())).captured.cast<UsersEvent>();

  testWidgets('a tap gives the customer back, with their phone', (
    tester,
  ) async {
    final result = await open(tester);

    expect(find.text(phoneText('0661234567')), findsOneWidget);
    await tester.tap(find.text('Amina Saidi'));
    await tester.pumpAndSettle();

    expect(await result, (id: 52, name: 'Amina Saidi', phone: '0555000111'));
  });

  testWidgets('searches once the typing stops', (tester) async {
    await open(tester);

    await tester.enterText(find.byType(TextField), 'ami');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byType(TextField), 'amina');
    await tester.pump(const Duration(milliseconds: 499));
    verifyNever(() => users.add(any()));
    await tester.pump(const Duration(milliseconds: 1));

    expect((added().single as SearchUsersEvent).query, 'amina');
  });

  testWidgets('a short page with more behind asks for the next one', (
    tester,
  ) async {
    await open(tester, state: loaded([amina], hasMorePages: true));

    expect(added().whereType<LoadMoreUsersEvent>(), hasLength(1));
  });

  testWidgets('the end of a long list asks for the next page once', (
    tester,
  ) async {
    // More than two screens of rows: the next page is not asked at once
    final many = [for (var id = 60; id < 85; id++) customer(id, 'Client $id')];
    await open(tester, state: loaded(many, hasMorePages: true));
    verifyNever(() => users.add(any()));

    await tester.fling(find.byType(ListView), const Offset(0, -4000), 3000);
    await tester.pumpAndSettle();
    await tester.fling(find.byType(ListView), const Offset(0, -4000), 3000);
    await tester.pumpAndSettle();

    expect(added().whereType<LoadMoreUsersEvent>(), hasLength(1));
  });

  testWidgets('nobody found, it says so', (tester) async {
    await open(tester, state: loaded([]));

    expect(find.text('No customers found'), findsOneWidget);
  });

  testWidgets('could not be read: why, in the manager\'s language, and a '
      'retry', (tester) async {
    await open(
      tester,
      locale: const Locale('fr'),
      state: const UsersState(
        requestState: RequestState.error,
        errorMessage: 'Network connection error',
      ),
    );

    expect(find.text(fr.errorConnectionError), findsOneWidget);
    await tester.tap(find.text(fr.retry));
    await tester.pump();

    expect(added().whereType<LoadUsersEvent>(), hasLength(1));
  });

  testWidgets('can be read in dark mode', (tester) async {
    await open(tester, themeMode: ThemeMode.dark);
    expectReadable(tester);
  });

  for (final locale in const [Locale('fr'), Locale('ar')]) {
    testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
      await open(tester, locale: locale);
      expect(tester.takeException(), isNull);
    });
  }
}
