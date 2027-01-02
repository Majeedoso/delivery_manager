import 'dart:async';
import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/services/notification_service.dart';
import 'package:delivery_manager/core/utils/app_navigator.dart';
import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:delivery_manager/features/auth/data/datasource/auth_remote_data_source.dart';
import 'package:delivery_manager/features/auth/domain/repository/base_token_repository.dart';
import 'package:delivery_manager/features/localization/domain/entities/language.dart';
import 'package:delivery_manager/features/localization/domain/repository/base_localization_repository.dart';
import 'package:fake_async/fake_async.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart';

import '../../helpers/fakes.dart';
import '../../helpers/locator.dart';
import '../../helpers/platform.dart';
import '../../helpers/pump.dart';
import '../../helpers/routes.dart';

/// The manager is told of the payments to confirm and of the answers to the
/// messages, and of nothing else. The phone's FCM token is kept known to the server: sent after a sign-in, on
/// every return to the app and when Firebase changes it. The service
/// throttles itself: one send at a time, at most one every 30
/// seconds, three tries when the network fails.
void main() {
  late MockTokenRepository tokens;
  late MockAuthRemoteDataSource api;
  late int tokenReads;

  // Real FCM tokens are long; the service logs their first 20 characters.
  const fcmToken = 'fcm-device-1:APA91bHPRgkF3JUikC4ENAHEeMrd41Zxv3hVZjC9KtT8';

  setUp(() {
    tokens = MockTokenRepository();
    api = MockAuthRemoteDataSource();
    tokenReads = 0;
    when(() => tokens.getToken()).thenAnswer((_) async => const Right('abc'));
    when(() => api.updateFcmToken(any())).thenAnswer((_) async {});
    registerService<BaseTokenRepository>(tokens);
    registerService<BaseAuthRemoteDataSource>(api);
    NotificationService.fetchFcmToken = () async {
      tokenReads++;
      return fcmToken;
    };
  });

  group('sending the token', () {
    test('a signed-in manager\'s token is sent', () async {
      await NotificationService.sendTokenToServer();

      verify(() => api.updateFcmToken(fcmToken)).called(1);
    });

    test('nothing is sent before login', () async {
      when(() => tokens.getToken()).thenAnswer((_) async => const Right(null));

      await NotificationService.sendTokenToServer();

      verifyNever(() => api.updateFcmToken(any()));
    });

    test('nothing is sent when the phone has no FCM token', () async {
      NotificationService.fetchFcmToken = () async => null;

      await NotificationService.sendTokenToServer();

      verifyNever(() => api.updateFcmToken(any()));
    });

    test('nothing is sent when the saved login cannot be read', () async {
      when(
        () => tokens.getToken(),
      ).thenAnswer((_) async => const Left(CacheFailure('keystore')));

      await NotificationService.sendTokenToServer();

      verifyNever(() => api.updateFcmToken(any()));
    });

    test('nothing is sent when Firebase cannot give a token', () async {
      NotificationService.fetchFcmToken = () async =>
          throw StateError('no Google Play services');

      await NotificationService.sendTokenToServer();

      verifyNever(() => api.updateFcmToken(any()));
    });

    test('the FCM token is read once, then reused', () {
      fakeAsync((async) {
        NotificationService.sendTokenToServer();
        async.elapse(const Duration(seconds: 30));
        NotificationService.sendTokenToServer();
        async.flushMicrotasks();

        verify(() => api.updateFcmToken(fcmToken)).called(2);
        expect(tokenReads, 1);
        expect(NotificationService.fcmToken, fcmToken);
      });
    });
  });

  group('the 30-second cooldown', () {
    test('a second send within 30 seconds is skipped', () {
      fakeAsync((async) {
        NotificationService.sendTokenToServer();
        async.flushMicrotasks();

        async.elapse(const Duration(seconds: 29));
        NotificationService.sendTokenToServer();
        async.flushMicrotasks();
        verify(() => api.updateFcmToken(fcmToken)).called(1);

        async.elapse(const Duration(seconds: 1));
        NotificationService.sendTokenToServer();
        async.flushMicrotasks();
        verify(() => api.updateFcmToken(fcmToken)).called(1);
      });
    });

    test('only one send runs at a time', () {
      fakeAsync((async) {
        final answer = Completer<void>();
        when(() => api.updateFcmToken(any())).thenAnswer((_) => answer.future);

        NotificationService.sendTokenToServer();
        async.flushMicrotasks();
        NotificationService.sendTokenToServer(); // e.g. login and resume at once
        async.flushMicrotasks();
        answer.complete();
        async.flushMicrotasks();

        verify(() => api.updateFcmToken(fcmToken)).called(1);
      });
    });

    test('a refreshed token is read anew and sent after the cooldown', () {
      fakeAsync((async) {
        NotificationService.sendTokenToServer();
        async.elapse(const Duration(seconds: 30));

        NotificationService.fetchFcmToken = () async => '$fcmToken-new';
        NotificationService.refreshAndSyncToken();
        async.flushMicrotasks();

        verify(() => api.updateFcmToken('$fcmToken-new')).called(1);
      });
    });

    test('a refresh Firebase refuses sends nothing, and does not throw', () {
      fakeAsync((async) {
        NotificationService.fetchFcmToken = () async =>
            throw StateError('no Google Play services');

        NotificationService.refreshAndSyncToken();
        async.flushMicrotasks();

        verifyNever(() => api.updateFcmToken(any()));
      });
    });
  });

  group('a failing network', () {
    test('a failed send is tried again after 2 and then 4 seconds', () {
      fakeAsync((async) {
        var attempts = 0;
        when(() => api.updateFcmToken(any())).thenAnswer((_) async {
          attempts++;
          if (attempts < 3) throw const NetworkException(message: 'offline');
        });

        NotificationService.sendTokenToServer();
        async.flushMicrotasks();
        expect(attempts, 1);

        async.elapse(const Duration(seconds: 2));
        expect(attempts, 2);
        async.elapse(const Duration(seconds: 3));
        expect(attempts, 2, reason: 'the second pause is 4 seconds');
        async.elapse(const Duration(seconds: 1));
        expect(attempts, 3);
      });
    });

    test('three failures give up, and the next send may try at once', () {
      fakeAsync((async) {
        var attempts = 0;
        when(() => api.updateFcmToken(any())).thenAnswer((_) async {
          attempts++;
          throw const NetworkException(message: 'offline');
        });

        NotificationService.sendTokenToServer();
        async.elapse(const Duration(minutes: 1));
        expect(attempts, 3);

        NotificationService.sendTokenToServer();
        async.flushMicrotasks();
        expect(
          attempts,
          4,
          reason: 'a failed send must not start the 30-second cooldown',
        );
        async.elapse(const Duration(minutes: 1));
      });
    });
  });

  group('the start of the service', () {
    // The app's start runs it when the manager has allowed notifications;
    // the home asks, once
    late int attached;

    setUp(() {
      attached = 0;
      NotificationService.attachToFirebase = () async => attached++;
    });

    test('with notifications already allowed, the app\'s start reads the '
        'token and listens for its changes', () async {
      await NotificationService.initialize();

      expect(NotificationService.isStarted, isTrue);
      expect(NotificationService.fcmToken, fcmToken);
      expect((tokenReads, attached), (1, 1));
    });

    test('nothing is sent at the start: nobody has signed in yet', () async {
      await NotificationService.initialize();

      verifyNever(() => api.updateFcmToken(any()));
    });

    test('not allowed: nothing starts', () async {
      permissions.statuses[Permission.notification] = PermissionStatus.denied;

      await NotificationService.initialize();

      expect(NotificationService.isStarted, isFalse);
      expect((tokenReads, attached), (0, 0));
      expect(await NotificationService.areNotificationsEnabled(), isFalse);
    });
  });

  // FirebaseNotificationService::notifyPaymentToConfirm (the owner's choice,
  // 2026-12-31: the manager was told nothing). The server's side is pinned by
  // tests/Feature/Manager/ManagerIsNotNotifiedTest.php
  RemoteMessage payment(
    int id, {
    String title = '💵 Payment to confirm',
    String body = '500.00 DZD\nFrom: Karim Benali\nConfirm it in the bank',
    String type = 'payment_to_confirm',
  }) => RemoteMessage(
    messageId: 'msg-$type-$id',
    notification: RemoteNotification(
      title: title,
      body: body,
      android: AndroidNotification(tag: 'payment_$id'),
    ),
    data: {
      'transaction_id': '$id',
      'action': 'open_bank',
      'type': type,
      'notification_type': type,
    },
  );
  const other = RemoteMessage(messageId: 'other', data: {'type': 'promo'});

  // FirebaseNotificationService::notifyManagersMessage (the owner's choice,
  // 2027-01-01: an alert when someone answers)
  RemoteMessage answer(int id, {int from = 12, String name = 'Karim B.'}) =>
      RemoteMessage(
        messageId: 'msg-message-$id',
        notification: RemoteNotification(
          title: '💬 New message',
          body: "From a driver\nFrom: $name\nI can't work tomorrow",
          android: AndroidNotification(tag: 'message_$id'),
        ),
        data: {
          'action': 'open_messages',
          'type': 'message',
          'user_id': '$from',
          'name': name,
          'app': 'driver',
        },
      );

  // M7: an app creates the channels the server names for it, and no other
  test('the phone gets one alert category, in the app\'s language, with the '
      'phone\'s own sound', () async {
    final localization = _MockLocalization();
    when(localization.getCurrentLanguage).thenAnswer(
      (_) async => Right(
        Language.supportedLanguages.firstWhere((one) => one.code == 'fr'),
      ),
    );
    registerService<BaseLocalizationRepository>(localization);

    await NotificationService.initialize();

    final channel = localNotifications.channels.values.single;
    expect((channel.id, channel.name), ('payments', 'Paiements et messages'));
    expect(channel.importance, Importance.high);
    expect((channel.playSound, channel.sound), (true, null));
    expect(packedSounds(), isEmpty);
  });

  group('a payment\'s message while the app is open', () {
    late StreamController<RemoteMessage> messages;
    late int told;

    setUp(() async {
      told = 0;
      messages = StreamController<RemoteMessage>.broadcast();
      final heard = NotificationService.paymentMessages.listen((_) => told++);
      addTearDown(heard.cancel);
      addTearDown(messages.close);
      await NotificationService.listenForeground(messages.stream);
    });

    test('is shown, its first line alone until it is opened, and told to the '
        'page on top', () async {
      messages.add(payment(5));
      await pumpEventQueue();

      final shown = localNotifications.shown.single;
      expect(shown.title, '💵 Payment to confirm');
      expect(shown.body, '500.00 DZD');
      expect(
        shown.bigText,
        '500.00 DZD\nFrom: Karim Benali\nConfirm it in the bank',
      );
      expect((shown.channel, shown.sound), ('payments', null));
      expect(told, 1);
    });

    test('taken back, it takes the place of its request, one Android drew '
        'too', () async {
      messages
        ..add(payment(5))
        ..add(
          payment(5, title: '↩️ Payment taken back', type: 'payment_withdrawn'),
        )
        ..add(payment(6));
      await pumpEventQueue();

      final [asked, takenBack, another] = localNotifications.shown;
      expect((takenBack.tag, takenBack.id), (asked.tag, asked.id));
      expect(another.id, isNot(asked.id));
      // Firebase gives its own rows the number 0
      expect(
        localNotifications.cancelled,
        contains((id: 0, tag: 'payment_5')),
      );
      expect(told, 3);
    });

    test('an answer to a message too', () async {
      messages.add(answer(3));
      await pumpEventQueue();

      final shown = localNotifications.shown.single;
      expect((shown.title, shown.body), ('💬 New message', 'From a driver'));
      expect(shown.bigText, contains("\nI can't work tomorrow"));
      expect(told, 1);
    });

    test('about anything else is left alone', () async {
      messages.add(other);
      await pumpEventQueue();

      expect(localNotifications.shown, isEmpty);
      expect(told, 0);
    });
  });

  group('a tap opens the payments that wait', () {
    late RouteLog routes;
    late StreamController<RemoteMessage> taps;

    Future<void> openApp(WidgetTester tester, {String? on}) async {
      routes = RouteLog();
      taps = StreamController<RemoteMessage>.broadcast();
      addTearDown(taps.close);
      await pumpPage(tester, const SizedBox(), routes: routes);
      if (on != null) {
        navigatorKey.currentState!.pushNamed(on);
        await tester.pumpAndSettle();
      }
      await NotificationService.listenForTaps(taps.stream);
    }

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    void expectPaymentsOverTheHome() {
      expect(
        routes.names,
        containsAllInOrder([AppRoutes.main, AppRoutes.bankArchive]),
      );
      expect(routes.last.arguments, 'pending');
    }

    testWidgets('on one the phone showed', (tester) async {
      await openApp(tester, on: AppRoutes.statistics);

      taps
        ..add(payment(5))
        ..add(payment(5));
      await settle(tester);

      expectPaymentsOverTheHome();
      expect(
        routes.names.where((name) => name == AppRoutes.bankArchive),
        hasLength(1),
      );
    });

    testWidgets('on one the app showed', (tester) async {
      await openApp(tester, on: AppRoutes.main);
      await NotificationService.initialize();

      localNotifications.onTap!(
        const NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotification,
        ),
      );
      await settle(tester);

      expectPaymentsOverTheHome();
    });

    testWidgets('while the app starts: once the home is there', (
      tester,
    ) async {
      await openApp(tester, on: AppRoutes.splash);

      taps.add(payment(5));
      await settle(tester);
      expect(routes.names, isNot(contains(AppRoutes.bankArchive)));

      navigatorKey.currentState!.pushReplacementNamed(AppRoutes.main);
      await settle(tester);
      expectPaymentsOverTheHome();
    });

    testWidgets('not on anything else', (tester) async {
      await openApp(tester, on: AppRoutes.main);

      taps.add(other);
      await settle(tester);

      expect(routes.names.last, AppRoutes.main);
    });
  });

  group('a tap on an answer opens that person\'s conversation', () {
    const karim = (id: 12, name: 'Karim B.', app: ManagedApp.driver);
    late RouteLog routes;
    late StreamController<RemoteMessage> taps;

    Future<void> openApp(
      WidgetTester tester, {
      required String on,
      Object? arguments,
    }) async {
      routes = RouteLog();
      taps = StreamController<RemoteMessage>.broadcast();
      addTearDown(taps.close);
      await pumpPage(tester, const SizedBox(), routes: routes);
      navigatorKey.currentState!.pushNamed(on, arguments: arguments);
      await tester.pumpAndSettle();
      await NotificationService.listenForTaps(taps.stream);
    }

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    void expectConversationOverTheHome() {
      expect(
        routes.names,
        containsAllInOrder([AppRoutes.main, AppRoutes.conversation]),
      );
      expect(routes.last.arguments, karim);
    }

    testWidgets('on one the phone showed', (tester) async {
      await openApp(tester, on: AppRoutes.statistics);

      taps.add(answer(3));
      await settle(tester);

      expectConversationOverTheHome();
    });

    testWidgets('on one the app showed', (tester) async {
      await openApp(tester, on: AppRoutes.main);
      await NotificationService.initialize();
      final messages = StreamController<RemoteMessage>.broadcast();
      addTearDown(messages.close);
      await NotificationService.listenForeground(messages.stream);
      messages.add(answer(3));
      await tester.pump();
      await tester.pump();

      localNotifications.onTap!(
        NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotification,
          payload: localNotifications.shown.single.payload,
        ),
      );
      await settle(tester);

      expectConversationOverTheHome();
    });

    testWidgets('already open on top, it stays: words being typed are kept', (
      tester,
    ) async {
      // As the list names them: the alert may say another name
      await openApp(
        tester,
        on: AppRoutes.conversation,
        arguments: (id: 12, name: 'Karim Benali', app: ManagedApp.driver),
      );

      taps.add(answer(3));
      await settle(tester);
      expect(routes.names, ['/', AppRoutes.conversation]);

      taps.add(answer(4, from: 13, name: 'Lina'));
      await settle(tester);
      expect(routes.names.last, AppRoutes.conversation);
      expect(
        routes.last.arguments,
        (id: 13, name: 'Lina', app: ManagedApp.driver),
      );
    });

    testWidgets('from an app this one does not know: the messages', (
      tester,
    ) async {
      await openApp(tester, on: AppRoutes.main);

      taps.add(
        const RemoteMessage(
          messageId: 'msg-9',
          data: {
            'action': 'open_messages',
            'user_id': '12',
            'name': 'Karim B.',
            'app': 'pharmacy',
          },
        ),
      );
      await settle(tester);

      expect(routes.names.last, AppRoutes.messages);
    });

    test('what the app shows carries whom it is from', () async {
      final messages = StreamController<RemoteMessage>.broadcast();
      addTearDown(messages.close);
      await NotificationService.listenForeground(messages.stream);

      messages.add(answer(3));
      await pumpEventQueue();

      expect(
        jsonDecode(localNotifications.shown.single.payload!),
        containsPair('user_id', '12'),
      );
    });
  });

  group('the question', () {
    setUp(
      () => permissions.statuses[Permission.notification] =
          PermissionStatus.denied,
    );

    test('allowed, the alerts start at once, and it is not asked again', () async {
      permissions.dialogAnswers[Permission.notification] =
          PermissionStatus.granted;

      await NotificationService.askOnce();
      await NotificationService.askOnce();

      expect(permissions.requested, [Permission.notification]);
      expect(NotificationService.isStarted, isTrue);
    });

    test('refused, it is not asked again, even after a restart', () async {
      await NotificationService.askOnce();
      await NotificationService.resetForTest();
      await NotificationService.askOnce();

      expect(permissions.requested, [Permission.notification]);
      expect(NotificationService.isStarted, isFalse);
    });

    test('nothing to ask when the phone allows it already', () async {
      permissions.statuses[Permission.notification] = PermissionStatus.granted;
      await NotificationService.initialize();

      await NotificationService.askOnce();

      expect(permissions.requested, isEmpty);
    });
  });

  // Found in the other apps by X01 on 2026-12-26
  test('Google does not answer at the start: the app listens all the same', () async {
    var attached = 0;
    NotificationService.attachToFirebase = () async => attached++;
    NotificationService.fetchFcmToken = () async =>
        throw StateError('no network');

    await NotificationService.initialize();

    expect(attached, 1);
    expect(NotificationService.isStarted, isTrue);
  });

  // FirebaseNotificationService::updateAsk: once a day, in place of the pushes of an app older than its minimum version
  group('the ask to update the app', () {
    const ask = RemoteMessage(
      messageId: 'msg-update',
      notification: RemoteNotification(
        title: '📲 Update the app',
        body: 'To follow the payments',
        android: AndroidNotification(tag: 'update_app'),
      ),
      data: {
        'type': 'order_update',
        'action': 'update_app',
        'title': '📲 Update the app',
        'body': 'To follow the payments',
      },
    );
    late RouteLog routes;

    Future<void> openApp(WidgetTester tester, {required String on}) async {
      routes = RouteLog();
      await pumpPage(tester, const Text('home'), routes: routes);
      navigatorKey.currentState!.pushNamed(on);
      await tester.pumpAndSettle();
    }

    testWidgets('is shown while the app is open; its tap has the version checked again', (tester) async {
      await openApp(tester, on: AppRoutes.main);
      await NotificationService.initialize();
      final messages = StreamController<RemoteMessage>.broadcast();
      addTearDown(messages.close);
      await NotificationService.listenForeground(messages.stream);

      messages.add(ask);
      await tester.pump();
      await tester.pump();

      final shown = localNotifications.shown.single;
      expect((shown.title, shown.body), ('📲 Update the app', 'To follow the payments'));

      localNotifications.onTap!(
        NotificationResponse(
          notificationResponseType: NotificationResponseType.selectedNotification,
          payload: shown.payload,
        ),
      );
      await tester.pumpAndSettle();

      expect(routes.names.last, AppRoutes.splash, reason: 'the splash opens "Update required"');
      expect(navigatorKey.currentState!.canPop(), isFalse);
    });

    testWidgets('shown by the phone, its tap does the same', (tester) async {
      await openApp(tester, on: AppRoutes.main);
      final taps = StreamController<RemoteMessage>();
      addTearDown(taps.close);
      await NotificationService.listenForTaps(taps.stream);

      taps.add(ask);
      await tester.pumpAndSettle();

      expect(routes.names.last, AppRoutes.splash);
      expect(navigatorKey.currentState!.canPop(), isFalse);
    });

    testWidgets('its tap leaves a start under way alone: the splash checks already', (tester) async {
      await openApp(tester, on: AppRoutes.splash);
      final taps = StreamController<RemoteMessage>();
      addTearDown(taps.close);
      await NotificationService.listenForTaps(taps.stream);

      taps.add(ask);
      await tester.pumpAndSettle();

      expect(routes.names.where((name) => name == AppRoutes.splash), hasLength(1));
    });

    testWidgets('an app its tap started is not taken to the payments', (tester) async {
      await openApp(tester, on: AppRoutes.splash);
      localNotifications.startedBy = const NotificationResponse(
        notificationResponseType: NotificationResponseType.selectedNotification,
        payload: 'update_app',
      );
      await NotificationService.initialize();
      navigatorKey.currentState!.pushReplacementNamed(AppRoutes.updateRequired);

      // The payments open 1.5 seconds after a start from theirs
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(routes.names.last, AppRoutes.updateRequired);
    });
  });
}

class _MockLocalization extends Mock implements BaseLocalizationRepository {}
