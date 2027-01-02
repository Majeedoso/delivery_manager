import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:equatable/equatable.dart';

class CatalogSyncState extends Equatable {
  /// The phone and the server are talking.
  final bool isBusy;

  /// The products read so far by the reading that goes on.
  final int downloaded;

  /// When the phone last had the whole catalog; null until the first download
  /// is complete.
  final DateTime? lastSync;
  final Outbox outbox;

  /// Why the last try stopped; null when it went to its end.
  final SyncProblem? problem;

  /// The server's words about it, when it had some.
  final String message;

  const CatalogSyncState({
    this.isBusy = false,
    this.downloaded = 0,
    this.lastSync,
    this.outbox = const Outbox(),
    this.problem,
    this.message = '',
  });

  /// The [problem] and the [downloaded] number stay; a new try starts both
  /// again.
  CatalogSyncState copyWith({
    bool? isBusy,
    int? downloaded,
    DateTime? lastSync,
    Outbox? outbox,
  }) => CatalogSyncState(
    isBusy: isBusy ?? this.isBusy,
    downloaded: downloaded ?? this.downloaded,
    lastSync: lastSync ?? this.lastSync,
    outbox: outbox ?? this.outbox,
    problem: problem,
    message: message,
  );

  @override
  List<Object?> get props => [
    isBusy,
    downloaded,
    lastSync,
    outbox,
    problem,
    message,
  ];
}
