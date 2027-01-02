import 'dart:async';

import 'package:clock/clock.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/catalog_scan/domain/repository/base_catalog_scan_repository.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_event.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Sends the checks made in the shops and reads what changed in the catalog
/// (the owner's plan, 2027-01-02). One for the whole app: a check goes on its
/// way whatever page is open.
class CatalogSyncBloc extends Bloc<CatalogSyncEvent, CatalogSyncState> {
  final BaseCatalogScanRepository repository;

  /// Between two tries, unless the server says how long to wait.
  static const _pause = Duration(minutes: 1);

  /// How old the phone's copy of the catalog may be before it is read again.
  static const _fresh = Duration(minutes: 10);

  static final _atOnce = DateTime.fromMillisecondsSinceEpoch(0);

  Timer? _again;
  DateTime _notBefore = _atOnce;

  CatalogSyncBloc(this.repository) : super(const CatalogSyncState()) {
    // One after the other: two at once would send the same check twice
    on<CatalogSyncEvent>(
      _onEvent,
      transformer: (events, run) => events.asyncExpand(run),
    );
  }

  Future<void> _onEvent(
    CatalogSyncEvent event,
    Emitter<CatalogSyncState> emit,
  ) async {
    _again?.cancel();
    try {
      if (event is RetryRefusedEvent) await repository.retryRefused();
      if (event is ForgetCheckEvent) await repository.forget(event.uuid);
      final lastSync = (await repository.open()).lastSync;
      emit(
        state.copyWith(lastSync: lastSync, outbox: await repository.outbox()),
      );

      final isAsked =
          event is RetryRefusedEvent ||
          event is SyncCatalogEvent && event.isAsked;
      if (isAsked || !clock.now().isBefore(_notBefore)) {
        final isOld =
            lastSync != null && clock.now().difference(lastSync) >= _fresh;
        await _run(
          emit,
          reads: event is SyncCatalogEvent && (event.isAsked || isOld),
        );
      }
    } on SyncException catch (error) {
      _stop(error, emit);
    } catch (_) {
      _stop(const SyncException(SyncProblem.notKept), emit);
    }

    // (a check the server could not answer for stops nothing, and waits too)
    if (state.problem != null || state.outbox.waiting > 0) {
      final left = _notBefore.difference(clock.now());
      _again = Timer(
        left > Duration.zero ? left : _pause,
        () => add(const SendChecksEvent()),
      );
    }
  }

  Future<void> _run(
    Emitter<CatalogSyncState> emit, {
    required bool reads,
  }) async {
    emit(
      CatalogSyncState(
        isBusy: reads || state.outbox.waiting > 0,
        lastSync: state.lastSync,
        outbox: state.outbox,
      ),
    );
    await for (final _ in repository.send()) {
      emit(state.copyWith(outbox: await repository.outbox()));
    }
    if (reads) {
      await for (final read in repository.pull()) {
        emit(state.copyWith(downloaded: read));
      }
    }
    _notBefore = _atOnce;
    emit(
      state.copyWith(
        isBusy: false,
        lastSync: (await repository.open()).lastSync,
      ),
    );
  }

  void _stop(SyncException error, Emitter<CatalogSyncState> emit) {
    _notBefore = clock.now().add(error.wait ?? _pause);
    emit(
      CatalogSyncState(
        downloaded: state.downloaded,
        lastSync: state.lastSync,
        outbox: state.outbox,
        problem: error.problem,
        message: error.message,
      ),
    );
  }

  @override
  Future<void> close() {
    _again?.cancel();
    return super.close();
  }
}
