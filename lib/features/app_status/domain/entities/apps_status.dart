import 'package:equatable/equatable.dart';

/// What an app can be (the owner's ask, 2026-12-25): working as always, a
/// message alone ("we use it when we make changes"), or everything read and
/// nothing sent.
enum AppStatus { online, offline, preview }

/// The other apps, in the order the page lists them; the manager's own is
/// never closed.
enum ManagedApp { customer, restaurant, store, driver, operator }

/// Each app's status, the note the Offline screen shows, and the orders in
/// progress, which stop moving while an app is not Online.
class AppsStatus extends Equatable {
  final Map<ManagedApp, AppStatus> apps;
  final String? note;
  final int ordersInProgress;

  const AppsStatus({
    required this.apps,
    this.note,
    this.ordersInProgress = 0,
  });

  AppStatus of(ManagedApp app) => apps[app] ?? AppStatus.online;

  /// The status all five share, or null while they differ.
  AppStatus? get all {
    final statuses = ManagedApp.values.map(of).toSet();
    return statuses.length == 1 ? statuses.single : null;
  }

  @override
  List<Object?> get props => [apps, note, ordersInProgress];
}
