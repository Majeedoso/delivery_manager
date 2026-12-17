import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/domain/entities/delivery_fee_session.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/controller/delivery_fee_sessions_bloc.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/controller/delivery_fee_sessions_event.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/controller/delivery_fee_sessions_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';

/// The delivery fee by hour page's state: the week of slots in the week's
/// order. A save sends the whole week and the slots the server kept replace
/// it; one that fails says why while the week stays.
void main() {
  late MockGetDeliveryFeeSessionsUseCase getSessions;
  late MockSaveDeliveryFeeSessionsUseCase saveSessions;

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
  );
  const morning = DeliveryFeeSession(
    day: 'sunday',
    startTime: '08:00',
    endTime: '10:00',
    pricePerMeter: 0.02,
    isActive: false,
  );

  setUpAll(registerFallbacks);

  setUp(() {
    getSessions = MockGetDeliveryFeeSessionsUseCase();
    saveSessions = MockSaveDeliveryFeeSessionsUseCase();
    when(
      () => getSessions(any()),
    ).thenAnswer((_) async => const Right([night, lunch]));
  });

  DeliveryFeeSessionsBloc build() => DeliveryFeeSessionsBloc(
    getSessions: getSessions,
    saveSessions: saveSessions,
  );

  const loaded = DeliveryFeeSessionsState(
    status: DeliveryFeeSessionsStatus.loaded,
    sessions: [lunch, night],
  );

  group('the week', () {
    blocTest<DeliveryFeeSessionsBloc, DeliveryFeeSessionsState>(
      'comes by day from Sunday, then by start',
      build: build,
      act: (bloc) => bloc.add(const LoadDeliveryFeeSessionsEvent()),
      expect: () => [const DeliveryFeeSessionsState(), loaded],
    );

    blocTest<DeliveryFeeSessionsBloc, DeliveryFeeSessionsState>(
      'that cannot be read says why',
      setUp: () => when(() => getSessions(any())).thenAnswer(
        (_) async => const Left(NetworkFailure('Network connection error')),
      ),
      build: build,
      act: (bloc) => bloc.add(const LoadDeliveryFeeSessionsEvent()),
      expect: () => [
        const DeliveryFeeSessionsState(),
        const DeliveryFeeSessionsState(
          status: DeliveryFeeSessionsStatus.error,
          errorMessage: 'Network connection error',
        ),
      ],
    );
  });

  group('the week saved', () {
    blocTest<DeliveryFeeSessionsBloc, DeliveryFeeSessionsState>(
      'sends every slot, and keeps what the server kept, in order',
      setUp: () => when(
        () => saveSessions(any()),
      ).thenAnswer((_) async => const Right([night, lunch, morning])),
      build: build,
      seed: () => loaded,
      act: (bloc) =>
          bloc.add(const SaveDeliveryFeeSessionsEvent([lunch, night, morning])),
      expect: () => [
        loaded.copyWith(saving: true),
        loaded.copyWith(sessions: [morning, lunch, night]),
      ],
      verify: (_) =>
          verify(() => saveSessions([lunch, night, morning])).called(1),
    );

    blocTest<DeliveryFeeSessionsBloc, DeliveryFeeSessionsState>(
      'refused: the week stays, and why is said',
      setUp: () => when(() => saveSessions(any())).thenAnswer(
        (_) async => const Left(ServerFailure('Two slots switched on overlap')),
      ),
      build: build,
      seed: () => loaded,
      act: (bloc) => bloc.add(const SaveDeliveryFeeSessionsEvent([night])),
      expect: () => [
        loaded.copyWith(saving: true),
        loaded.copyWith(actionFailure: 'Two slots switched on overlap'),
      ],
    );

    blocTest<DeliveryFeeSessionsBloc, DeliveryFeeSessionsState>(
      'a second save while the first is sent: ignored',
      setUp: () {
        final answer = Completer<Either<Failure, List<DeliveryFeeSession>>>();
        when(() => saveSessions(any())).thenAnswer((_) => answer.future);
        Future.delayed(
          const Duration(milliseconds: 50),
          () => answer.complete(const Right([night])),
        );
      },
      build: build,
      seed: () => loaded,
      act: (bloc) async {
        bloc.add(const SaveDeliveryFeeSessionsEvent([night]));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const SaveDeliveryFeeSessionsEvent([night]));
      },
      wait: const Duration(milliseconds: 100),
      verify: (_) => verify(() => saveSessions(any())).called(1),
    );
  });

  blocTest<DeliveryFeeSessionsBloc, DeliveryFeeSessionsState>(
    'once said, a failure is cleared',
    build: build,
    seed: () => loaded.copyWith(actionFailure: 'Request timeout'),
    act: (bloc) => bloc.add(const ClearDeliveryFeeSessionFailureEvent()),
    expect: () => [loaded],
  );
}
