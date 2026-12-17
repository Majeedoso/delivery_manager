import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/rain_fee/data/datasource/rain_fee_remote_data_source.dart';
import 'package:delivery_manager/features/rain_fee/data/models/rain_fee_model.dart';
import 'package:delivery_manager/features/rain_fee/data/repository/rain_fee_repository_impl.dart';
import 'package:delivery_manager/features/rain_fee/domain/entities/rain_fee.dart';
import 'package:delivery_manager/features/rain_fee/domain/repository/base_rain_fee_repository.dart';
import 'package:delivery_manager/features/rain_fee/domain/usecases/rain_fee_usecases.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/api_json.dart';
import '../../../helpers/fake_backend.dart';
import '../../../helpers/locator.dart';
import '../../../helpers/usecases.dart';

class _MockSource extends Mock implements BaseRainFeeRemoteDataSource {}

class _MockRepository extends Mock implements BaseRainFeeRepository {}

/// The delivery fee in the rain (the owner's ask, 2026-12-17), as the
/// server's `/manager/rain-fee` keeps it (RainFeeController): while met.no
/// forecasts rain at the centre of the customer's delivery zone, the fee gets
/// the extra of the highest level the rain reaches. The manager saves the
/// levels whole, and may force a level, or no rain, for a few hours. Every
/// answer carries the page as it stands.
void main() {
  const pagePath = '/manager/rain-fee';
  const levelsPath = '/manager/rain-fee-levels';
  const overridePath = '/manager/rain-override';
  const light = RainFeeLevel(minMmPerHour: 0.5, extraFee: 30);
  const heavy = RainFeeLevel(minMmPerHour: 5, extraFee: 100);
  final page = RainFee(
    enabled: true,
    levels: const [light, heavy],
    forced: RainOverride(
      mmPerHour: 2,
      endsAt: DateTime.utc(2026, 10, 2, 14, 30),
      by: 'Amine',
    ),
    now: const [
      RainZoneNow(zoneId: 4, zoneName: 'Algiers', mm: 1.4, extra: 30),
      RainZoneNow(zoneId: 5, zoneName: 'Oran', mm: null, extra: 0),
    ],
  );
  Map<String, dynamic> pageJson({bool withOverride = true}) => rainFeeJson(
    levels: [
      rainFeeLevelJson(minMmPerHour: 0.5, extraFee: 30),
      rainFeeLevelJson(id: 2, minMmPerHour: 5, extraFee: 100),
    ],
    override: withOverride
        ? {'mm_per_hour': 2, 'ends_at': '2026-10-02T14:30:00Z', 'by': 'Amine'}
        : null,
    now: [
      rainZoneJson(),
      rainZoneJson(zoneId: 5, zoneName: 'Oran', mm: null, extra: 0),
    ],
  );

  setUpAll(() {
    registerFallbackValue(<RainFeeLevel>[]);
    registerFallbackValue(const ForceRainParameters(mmPerHour: 0, hours: 1));
  });

  group('the page', () {
    test('reads the switch, the levels, the override and each zone', () {
      expect(rainFeeFromJson(pageJson()['data']), page);
    });

    test('whole amounts, which PHP sends as integers', () {
      final read = rainFeeFromJson(
        rainFeeJson(
          levels: [rainFeeLevelJson(minMmPerHour: 2, extraFee: 60)],
          now: [rainZoneJson(mm: 0, extra: 0)],
        )['data'],
      );

      expect(read.levels.single.minMmPerHour, 2.0);
      expect(read.levels.single.mmText, '2');
      expect(read.now.single.mm, 0.0);
      expect(light.mmText, '0.5');
    });

    test('no override: the forecast decides', () {
      expect(rainFeeFromJson(pageJson(withOverride: false)['data']).forced,
          isNull);
    });

    test('an override whose manager is gone names nobody', () {
      final read = rainFeeFromJson(
        rainFeeJson(
          override: {
            'mm_per_hour': 0,
            'ends_at': '2026-10-02T14:30:00Z',
            'by': null,
          },
        )['data'],
      );

      expect(read.forced!.by, isNull);
      expect(read.forced!.noRain, isTrue);
    });

    test('the levels are sent whole: each with its rain and its extra', () {
      expect(rainFeeLevelsBody([light, heavy]), {
        'levels': [
          {'min_mm_per_hour': 0.5, 'extra_fee': 30},
          {'min_mm_per_hour': 5.0, 'extra_fee': 100},
        ],
      });
    });
  });

  group('the server', () {
    late FakeBackend backend;
    late RainFeeRemoteDataSource source;

    setUp(() {
      backend = FakeBackend();
      source = RainFeeRemoteDataSource(
        dio: testDio(backend),
        logger: silentLogger(),
      );
    });

    test('reads the page', () async {
      backend.reply('GET', pagePath, body: pageJson());

      expect(await source.getRainFee(), page);
    });

    test('saves the levels whole, and reads back the page', () async {
      backend.reply('PUT', levelsPath, body: pageJson());

      expect(await source.saveLevels([light, heavy]), page);
      expect(
        backend.last('PUT', levelsPath).json,
        rainFeeLevelsBody([light, heavy]),
      );
    });

    test('no level left: rain adds nothing', () async {
      backend.reply('PUT', levelsPath, body: rainFeeJson());

      expect((await source.saveLevels([])).levels, isEmpty);
      expect(backend.last('PUT', levelsPath).json, {'levels': []});
    });

    test('forces the rain for the hours chosen, and reads back the page',
        () async {
      backend.reply('POST', overridePath, body: pageJson());

      expect(await source.forceRain(mmPerHour: 2, hours: 3), page);
      expect(backend.last('POST', overridePath).json, {
        'mm_per_hour': 2.0,
        'hours': 3,
      });
    });

    test('stops the override, and reads back the page', () async {
      backend.reply('DELETE', overridePath, body: pageJson(withOverride: false));

      expect((await source.stopRain()).forced, isNull);
      expect(backend.last('DELETE', overridePath).method, 'DELETE');
    });

    group('a failed request', () {
      test('offline: the network failed', () async {
        backend.fail('GET', pagePath, DioExceptionType.connectionError);

        await expectLater(
          source.getRainFee(),
          throwsA(
            isA<NetworkException>().having(
              (e) => e.message,
              'message',
              'Network connection error',
            ),
          ),
        );
      });

      test('levels the server refuses say why', () async {
        const twice = 'Two levels have the same amount of rain.';
        backend.reply(
          'PUT',
          levelsPath,
          status: 422,
          body: validationError({
            'levels.1.min_mm_per_hour': [twice],
          }),
        );

        await expectLater(
          source.saveLevels([light, light]),
          throwsA(
            isA<ServerException>().having((e) => e.message, 'message', twice),
          ),
        );
      });
    });
  });

  group('the repository', () {
    late _MockSource source;
    late RainFeeRepositoryImpl repository;

    setUp(() {
      source = _MockSource();
      repository = RainFeeRepositoryImpl(remoteDataSource: source);
    });

    test('passes the page through, whatever was done', () async {
      when(() => source.getRainFee()).thenAnswer((_) async => page);
      when(() => source.saveLevels(any())).thenAnswer((_) async => page);
      when(
        () => source.forceRain(mmPerHour: 2, hours: 3),
      ).thenAnswer((_) async => page);
      when(() => source.stopRain()).thenAnswer((_) async => page);

      expect(await repository.getRainFee(), Right<Failure, RainFee>(page));
      expect(
        await repository.saveLevels([light]),
        Right<Failure, RainFee>(page),
      );
      expect(
        await repository.forceRain(mmPerHour: 2, hours: 3),
        Right<Failure, RainFee>(page),
      );
      expect(await repository.stopRain(), Right<Failure, RainFee>(page));
      verify(() => source.saveLevels([light])).called(1);
    });

    test('a server\'s reason is a server failure, with its words', () async {
      when(() => source.saveLevels(any())).thenAnswer(
        (_) async => throw const ServerException(message: 'Validation failed'),
      );

      expect(
        await repository.saveLevels([light]),
        const Left<Failure, RainFee>(ServerFailure('Validation failed')),
      );
    });

    test('the network is a network failure', () async {
      when(() => source.getRainFee()).thenAnswer(
        (_) async =>
            throw const NetworkException(message: 'Network connection error'),
      );

      expect(
        await repository.getRainFee(),
        const Left<Failure, RainFee>(
          NetworkFailure('Network connection error'),
        ),
      );
    });
  });

  group('the use cases', () {
    late _MockRepository repository;

    setUp(() => repository = _MockRepository());

    test('get the page', () async {
      await expectPassThrough<RainFee>(
        stub: (answer) =>
            when(() => repository.getRainFee()).thenAnswer((_) async => answer),
        run: () => GetRainFeeUseCase(repository)(const NoParameters()),
        value: page,
        verifyForwarded: () => verify(() => repository.getRainFee()),
      );
    });

    test('save the levels', () async {
      await expectPassThrough<RainFee>(
        stub: (answer) => when(
          () => repository.saveLevels([light, heavy]),
        ).thenAnswer((_) async => answer),
        run: () => SaveRainFeeLevelsUseCase(repository)([light, heavy]),
        value: page,
        verifyForwarded: () =>
            verify(() => repository.saveLevels([light, heavy])),
      );
    });

    test('force the rain', () async {
      await expectPassThrough<RainFee>(
        stub: (answer) => when(
          () => repository.forceRain(mmPerHour: 2, hours: 3),
        ).thenAnswer((_) async => answer),
        run: () => ForceRainUseCase(repository)(
          const ForceRainParameters(mmPerHour: 2, hours: 3),
        ),
        value: page,
        verifyForwarded: () =>
            verify(() => repository.forceRain(mmPerHour: 2, hours: 3)),
      );
    });

    test('stop it', () async {
      await expectPassThrough<RainFee>(
        stub: (answer) =>
            when(() => repository.stopRain()).thenAnswer((_) async => answer),
        run: () => StopRainUseCase(repository)(const NoParameters()),
        value: page,
        verifyForwarded: () => verify(() => repository.stopRain()),
      );
    });
  });
}
