import 'package:flutter/material.dart';

/// Global navigator key used outside of BuildContext.
/// Used to navigate from outside the widget tree (notifications, the
/// account-suspended redirect).
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// Tells a page when the page above it closes, however that one was opened
/// (a door, a notification): it reads its numbers again (ReadAgain). Pages
/// only: a dialog closing tells nothing.
final RouteObserver<PageRoute<dynamic>> routeObserver =
    RouteObserver<PageRoute<dynamic>>();
