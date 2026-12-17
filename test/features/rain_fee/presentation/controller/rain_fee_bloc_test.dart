import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/rain_fee/domain/entities/rain_fee.dart';
import 'package:delivery_manager/features/rain_fee/domain/usecases/rain_fee_usecases.dart';
import 'package:delivery_manager/features/rain_fee/presentation/controller/rain_fee_bloc.dart';
import 'package:delivery_manager/features/rain_fee/presentation/controller/rain_fee_event.dart';
import 'package:delivery_manager/features/rain_fee/presentation/controller/rain_fee_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';

/// The rain page's state: the page as the server keeps it. Saving the
/// levels, forcing the rain and stopping it each answer the page as it then
/// stands, which replaces it; one that fails says why while the page stays.
void main() {
  late MockGetRainFeeUseCase getRainFee;
  late MockSaveRainFeeLevelsUseCase saveLevels;
  late MockForceRainUseCase forceRain;
  late MockStopRainUseCase stopRain;

  const light = RainFeeLevel(minMmPerHour: 0.5, extraFee: 30);
  const heavy = RainFeeLevel(minMmPerHour: 5, extraFee: 100);
  const algiers = RainZoneNow(
    zoneId: 4,
    zoneName: 'Algiers',
    mm: 0,
    extra: 0,
  );
  const page = RainFee(enabled: true, levels: [light], now: [algiers]);
  const saved = RainFee(enabled: true, levels: [light, heavy], now: [algiers]);
  final forced = RainFee(
    enabled: true,
    levels: const [light],
    forced: RainOverride(
      mmPerHour: 0.5,
      endsAt: DateTime.utc(2026, 10, 2, 14, 30),
      by: 'Amine',
    ),
    now: const [
      RainZoneNow(zoneId: 4, zoneName: 'Algiers', mm: 0, extra: 30),
    ],
  );

  setUpAll(registerFallbacks);

  setUp(() {
    getRainFee = MockGetRainFeeUseCase();
    saveLevels = MockSaveRainFeeLevelsUseCase();
    forceRain = MockForceRainUseCase();
    stopRain = MockStopRainUseCase();
    when(() => getRainFee(any())).thenAnswer((_) async => const Right(page));
  });

  RainFeeBloc build() => RainFeeBloc(
    getRainFee: getRainFee,
    saveLevels: saveLevels,
    forceRain: forceRain,
    stopRain: stopRain,
  );

  const loaded = RainFeeState(status: RainFeeStatus.loaded, rainFee: page);

  group('the page', () {
    blocTest<RainFeeBloc, RainFeeState>(
      'is read',
      build: build,
      act: (bloc) => bloc.add(const LoadRainFeeEvent()),
      expect: () => [const RainFeeState(), loaded],
    );

    blocTest<RainFeeBloc, RainFeeState>(
      'that cannot be read says why',
      setUp: () => when(() => getRainFee(any())).thenAnswer(
        (_) async => const Left(NetworkFailure('Network connection error')),
      ),
      build: build,
      act: (bloc) => bloc.add(const LoadRainFeeEvent()),
      expect: () => [
        const RainFeeState(),
        const RainFeeState(
          status: RainFeeStatus.error,
          errorMessage: 'Network connection error',
        ),
      ],
    );
  });

  group('a change', () {
    blocTest<RainFeeBloc, RainFeeState>(
      'the levels saved: the page the server answers replaces it',
      setUp: () => when(
        () => saveLevels(any()),
      ).thenAnswer((_) async => const Right(saved)),
      build: build,
      seed: () => loaded,
      act: (bloc) => bloc.add(const SaveRainFeeLevelsEvent([light, heavy])),
      expect: () => [
        loaded.copyWith(busy: RainFeeAction.saveLevels),
        loaded.copyWith(rainFee: saved, done: RainFeeAction.saveLevels),
      ],
      verify: (_) => verify(() => saveLevels([light, heavy])).called(1),
    );

    blocTest<RainFeeBloc, RainFeeState>(
      'the forecast overridden for the hours chosen',
      setUp: () =>
          when(() => forceRain(any())).thenAnswer((_) async => Right(forced)),
      build: build,
      seed: () => loaded,
      act: (bloc) => bloc.add(const ForceRainEvent(mmPerHour: 0.5, hours: 3)),
      expect: () => [
        loaded.copyWith(busy: RainFeeAction.force),
        loaded.copyWith(rainFee: forced, done: RainFeeAction.force),
      ],
      verify: (_) => verify(
        () => forceRain(const ForceRainParameters(mmPerHour: 0.5, hours: 3)),
      ).called(1),
    );

    blocTest<RainFeeBloc, RainFeeState>(
      'the override stopped: the forecast decides again',
      setUp: () =>
          when(() => stopRain(any())).thenAnswer((_) async => const Right(page)),
      build: build,
      seed: () => loaded.copyWith(rainFee: forced),
      act: (bloc) => bloc.add(const StopRainEvent()),
      expect: () => [
        loaded.copyWith(rainFee: forced, busy: RainFeeAction.stop),
        loaded.copyWith(done: RainFeeAction.stop),
      ],
      verify: (_) => verify(() => stopRain(const NoParameters())).called(1),
    );

    blocTest<RainFeeBloc, RainFeeState>(
      'refused: the page stays, and why is said',
      setUp: () => when(() => saveLevels(any())).thenAnswer(
        (_) async => const Left(
          ServerFailure('Two levels have the same amount of rain.'),
        ),
      ),
      build: build,
      seed: () => loaded,
      act: (bloc) => bloc.add(const SaveRainFeeLevelsEvent([light, light])),
      expect: () => [
        loaded.copyWith(busy: RainFeeAction.saveLevels),
        loaded.copyWith(
          actionFailure: 'Two levels have the same amount of rain.',
        ),
      ],
    );

    blocTest<RainFeeBloc, RainFeeState>(
      'a second change while the first is sent: ignored',
      setUp: () {
        final answer = Completer<Either<Failure, RainFee>>();
        when(() => saveLevels(any())).thenAnswer((_) => answer.future);
        Future.delayed(
          const Duration(milliseconds: 50),
          () => answer.complete(const Right(saved)),
        );
      },
      build: build,
      seed: () => loaded,
      act: (bloc) async {
        bloc.add(const SaveRainFeeLevelsEvent([light, heavy]));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const StopRainEvent());
      },
      wait: const Duration(milliseconds: 100),
      verify: (_) {
        verify(() => saveLevels(any())).called(1);
        verifyNever(() => stopRain(any()));
      },
    );
  });

  blocTest<RainFeeBloc, RainFeeState>(
    'once said, what came of a change is cleared',
    build: build,
    seed: () => loaded.copyWith(
      done: RainFeeAction.force,
      actionFailure: 'Request timeout',
    ),
    act: (bloc) => bloc.add(const ClearRainFeeOutcomeEvent()),
    expect: () => [loaded],
  );
}
