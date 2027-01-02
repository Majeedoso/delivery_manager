import 'dart:async';
import 'dart:convert';
import 'package:clock/clock.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    hide Person;
import 'package:get_it/get_it.dart';
import 'package:delivery_manager/features/auth/data/datasource/auth_remote_data_source.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:delivery_manager/core/routes/app_routes.dart';
import 'package:delivery_manager/core/utils/app_navigator.dart';
import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:delivery_manager/features/localization/domain/repository/base_localization_repository.dart';
import 'package:delivery_manager/features/messages/domain/entities/conversation.dart';
import 'package:delivery_manager/l10n/app_localizations.dart';
import 'package:delivery_manager/core/services/services_locator.dart' show sl;
import 'package:delivery_manager/core/services/logging_service.dart';
import 'package:delivery_manager/features/auth/domain/repository/base_token_repository.dart';

/// The manager app's link to Firebase Cloud Messaging (FCM).
///
/// The server tells a manager of the payments to confirm, and of one taken
/// back (the owner's choice, 2026-12-31), of the answers to the messages (the
/// same, 2027-01-01), and of nothing else: one Android channel, `payments`,
/// with the phone's own sound. A tap opens the payments that wait, or the
/// conversation of whoever wrote. In an app too old, the ask to update it
/// takes their place, once a day. It keeps this phone's FCM token known to the
/// server: read at start, sent after a sign-in and again whenever Firebase
/// changes it.
class NotificationService {
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  /// The channel the server names (FirebaseNotificationService::notifyOfPayment
  /// and notifyManagersMessage)
  static const String _channelId = 'payments';
  static const String _askedKey = 'alerts_asked';

  /// The channel's name and description, in the app's language
  static AppLocalizations _texts = lookupAppLocalizations(const Locale('en'));

  static final StreamController<void> _paymentMessages =
      StreamController<void>.broadcast();

  /// A payment's message, or someone's answer, while the app is open: the
  /// numbers of those that wait are read again (ReadAgain).
  static Stream<void> get paymentMessages => _paymentMessages.stream;

  /// One of them, as if arriving while the app is open.
  @visibleForTesting
  static void announcePaymentMessage() => _paymentMessages.add(null);

  static StreamSubscription<RemoteMessage>? _messagesSubscription;
  static StreamSubscription<RemoteMessage>? _tapsSubscription;

  /// The last tap dealt with: Firebase may tell of one twice
  static String? _lastTapId;

  // Firebase Cloud Messaging instance for push notifications
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // FCM token for server communication
  static String? _fcmToken;

  // Track last successful token send time to prevent duplicate sends
  static DateTime? _lastTokenSendTime;
  static const Duration _tokenSendCooldown = Duration(seconds: 30);

  // Track if a token send is currently in progress to prevent concurrent calls
  static bool _isSendingToken = false;

  // Store stream subscriptions for proper cleanup
  static StreamSubscription<String>? _tokenRefreshSubscription;

  /// Whether [initialize] got through: the token is read and the app listens
  /// for its changes.
  static bool _started = false;

  @visibleForTesting
  static bool get isStarted => _started;

  /// Attaches the service to Firebase: the messages while the app is open,
  /// the taps, a token that changes. Tests replace it (Firebase needs a
  /// phone); the app never does.
  @visibleForTesting
  static Future<void> Function() attachToFirebase = _attachToFirebase;

  /// Reads this device's FCM token. Tests replace it; the app never does.
  @visibleForTesting
  static Future<String?> Function() fetchFcmToken = _fetchFcmTokenFromFirebase;

  static Future<String?> _fetchFcmTokenFromFirebase() => _messaging.getToken();

  /// Clears all static state between tests (token, cooldown, listener).
  @visibleForTesting
  static Future<void> resetForTest() async {
    _fcmToken = null;
    _lastTokenSendTime = null;
    _isSendingToken = false;
    fetchFcmToken = _fetchFcmTokenFromFirebase;
    attachToFirebase = _attachToFirebase;
    _started = false;
    await _tokenRefreshSubscription?.cancel();
    _tokenRefreshSubscription = null;
    await _messagesSubscription?.cancel();
    _messagesSubscription = null;
    await _tapsSubscription?.cancel();
    _tapsSubscription = null;
    _lastTapId = null;
    _texts = lookupAppLocalizations(const Locale('en'));
  }

  /// Get logging service instance
  static LoggingService get _logger {
    try {
      return sl<LoggingService>();
    } catch (e) {
      // Fallback to a simple logger if service locator not ready
      return LoggingService();
    }
  }

  /// Initialize Firebase messaging
  ///
  /// 1. Checks notification permissions ([askOnce] asks for them, on the home)
  /// 2. Creates the alert category and gets the FCM token
  /// 3. Listens for the messages, the taps and a token that changes
  static Future<void> initialize() async {
    try {
      _logger.debug('NotificationService: Starting initialization...');

      // Step 1: Check notification permissions
      final permissionStatus = await Permission.notification.status;
      _logger.debug(
        'NotificationService: Permission status: $permissionStatus',
      );

      if (permissionStatus.isGranted) {
        _logger.info(
          'NotificationService: Permissions granted, getting FCM token...',
        );

        await _startLocalNotifications();

        // Step 2: Get FCM token for server communication
        // This token is sent to the backend to identify this device.
        // Google may not give it now (a weak network): the app listens all
        // the same, and [sendTokenToServer] asks for it again
        try {
          _fcmToken = await fetchFcmToken();
          _logger.info('NotificationService: FCM token obtained');
        } catch (e) {
          _logger.error('NotificationService: No FCM token yet', error: e);
        }

        // Note: FCM token is not sent to server here - wait for user login
        // This prevents sending tokens for unauthenticated users

        // Step 3: the messages, the taps and a token that changes
        await attachToFirebase();
        _started = true;

        _logger.info(
          'NotificationService: Initialization completed successfully',
        );
      } else {
        _logger.info(
          'NotificationService: Permissions not granted: $permissionStatus',
        );
        // Don't throw exception - just log and return
        // The app can continue without notification service
        // This is especially important in test environments where permissions may not be available
        _logger.info(
          'NotificationService: Continuing without notification service due to missing permissions',
        );
        return;
      }
    } catch (e) {
      _logger.error('NotificationService: Error initializing', error: e);
      // Don't rethrow - allow app to continue without notification service
      // This is important for graceful degradation, especially in test environments
      _logger.info(
        'NotificationService: Continuing without notification service due to initialization error',
      );
    }
  }

  /// Asks once, on the home, whether the phone may show the payments to
  /// confirm and the answers; allowed, the alerts start at once. Refused, the
  /// numbers on the Bank and Messages buttons still tell.
  static Future<void> askOnce() async {
    if (_started) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_askedKey) ?? false) return;
      await prefs.setBool(_askedKey, true);
      if ((await Permission.notification.request()).isGranted) {
        await initialize();
      }
    } catch (e) {
      _logger.error('NotificationService: Error asking', error: e);
    }
  }

  /// The alert category on the phone, and a tap on a notification the app
  /// showed itself, one that started the app too.
  /// shortcut: the category takes the language of the app's start, not one
  /// chosen since; rename it at the change if a manager minds.
  static Future<void> _startLocalNotifications() async {
    try {
      final language = await sl<BaseLocalizationRepository>()
          .getCurrentLanguage();
      _texts = lookupAppLocalizations(
        Locale(language.fold((_) => 'en', (language) => language.code)),
      );
    } catch (_) {
      // No language to read yet: in English
    }
    try {
      await _localNotifications.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@drawable/ic_notification'),
        ),
        onDidReceiveNotificationResponse: _onShownTap,
      );
      await _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(
            AndroidNotificationChannel(
              _channelId,
              _texts.alertCategoryPayments,
              description: _texts.alertCategoryPaymentsDescription,
              importance: Importance.high,
            ),
          );
      final launch = await _localNotifications
          .getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        _onShownTap(launch?.notificationResponse, delay: 1500);
      }
    } catch (e) {
      _logger.error('NotificationService: No alert category', error: e);
    }
  }

  static const _paymentsPage = (route: AppRoutes.bankArchive, of: 'pending');

  /// The page a push opens over the home: the payments that wait, or the
  /// conversation of whoever wrote (the messages, when this app does not know
  /// theirs). Null for any other push.
  static ({String route, Object? of})? _pageOf(Map<String, dynamic> data) {
    switch (data['action']) {
      case 'open_bank':
        return _paymentsPage;
      case 'open_messages':
        final id = int.tryParse('${data['user_id']}');
        final app = ManagedApp.values.asNameMap()[data['app']];
        if (id == null || app == null) {
          return (route: AppRoutes.messages, of: null);
        }
        return (
          route: AppRoutes.conversation,
          of: (id: id, name: '${data['name']}', app: app),
        );
      default:
        return null;
    }
  }

  /// The ask to update the app, sent once a day in place of the pushes of one
  /// too old (FirebaseNotificationService::updateAsk).
  static const _updatePayload = 'update_app';
  static bool _isUpdateAsk(RemoteMessage message) =>
      message.data['action'] == _updatePayload;

  /// The messages while the app is open: Android shows none of them itself.
  @visibleForTesting
  static Future<void> listenForeground(Stream<RemoteMessage> messages) async {
    await _messagesSubscription?.cancel();
    _messagesSubscription = messages.listen((message) {
      if (_pageOf(message.data) != null) {
        _paymentMessages.add(null);
      } else if (!_isUpdateAsk(message)) {
        return;
      }
      _show(message).catchError((error) {
        _logger.error('NotificationService: Error showing', error: error);
      });
    });
  }

  /// The taps on the notifications the phone showed.
  @visibleForTesting
  static Future<void> listenForTaps(Stream<RemoteMessage> taps) async {
    await _tapsSubscription?.cancel();
    _tapsSubscription = taps.listen(_onTap);
  }

  static void _onTap(RemoteMessage message, {int delay = 300}) {
    if (_isUpdateAsk(message)) return _openUpdate();
    final id = message.messageId;
    final page = _pageOf(message.data);
    if (page == null || (id != null && id == _lastTapId)) return;
    _lastTapId = id;
    _openOverHome(page, delay: delay);
  }

  /// A tap on a notification the app showed itself.
  static void _onShownTap(NotificationResponse? tapped, {int delay = 300}) {
    final payload = tapped?.payload;
    if (payload == _updatePayload) return _openUpdate();
    final page = payload == null ? null : _pageOf(jsonDecode(payload));
    // One without its data was shown by an app that knew the payments alone
    _openOverHome(page ?? _paymentsPage, delay: delay);
  }

  static Future<void> _show(RemoteMessage message) async {
    final body = message.notification?.body ?? '';
    // One row per payment (one taken back replaces its request) and per message
    final tag = message.notification?.android?.tag;
    await _localNotifications.show(
      (tag ?? message).hashCode,
      message.notification?.title,
      // Until it is opened Android runs the lines together and cuts them: the first one alone
      body.split('\n').first,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _texts.alertCategoryPayments,
          channelDescription: _texts.alertCategoryPaymentsDescription,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/ic_notification',
          // The circle behind the logo (notification_color)
          color: const Color(0xFFFF8A33),
          tag: tag,
          styleInformation: BigTextStyleInformation(body),
        ),
      ),
      payload: _isUpdateAsk(message)
          ? _updatePayload
          : jsonEncode(message.data),
    );
    // The one Android drew about it while the app was closed (Firebase numbers its rows 0)
    if (tag != null) await _localNotifications.cancel(0, tag: tag);
  }

  /// The route on top of the app's navigator.
  static RouteSettings? _currentRoute() {
    RouteSettings? shown;
    navigatorKey.currentState?.popUntil((route) {
      shown = route.settings;
      return true; // look only; pop nothing
    });
    return shown;
  }

  /// The splash checks the version again, and opens "Update required". An app
  /// that is starting is on it already.
  static void _openUpdate() {
    final navigator = navigatorKey.currentState;
    if (navigator == null || _currentRoute()?.name == AppRoutes.splash) return;
    navigator.pushNamedAndRemoveUntil(AppRoutes.splash, (_) => false);
  }

  /// [page] over the home (for the back button), once the app has started and
  /// the manager is signed in.
  static void _openOverHome(
    ({String route, Object? of}) page, {
    int delay = 300,
    int attempt = 1,
  }) {
    Future.delayed(Duration(milliseconds: delay), () {
      final navigator = navigatorKey.currentState;
      final shown = _currentRoute();
      if (navigator == null ||
          const {
            AppRoutes.splash,
            AppRoutes.login,
            AppRoutes.loginEmail,
          }.contains(shown?.name)) {
        if (attempt < 5) {
          _openOverHome(page, delay: 1000 * attempt, attempt: attempt + 1);
        }
        return;
      }
      // Their conversation is open already: the words being typed stay
      if ((shown?.arguments, page.of) case (
        final Person open,
        final Person asked,
      ) when open.id == asked.id) {
        return;
      }
      if (shown?.name != AppRoutes.main) {
        navigator.pushNamedAndRemoveUntil(AppRoutes.main, (route) => false);
      }
      navigator.pushNamed(page.route, arguments: page.of);
    });
  }

  static Future<void> _attachToFirebase() async {
    await listenForeground(FirebaseMessaging.onMessage);
    await listenForTaps(FirebaseMessaging.onMessageOpenedApp);
    // The app was closed: a tap started it
    _messaging
        .getInitialMessage()
        .then((message) {
          if (message != null) _onTap(message, delay: 1000);
        })
        .catchError((error) {
          _logger.error('NotificationService: No first message', error: error);
        });

    // Listen for FCM token refresh
    // FCM tokens can change, so we need to update the server
    // Added null safety and error handling to ensure token refresh always works
    // Cancel existing subscription if any
    await _tokenRefreshSubscription?.cancel();
    _tokenRefreshSubscription = _messaging.onTokenRefresh.listen((
      String newToken,
    ) {
      _logger.info(
        'NotificationService: FCM token refreshed: ${newToken.substring(0, 20)}...',
      );
      _fcmToken = newToken;
      _sendTokenToServer(newToken).catchError((error) {
        _logger.error(
          'NotificationService: Error sending refreshed token',
          error: error,
        );
        // Retry sending token if it fails
        Future.delayed(const Duration(seconds: 5), () {
          _sendTokenToServer(newToken).catchError((retryError) {
            _logger.error(
              'NotificationService: Retry failed for refreshed token',
              error: retryError,
            );
          });
        });
      });
    });
  }

  /// Send FCM token to server
  ///
  /// This method sends the FCM token to the backend server so it can send
  /// push notifications to this device. The token is sent via the auth API.
  ///
  /// Throws [ServerException] or [NetworkException] on failure.
  /// Exceptions are not caught here to allow retry logic in [sendTokenToServer] to handle them.
  static Future<void> _sendTokenToServer(String? token) async {
    if (token == null) return;

    _logger.debug('NotificationService: Sending FCM token to server');

    // Get the auth remote datasource to make API call
    final authRemoteDataSource = GetIt.instance.get<BaseAuthRemoteDataSource>();

    // Send token to backend via API
    // This will throw ServerException or NetworkException on failure
    await authRemoteDataSource.updateFcmToken(token);
    _logger.info('NotificationService: FCM token sent successfully');
  }

  /// Get current FCM token
  ///
  /// Returns the current FCM token for this device, or null if not available.
  static String? get fcmToken => _fcmToken;

  /// Check if notifications are enabled
  ///
  /// Returns true if notification permission is granted, false otherwise.
  static Future<bool> areNotificationsEnabled() async {
    try {
      final status = await Permission.notification.status;
      return status.isGranted;
    } catch (e) {
      _logger.error(
        'NotificationService: Error checking notification status',
        error: e,
      );
      return false;
    }
  }

  /// Send FCM token to server (call this after successful login)
  ///
  /// This is the public method to send the FCM token to the server.
  /// It should be called after the user successfully logs in.
  ///
  /// Includes retry logic to ensure token is sent even if network is temporarily unavailable.
  /// Also includes cooldown mechanism to prevent duplicate sends within a short time window.
  static Future<void> sendTokenToServer() async {
    // Check if a send is already in progress
    if (_isSendingToken) {
      _logger.debug(
        'NotificationService: Token send already in progress, skipping duplicate call',
      );
      return;
    }

    // Check if token was sent recently (within cooldown period)
    if (_lastTokenSendTime != null) {
      final timeSinceLastSend = clock.now().difference(_lastTokenSendTime!);
      if (timeSinceLastSend < _tokenSendCooldown) {
        _logger.debug(
          'NotificationService: Token was sent ${timeSinceLastSend.inSeconds}s ago, skipping duplicate send (cooldown: ${_tokenSendCooldown.inSeconds}s)',
        );
        return;
      }
    }

    // Check if user is authenticated before attempting to send token
    // The FCM token update endpoint requires authentication
    try {
      final tokenRepository = sl<BaseTokenRepository>();
      final tokenResult = await tokenRepository.getToken();

      final hasToken = tokenResult.fold(
        (failure) => false,
        (token) => token != null && token.isNotEmpty,
      );

      if (!hasToken) {
        _logger.debug(
          'NotificationService: User not authenticated (no token found), skipping FCM token send. Will retry after login.',
        );
        return;
      }
    } catch (e) {
      _logger.debug(
        'NotificationService: Could not check authentication token, proceeding with token send',
      );
      // Continue anyway - the API call will fail if not authenticated and retry logic will handle it
    }

    // Mark as in progress
    _isSendingToken = true;

    try {
      if (_fcmToken == null) {
        _logger.debug(
          'NotificationService: No FCM token available to send, trying to get token...',
        );
        // Try to get token if not available
        try {
          _fcmToken = await fetchFcmToken();
          _logger.debug(
            'NotificationService: Retrieved FCM token: ${_fcmToken?.substring(0, 20)}...',
          );
        } catch (e) {
          _logger.error(
            'NotificationService: Could not get FCM token',
            error: e,
          );
          return;
        }
      }

      if (_fcmToken == null) {
        _logger.debug('NotificationService: No FCM token available to send');
        return;
      }

      // Retry logic: try up to 3 times with exponential backoff
      int attempts = 0;
      const maxAttempts = 3;

      while (attempts < maxAttempts) {
        try {
          await _sendTokenToServer(_fcmToken);

          // Update last send time only on successful send
          _lastTokenSendTime = clock.now();

          _logger.info(
            'NotificationService: FCM token sent successfully on attempt ${attempts + 1}',
          );
          return; // Success, exit retry loop
        } catch (e) {
          attempts++;
          if (attempts < maxAttempts) {
            final delay = Duration(
              seconds: attempts * 2,
            ); // Exponential backoff: 2s, 4s
            _logger.debug(
              'NotificationService: Failed to send token (attempt $attempts/$maxAttempts), retrying in ${delay.inSeconds}s...',
              e,
            );
            await Future.delayed(delay);
          } else {
            _logger.error(
              'NotificationService: Failed to send token after $maxAttempts attempts',
              error: e,
            );
            // Don't update _lastTokenSendTime on failure - allow retry on next call
          }
        }
      }
    } finally {
      // Always clear the in-progress flag, even if there was an error or early return
      _isSendingToken = false;
    }
  }

  /// Force refresh and resync FCM token
  ///
  /// This method gets a fresh FCM token and sends it to the server.
  /// Useful when token might be stale or to ensure token is up to date.
  static Future<void> refreshAndSyncToken() async {
    try {
      _logger.debug('NotificationService: Refreshing FCM token...');
      _fcmToken = await fetchFcmToken();
      _logger.info(
        'NotificationService: New FCM token obtained: ${_fcmToken?.substring(0, 20)}...',
      );
      await sendTokenToServer();
    } catch (e) {
      _logger.error('NotificationService: Error refreshing token', error: e);
    }
  }

  /// Subscribe to topic (for future use)
  ///
  /// This method allows subscribing to FCM topics for targeted notifications.
  /// Currently not used in the app, but available for future features like:
  /// - Location-based notifications
  /// - Role-based notifications
  /// - Broadcast messages
  static Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      _logger.debug('NotificationService: Subscribed to topic: $topic');
    } catch (e) {
      _logger.error(
        'NotificationService: Error subscribing to topic $topic',
        error: e,
      );
    }
  }

  /// Unsubscribe from topic (for future use)
  ///
  /// This method allows unsubscribing from FCM topics.
  /// Currently not used in the app, but available for future features.
  static Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      _logger.debug('NotificationService: Unsubscribed from topic: $topic');
    } catch (e) {
      _logger.error(
        'NotificationService: Error unsubscribing from topic $topic',
        error: e,
      );
    }
  }
}

/// Top-level function to handle background messages
///
/// This function is required by Firebase Cloud Messaging and must be:
/// - At the top level (not inside a class)
/// - Marked with @pragma('vm:entry-point')
/// - Registered in main.dart
///
/// This handler is called when the app receives a notification while:
/// - App is in background (minimized)
/// - App is terminated (completely closed)
///
/// Note: This handler runs in a separate isolate, so it has limited access
/// to the main app's state and services.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Note: This runs in a separate isolate, so we can't use the logging service via GetIt
  // Instantiate LoggingService directly for background handler logging
  final logger = LoggingService();

  logger.debug('NotificationService: ===== BACKGROUND HANDLER TRIGGERED =====');
  logger.debug('NotificationService: Message ID: ${message.messageId}');
  logger.debug('NotificationService: From: ${message.from}');
  logger.debug('NotificationService: Title: ${message.notification?.title}');
  logger.debug('NotificationService: Body: ${message.notification?.body}');
  logger.debug('NotificationService: Data: ${message.data.keys}');
  logger.debug('NotificationService: Sent Time: ${message.sentTime}');
  logger.debug('NotificationService: TTL: ${message.ttl}');
  logger.debug(
    'NotificationService: =========================================',
  );

  logger.debug(
    'NotificationService: Handling background message: ${message.messageId}',
  );
  logger.debug('NotificationService: Background message data: ${message.data.keys}');
}
