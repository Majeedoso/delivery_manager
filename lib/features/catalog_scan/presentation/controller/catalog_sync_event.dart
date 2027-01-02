import 'package:equatable/equatable.dart';

abstract class CatalogSyncEvent extends Equatable {
  const CatalogSyncEvent();

  @override
  List<Object?> get props => [];
}

/// Sends what waits: after each check, as the app opens or comes back, and by
/// itself while something waits.
class SendChecksEvent extends CatalogSyncEvent {
  const SendChecksEvent();
}

/// Sends what waits, then reads what changed in the catalog: always when the
/// person [isAsked] for it, otherwise when the last reading is old. The first
/// download is only ever asked for (it is a large one).
class SyncCatalogEvent extends CatalogSyncEvent {
  final bool isAsked;

  const SyncCatalogEvent({this.isAsked = false});

  @override
  List<Object?> get props => [isAsked];
}

/// Sends the refused checks again.
class RetryRefusedEvent extends CatalogSyncEvent {
  const RetryRefusedEvent();
}

/// Gives up a refused check.
class ForgetCheckEvent extends CatalogSyncEvent {
  final String uuid;

  const ForgetCheckEvent(this.uuid);

  @override
  List<Object?> get props => [uuid];
}
