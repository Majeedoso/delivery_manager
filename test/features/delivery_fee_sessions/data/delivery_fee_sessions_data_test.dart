import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/data/datasource/delivery_fee_sessions_remote_data_source.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/data/models/delivery_fee_session_model.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/data/repository/delivery_fee_sessions_repository_impl.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/domain/entities/delivery_fee_session.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/domain/repository/base_delivery_fee_sessions_repository.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/domain/usecases/delivery_fee_sessions_usecases.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/api_json.dart';
import '../../../helpers/fake_backend.dart';
import '../../../helpers/locator.dart';
import '../../../helpers/usecases.dart';

class _MockSource extends Mock
    implements BaseDeliveryFeeSessionsRemoteDataSource {}

class _MockRepository extends Mock
    implements BaseDeliveryFeeSessionsRepository {}

/// The delivery fee by hour (the owner's ask, 2026-12-16): the week of slots
/// the server's `/manager/delivery-fee-sessions` keeps
/// (DeliveryFeeSessionController). On a slot's day, between its two hours of
/// the local clock, each metre of road costs the slot's own price while the
/// slot is switched on. The week is read whole and saved whole.
void main() {
  const path = '/manager/delivery-fee-sessions';
  const night = DeliveryFeeSession(
    day: 'friday',
    startTime: '22:00',
    endTime: '06:00',
    pricePerMeter: 0.05,
  );
  const lunch = DeliveryFeeSession(
    day: 'sunday',
    startTime: '12:00',
    endTime: '14:00',
    pricePerMeter: 0.03,
    isActive: false,
  );

  DeliveryFeeSession slot(String day, String start, String end) =>
      DeliveryFeeSession(
        day: day,
        startTime: start,
        endTime: end,
        pricePerMeter: 0.05,
      );

  setUpAll(() => registerFallbackValue(<DeliveryFeeSession>[]));

  group('a slot', () {
    test('reads its day, its hours, its price and its switch', () {
      expect(
        deliveryFeeSessionFromJson(
          deliveryFeeSessionJson(
            day: 'sunday',
            startTime: '12:00',
            endTime: '14:00',
            pricePerMeter: 0.03,
            isActive: false,
          ),
        ),
        lunch,
      );
    });

    test('a whole price, which PHP may send as an integer', () {
      final read = deliveryFeeSessionFromJson(
        deliveryFeeSessionJson(pricePerMeter: 1),
      );

      expect(read.pricePerMeter, 1.0);
      expect(read.priceText, '1');
      expect(night.priceText, '0.05');
    });

    test('an end before its start runs into the next day', () {
      expect(night.runsPastMidnight, isTrue);
      expect(slot('monday', '06:00', '12:00').runsPastMidnight, isFalse);
    });

    test('the same hour for both is the whole day', () {
      final day = slot('monday', '00:00', '00:00');

      expect(day.allDay, isTrue);
      expect(day.runsPastMidnight, isFalse);
    });

    test('the week is sent whole: each slot with its day, its hours, its '
        'price and its switch', () {
      expect(deliveryFeeWeekBody([night, lunch]), {
        'sessions': [
          {
            'day': 'friday',
            'start_time': '22:00',
            'end_time': '06:00',
            'price_per_meter': 0.05,
            'is_active': true,
          },
          {
            'day': 'sunday',
            'start_time': '12:00',
            'end_time': '14:00',
            'price_per_meter': 0.03,
            'is_active': false,
          },
        ],
      });
    });
  });

  group('two slots overlap', () {
    for (final (what, a, b) in [
      (
        'on the same day',
        slot('monday', '10:00', '14:00'),
        slot('monday', '13:00', '15:00'),
      ),
      (
        'a night running into the next day\'s morning',
        slot('friday', '22:00', '06:00'),
        slot('saturday', '05:00', '08:00'),
      ),
      (
        'Saturday night into Sunday',
        slot('saturday', '23:00', '02:00'),
        slot('sunday', '01:00', '03:00'),
      ),
      (
        'a whole day and an hour of it',
        slot('tuesday', '00:00', '00:00'),
        slot('tuesday', '12:00', '13:00'),
      ),
      (
        'one inside the other',
        slot('wednesday', '08:00', '20:00'),
        slot('wednesday', '09:00', '10:00'),
      ),
    ]) {
      test(what, () {
        expect(a.overlaps(b), isTrue);
        expect(b.overlaps(a), isTrue);
      });
    }
  });

  group('two slots do not overlap', () {
    for (final (what, a, b) in [
      (
        'touching: one ends when the other starts',
        slot('monday', '06:00', '12:00'),
        slot('monday', '12:00', '18:00'),
      ),
      (
        'the same hours on two days',
        slot('monday', '10:00', '14:00'),
        slot('tuesday', '10:00', '14:00'),
      ),
      (
        'a night and the next morning, once it ended',
        slot('friday', '22:00', '06:00'),
        slot('saturday', '06:00', '08:00'),
      ),
      (
        'a night and its own day\'s early hours, before it starts',
        slot('friday', '22:00', '06:00'),
        slot('friday', '03:00', '05:00'),
      ),
    ]) {
      test(what, () {
        expect(a.overlaps(b), isFalse);
        expect(b.overlaps(a), isFalse);
      });
    }
  });

  test('a slot meets only the slots switched on', () {
    final off = slot('saturday', '01:00', '02:00').copyWith(isActive: false);
    final on = slot('saturday', '05:00', '07:00');

    expect(night.firstOverlapIn([off, on]), on);
    expect(night.firstOverlapIn([off]), isNull);
  });

  test('the week\'s order: by day from Sunday, then by start', () {
    final week = [
      slot('saturday', '01:00', '02:00'),
      slot('sunday', '12:00', '14:00'),
      slot('sunday', '08:00', '09:00'),
    ]..sort(DeliveryFeeSession.inWeekOrder);

    expect(week.map((one) => '${one.day} ${one.startTime}'), [
      'sunday 08:00',
      'sunday 12:00',
      'saturday 01:00',
    ]);
  });

  group('the server', () {
    late FakeBackend backend;
    late DeliveryFeeSessionsRemoteDataSource source;

    setUp(() {
      backend = FakeBackend();
      source = DeliveryFeeSessionsRemoteDataSource(
        dio: testDio(backend),
        logger: silentLogger(),
      );
    });

    test('reads the week', () async {
      backend.reply(
        'GET',
        path,
        body: deliveryFeeSessionsJson([
          deliveryFeeSessionJson(
            id: 2,
            day: 'sunday',
            startTime: '12:00',
            endTime: '14:00',
            pricePerMeter: 0.03,
            isActive: false,
          ),
          deliveryFeeSessionJson(),
        ]),
      );

      expect(await source.getSessions(), [lunch, night]);
    });

    test('saves the week whole, and reads back what it kept', () async {
      backend.reply(
        'PUT',
        path,
        body: ok({
          'sessions': [deliveryFeeSessionJson(id: 9)],
        }),
      );

      expect(await source.saveSessions([night]), [night]);
      expect(backend.last('PUT', path).json, deliveryFeeWeekBody([night]));
    });

    test('an empty week: no slot left', () async {
      backend.reply('PUT', path, body: ok({'sessions': []}));

      expect(await source.saveSessions([]), isEmpty);
      expect(backend.last('PUT', path).json, {'sessions': []});
    });

    group('a failed request', () {
      test('offline: the network failed', () async {
        backend.fail('GET', path, DioExceptionType.connectionError);

        await expectLater(
          source.getSessions(),
          throwsA(
            isA<NetworkException>().having(
              (e) => e.message,
              'message',
              'Network connection error',
            ),
          ),
        );
      });

      test('slots the server finds overlapping say so', () async {
        const overlap =
            'Two slots switched on overlap: change their hours, or switch '
            'one off.';
        backend.reply(
          'PUT',
          path,
          status: 422,
          body: validationError({
            'sessions.1.start_time': [overlap],
          }),
        );

        await expectLater(
          source.saveSessions([night, night]),
          throwsA(
            isA<ServerException>().having((e) => e.message, 'message', overlap),
          ),
        );
      });
    });
  });

  group('the repository', () {
    late _MockSource source;
    late DeliveryFeeSessionsRepositoryImpl repository;

    setUp(() {
      source = _MockSource();
      repository = DeliveryFeeSessionsRepositoryImpl(remoteDataSource: source);
    });

    test('passes the week through', () async {
      when(() => source.getSessions()).thenAnswer((_) async => [night]);

      expect((await repository.getSessions()).getOrElse(() => []), [night]);
    });

    test('passes the week the server kept through', () async {
      when(() => source.saveSessions(any())).thenAnswer((_) async => [night]);

      expect((await repository.saveSessions([night])).getOrElse(() => []), [
        night,
      ]);
      verify(() => source.saveSessions([night])).called(1);
    });

    test('a server\'s reason is a server failure, with its words', () async {
      when(() => source.saveSessions(any())).thenAnswer(
        (_) async => throw const ServerException(message: 'Validation failed'),
      );

      expect(
        await repository.saveSessions([night]),
        const Left<Failure, List<DeliveryFeeSession>>(
          ServerFailure('Validation failed'),
        ),
      );
    });

    test('the network is a network failure', () async {
      when(() => source.getSessions()).thenAnswer(
        (_) async =>
            throw const NetworkException(message: 'Network connection error'),
      );

      expect(
        await repository.getSessions(),
        const Left<Failure, List<DeliveryFeeSession>>(
          NetworkFailure('Network connection error'),
        ),
      );
    });
  });

  group('the use cases', () {
    late _MockRepository repository;

    setUp(() => repository = _MockRepository());

    test('get the week', () async {
      await expectPassThrough<List<DeliveryFeeSession>>(
        stub: (answer) => when(
          () => repository.getSessions(),
        ).thenAnswer((_) async => answer),
        run: () =>
            GetDeliveryFeeSessionsUseCase(repository)(const NoParameters()),
        value: [night],
        verifyForwarded: () => verify(() => repository.getSessions()),
      );
    });

    test('save it', () async {
      await expectPassThrough<List<DeliveryFeeSession>>(
        stub: (answer) => when(
          () => repository.saveSessions([night, lunch]),
        ).thenAnswer((_) async => answer),
        run: () => SaveDeliveryFeeSessionsUseCase(repository)([night, lunch]),
        value: [night, lunch],
        verifyForwarded: () =>
            verify(() => repository.saveSessions([night, lunch])),
      );
    });
  });
}
