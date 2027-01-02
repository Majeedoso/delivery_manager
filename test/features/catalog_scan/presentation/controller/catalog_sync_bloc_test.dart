import 'dart:async';

import 'package:clock/clock.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_bloc.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_event.dart';
import 'package:delivery_manager/features/catalog_scan/presentation/controller/catalog_sync_state.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';

/// The checks sent by themselves (the owner's plan, 2027-01-02): after each
/// one, then each minute while some wait, one run at a time; the catalog's
/// changes are read now and then, the whole of it only when asked.
void main() {
  late MockCatalogScanRepository repository;
  late CatalogSyncBloc bloc;
  late List<CatalogSyncState> states;

  /// What the phone holds: changed by the sending and the reading below.
  late int waiting;
  late DateTime? lastSync;
  late List<RefusedCheck> refused;

  const offline = SyncException(SyncProblem.offline);
  const refusedCheck = RefusedCheck(uuid: 'r', label: 'Cola', reason: 'No');

  /// A server that takes every check.
  void sends() => when(repository.send).thenAnswer((_) async* {
    while (waiting > 0) {
      waiting--;
      yield null;
    }
  });

  void sendingFails([SyncException error = offline]) =>
      when(repository.send).thenAnswer((_) => Stream.error(error));

  setUp(() {
    repository = MockCatalogScanRepository();
    waiting = 0;
    refused = [];
    lastSync = DateTime(2027, 1, 10, 9);
    when(
      repository.outbox,
    ).thenAnswer((_) async => Outbox(waiting: waiting, refused: refused));
    when(repository.open).thenAnswer((_) async => ScanDesk(lastSync: lastSync));
    sends();
    when(repository.pull).thenAnswer((_) async* {
      yield 1000;
      yield 1700;
      lastSync = clock.now();
    });
    when(repository.retryRefused).thenAnswer((_) async {
      waiting += refused.length;
      refused = [];
    });
    when(() => repository.forget(any())).thenAnswer((_) async => refused = []);
  });

  /// Plays [body] on a clock that starts at 10:00 on 10 January.
  void play(void Function(FakeAsync time) body) => fakeAsync((time) {
    bloc = CatalogSyncBloc(repository);
    states = [];
    final watching = bloc.stream.listen(states.add);
    body(time);
    watching.cancel();
    bloc.close();
    time.flushMicrotasks();
  }, initialTime: DateTime(2027, 1, 10, 10));

  void add(FakeAsync time, CatalogSyncEvent event) {
    bloc.add(event);
    time.flushMicrotasks();
  }

  int sendings() {
    final calls = verify(repository.send).callCount;
    return calls;
  }

  group('the checks', () {
    test('are sent at once, each one off the count', () {
      play((time) {
        waiting = 2;
        add(time, const SendChecksEvent());

        expect([for (final state in states) (state.isBusy, state.outbox.waiting)], [
          (false, 2),
          (true, 2),
          (true, 1),
          (true, 0),
          (false, 0),
        ]);
        verifyNever(repository.pull);
        // Nothing waits: not asked again
        time.elapse(const Duration(hours: 1));
        expect(sendings(), 1);
      });
    });

    test('wait for the network, then go a minute later by themselves', () {
      play((time) {
        waiting = 2;
        sendingFails();
        add(time, const SendChecksEvent());
        expect(bloc.state.problem, SyncProblem.offline);
        expect(bloc.state.isBusy, isFalse);
        expect(bloc.state.outbox.waiting, 2);

        sends();
        time.elapse(const Duration(seconds: 59));
        expect(bloc.state.outbox.waiting, 2);
        time.elapse(const Duration(seconds: 1));

        expect(bloc.state.outbox.waiting, 0);
        expect(bloc.state.problem, isNull);
      });
    });

    test('written while the network is away are counted, without asking it '
        'again each time', () {
      play((time) {
        waiting = 1;
        sendingFails();
        add(time, const SendChecksEvent());

        time.elapse(const Duration(seconds: 20));
        waiting = 2;
        add(time, const SendChecksEvent());
        expect(bloc.state.outbox.waiting, 2);
        expect(bloc.state.problem, SyncProblem.offline);
        expect(sendings(), 1);

        time.elapse(const Duration(seconds: 40));
        expect(sendings(), 1);
      });
    });

    test('go at once when the person asks', () {
      play((time) {
        waiting = 1;
        sendingFails();
        add(time, const SendChecksEvent());
        sends();
        add(time, const SyncCatalogEvent(isAsked: true));

        expect(bloc.state.outbox.waiting, 0);
      });
    });

    test('go at once again as soon as the server answers', () {
      play((time) {
        waiting = 1;
        sendingFails();
        add(time, const SendChecksEvent());
        sends();
        add(time, const SyncCatalogEvent(isAsked: true));

        // (a visit finished within that minute, which no count shows)
        add(time, const SendChecksEvent());
        expect(sendings(), 3);
      });
    });

    test('wait as long as the server says', () {
      play((time) {
        waiting = 1;
        sendingFails(
          const SyncException(
            SyncProblem.notNow,
            message: 'Too many requests.',
            wait: Duration(seconds: 90),
          ),
        );
        add(time, const SendChecksEvent());
        expect(bloc.state.message, 'Too many requests.');

        sends();
        time.elapse(const Duration(seconds: 89));
        expect(bloc.state.outbox.waiting, 1);
        time.elapse(const Duration(seconds: 1));
        expect(bloc.state.outbox.waiting, 0);
      });
    });

    test('the server could not answer for are tried again too', () {
      play((time) {
        waiting = 1;
        when(repository.send).thenAnswer((_) => const Stream.empty());
        add(time, const SendChecksEvent());
        expect(bloc.state.problem, isNull);

        sends();
        time.elapse(const Duration(minutes: 1));
        expect(bloc.state.outbox.waiting, 0);
      });
    });

    test('are never sent by two runs at once', () {
      play((time) {
        waiting = 1;
        final answer = Completer<void>();
        when(repository.send).thenAnswer((_) async* {
          await answer.future;
          waiting = 0;
          yield null;
        });
        add(time, const SendChecksEvent());
        add(time, const SendChecksEvent());
        add(time, const SyncCatalogEvent());
        expect(sendings(), 1);

        answer.complete();
        time.flushMicrotasks();
        expect(bloc.state.isBusy, isFalse);
        expect(bloc.state.outbox.waiting, 0);
      });
    });

    test('refused are sent again, or given up', () {
      play((time) {
        refused = [refusedCheck];
        add(time, const SendChecksEvent());
        expect(bloc.state.outbox.refused, [refusedCheck]);

        add(time, const RetryRefusedEvent());
        expect(bloc.state.outbox, const Outbox());
        verify(repository.retryRefused).called(1);

        refused = [refusedCheck];
        add(time, const ForgetCheckEvent('r'));
        expect(bloc.state.outbox.refused, isEmpty);
        verify(() => repository.forget('r')).called(1);
      });
    });
  });

  group('the catalog', () {
    test('is read after the checks are sent, with the number so far', () {
      play((time) {
        waiting = 1;
        lastSync = null;
        add(time, const SyncCatalogEvent(isAsked: true));

        expect(
          [for (final state in states) (state.isBusy, state.downloaded)],
          [(false, 0), (true, 0), (true, 0), (true, 1000), (true, 1700), (false, 1700)],
        );
        verifyInOrder([repository.send, repository.pull]);
        expect(bloc.state.lastSync, DateTime(2027, 1, 10, 10));
      });
    });

    test('is read by itself once the last reading is ten minutes old', () {
      play((time) {
        lastSync = DateTime(2027, 1, 10, 9, 51);
        add(time, const SyncCatalogEvent());
        verifyNever(repository.pull);

        time.elapse(const Duration(minutes: 1));
        add(time, const SyncCatalogEvent());
        verify(repository.pull).called(1);
      });
    });

    test('is never downloaded for the first time without being asked', () {
      play((time) {
        lastSync = null;
        add(time, const SyncCatalogEvent());

        verifyNever(repository.pull);
      });
    });

    test('that could not be read says why, and keeps what is here', () {
      play((time) {
        when(repository.pull).thenAnswer((_) async* {
          yield 1000;
          throw offline;
        });
        add(time, const SyncCatalogEvent(isAsked: true));

        expect(bloc.state.problem, SyncProblem.offline);
        expect(bloc.state.downloaded, 1000);
        expect(bloc.state.isBusy, isFalse);
        expect(bloc.state.lastSync, DateTime(2027, 1, 10, 9));
      });
    });

    test('a phone with no room left says so', () {
      play((time) {
        when(repository.pull).thenAnswer((_) => Stream.error(Exception('full')));
        add(time, const SyncCatalogEvent(isAsked: true));

        expect(bloc.state.problem, SyncProblem.notKept);
      });
    });
  });

  test('a phone whose database cannot be opened says so', () {
    play((time) {
      when(repository.outbox).thenThrow(Exception('broken'));
      add(time, const SendChecksEvent());

      expect(bloc.state.problem, SyncProblem.notKept);
      expect(bloc.state.isBusy, isFalse);
    });
  });
}
