import 'dart:async';

import 'package:delivery_manager/core/services/notification_service.dart';
import 'package:delivery_manager/core/utils/app_navigator.dart';
import 'package:flutter/material.dart';

/// Reads what a page shows again whenever it may have changed out of its
/// sight: [whenBack] once the page above it closes, whoever opened that one
/// (a door, a notification), or once the app comes back from the background;
/// [whenAnnounced] on a payment's message, or someone's answer, while the page
/// is on top. As in the other apps, for their orders.
mixin ReadAgain<T extends StatefulWidget> on State<T> implements RouteAware {
  StreamSubscription<void>? _paymentMessages;
  late final _BackFromBackground _background = _BackFromBackground(() {
    if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) whenBack();
  });

  /// The page is on top again.
  void whenBack() {}

  /// A payment's message, or someone's answer, came while the page is on top.
  void whenAnnounced() {}

  @override
  void initState() {
    super.initState();
    _paymentMessages = NotificationService.paymentMessages.listen((_) {
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
        whenAnnounced();
      }
    });
    WidgetsBinding.instance.addObserver(_background);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) routeObserver.subscribe(this, route);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    _paymentMessages?.cancel();
    WidgetsBinding.instance.removeObserver(_background);
    super.dispose();
  }

  @override
  void didPopNext() => whenBack();

  @override
  void didPush() {}

  @override
  void didPop() {}

  @override
  void didPushNext() {}
}

/// Tells when the app is back after it was away (another app, the phone
/// asleep), not after a mere loss of focus (the notification shade pulled
/// down, a system dialog): no message reaches a page while it is away.
class _BackFromBackground with WidgetsBindingObserver {
  _BackFromBackground(this.onBack);

  final VoidCallback onBack;
  bool _away = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      _away = true;
    } else if (state == AppLifecycleState.resumed && _away) {
      _away = false;
      onBack();
    }
  }
}
