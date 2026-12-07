import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/commissions/data/models/commission_model.dart';
import 'package:delivery_manager/features/commissions/domain/entities/commission.dart';
import 'package:delivery_manager/features/commissions/presentation/controller/commissions_bloc.dart';
import 'package:delivery_manager/features/commissions/presentation/controller/commissions_event.dart';
import 'package:delivery_manager/features/commissions/presentation/controller/commissions_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/api_json.dart';
import '../../../../helpers/fakes.dart';

/// The commissions page's state: the restaurants (or drivers) by name, a
/// page at a time, the search, and a rate set that replaces its row or says
/// why it failed while the list stays. Each request says whose.
void main() {
  late MockGetCommissionsUseCase getCommissions;
  late MockSetCommissionUseCase setCommission;
  const restaurants = CommissionParty.restaurants;
  const drivers = CommissionParty.drivers;

  Commission restaurant(int id, String name, {num? own}) =>
      CommissionModel.fromJson(
        commissionJson(id: id, name: name, own: own, effective: own ?? 10),
        restaurants,
      );

  final phare = restaurant(4, 'Pizzeria Le Phare');
  final zoubida = restaurant(5, 'Chez Zoubida', own: 0);
  final tajine = restaurant(6, 'Le Tajine Bleu');

  CommissionsPage page(
    List<Commission> items, {
    int current = 1,
    int last = 1,
  }) => CommissionsPage(
    items: items,
    globalPercentage: 10,
    currentPage: current,
    lastPage: last,
  );

  final firstPage = CommissionsState(
    status: CommissionsStatus.loaded,
    items: [phare, zoubida],
    globalPercentage: 10,
    lastPage: 2,
  );

  setUpAll(registerFallbacks);

  setUp(() {
    getCommissions = MockGetCommissionsUseCase();
    setCommission = MockSetCommissionUseCase();
    when(
      () => getCommissions(const CommissionsQuery(party: restaurants)),
    ).thenAnswer((_) async => Right(page([phare, zoubida], last: 2)));
  });

  CommissionsBloc build() => CommissionsBloc(
    getCommissions: getCommissions,
    setCommission: setCommission,
  );

  group('the list', () {
    blocTest<CommissionsBloc, CommissionsState>(
      'comes a page at a time, with the global rate',
      build: build,
      act: (bloc) => bloc.add(const LoadCommissionsEvent(party: restaurants)),
      expect: () => [const CommissionsState(), firstPage],
    );

    blocTest<CommissionsBloc, CommissionsState>(
      'the drivers\' are asked as drivers\'',
      setUp: () => when(
        () => getCommissions(const CommissionsQuery(party: drivers)),
      ).thenAnswer((_) async => Right(page([]))),
      build: build,
      act: (bloc) => bloc.add(const LoadCommissionsEvent(party: drivers)),
      verify: (_) => verify(
        () => getCommissions(const CommissionsQuery(party: drivers)),
      ).called(1),
    );

    blocTest<CommissionsBloc, CommissionsState>(
      'the next page is added below, as the list is scrolled',
      setUp: () => when(
        () => getCommissions(const CommissionsQuery(party: restaurants, page: 2)),
      ).thenAnswer((_) async => Right(page([tajine], current: 2, last: 2))),
      build: build,
      seed: () => firstPage,
      act: (bloc) =>
          bloc.add(const LoadCommissionsEvent(party: restaurants, page: 2)),
      expect: () => [
        firstPage.copyWith(isLoadingMore: true),
        firstPage.copyWith(items: [phare, zoubida, tajine], currentPage: 2),
      ],
      verify: (bloc) => expect(bloc.state.hasMore, isFalse),
    );

    blocTest<CommissionsBloc, CommissionsState>(
      'a next page that fails keeps the list, and says why once',
      setUp: () => when(
        () => getCommissions(const CommissionsQuery(party: restaurants, page: 2)),
      ).thenAnswer(
        (_) async => const Left(NetworkFailure('Network connection error')),
      ),
      build: build,
      seed: () => firstPage,
      act: (bloc) =>
          bloc.add(const LoadCommissionsEvent(party: restaurants, page: 2)),
      expect: () => [
        firstPage.copyWith(isLoadingMore: true),
        firstPage.copyWith(actionFailure: 'Network connection error'),
      ],
    );

    blocTest<CommissionsBloc, CommissionsState>(
      'that cannot be read says why',
      setUp: () => when(() => getCommissions(any())).thenAnswer(
        (_) async => const Left(NetworkFailure('Network connection error')),
      ),
      build: build,
      act: (bloc) => bloc.add(const LoadCommissionsEvent(party: restaurants)),
      expect: () => [
        const CommissionsState(),
        const CommissionsState(
          status: CommissionsStatus.error,
          errorMessage: 'Network connection error',
        ),
      ],
    );
  });

  group('a search', () {
    blocTest<CommissionsBloc, CommissionsState>(
      'asks the first page of the name, and keeps it for the next pages',
      setUp: () {
        when(
          () => getCommissions(
            const CommissionsQuery(party: restaurants, search: 'tajine'),
          ),
        ).thenAnswer((_) async => Right(page([tajine])));
      },
      build: build,
      seed: () => firstPage,
      act: (bloc) => bloc.add(
        const LoadCommissionsEvent(party: restaurants, search: 'tajine'),
      ),
      expect: () => [
        firstPage.copyWith(status: CommissionsStatus.loading, search: 'tajine'),
        firstPage.copyWith(search: 'tajine', items: [tajine], lastPage: 1),
      ],
    );

    blocTest<CommissionsBloc, CommissionsState>(
      'an answer to a search typed over is dropped',
      setUp: () {
        final slow = Completer<Either<Failure, CommissionsPage>>();
        when(
          () => getCommissions(
            const CommissionsQuery(party: restaurants, search: 'ta'),
          ),
        ).thenAnswer((_) => slow.future);
        when(
          () => getCommissions(
            const CommissionsQuery(party: restaurants, search: 'tajine'),
          ),
        ).thenAnswer((_) async {
          // The first answer comes last
          Future<void>.delayed(
            Duration.zero,
            () => slow.complete(Right(page([phare, tajine]))),
          );
          return Right(page([tajine]));
        });
      },
      build: build,
      act: (bloc) async {
        bloc.add(const LoadCommissionsEvent(party: restaurants, search: 'ta'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const LoadCommissionsEvent(party: restaurants, search: 'tajine'),
        );
      },
      wait: const Duration(milliseconds: 10),
      verify: (bloc) =>
          expect(bloc.state.items, [tajine], reason: 'not ta\'s page'),
    );
  });

  group('a rate set', () {
    blocTest<CommissionsBloc, CommissionsState>(
      'replaces its row with the server\'s answer',
      setUp: () => when(
        () => setCommission(
          const CommissionChange(party: restaurants, id: 4, percentage: 7.5),
        ),
      ).thenAnswer(
        (_) async => Right(restaurant(4, 'Pizzeria Le Phare', own: 7.5)),
      ),
      build: build,
      seed: () => firstPage,
      act: (bloc) => bloc.add(
        const SetCommissionEvent(party: restaurants, id: 4, percentage: 7.5),
      ),
      expect: () => [
        firstPage.copyWith(busyId: 4),
        firstPage.copyWith(
          items: [restaurant(4, 'Pizzeria Le Phare', own: 7.5), zoubida],
        ),
      ],
    );

    blocTest<CommissionsBloc, CommissionsState>(
      'the global rate back: null is sent, for whom the page shows',
      setUp: () => when(
        () => setCommission(const CommissionChange(party: drivers, id: 5)),
      ).thenAnswer((_) async => Right(restaurant(5, 'Chez Zoubida'))),
      build: build,
      seed: () => firstPage,
      act: (bloc) =>
          bloc.add(const SetCommissionEvent(party: drivers, id: 5)),
      expect: () => [
        firstPage.copyWith(busyId: 5),
        firstPage.copyWith(items: [phare, restaurant(5, 'Chez Zoubida')]),
      ],
    );

    blocTest<CommissionsBloc, CommissionsState>(
      'refused: the list stays, and why is said',
      setUp: () => when(() => setCommission(any())).thenAnswer(
        (_) async => const Left(ServerFailure('Restaurant not found.')),
      ),
      build: build,
      seed: () => firstPage,
      act: (bloc) => bloc.add(
        const SetCommissionEvent(party: restaurants, id: 4, percentage: 5),
      ),
      expect: () => [
        firstPage.copyWith(busyId: 4),
        firstPage.copyWith(actionFailure: 'Restaurant not found.'),
      ],
    );

    blocTest<CommissionsBloc, CommissionsState>(
      'a second rate while the first is sent is not sent',
      build: build,
      seed: () => firstPage.copyWith(busyId: 4),
      act: (bloc) => bloc.add(
        const SetCommissionEvent(party: restaurants, id: 5, percentage: 3),
      ),
      expect: () => <CommissionsState>[],
      verify: (_) => verifyNever(() => setCommission(any())),
    );

    blocTest<CommissionsBloc, CommissionsState>(
      'the reason said, the page clears it',
      build: build,
      seed: () => firstPage.copyWith(actionFailure: 'Restaurant not found.'),
      act: (bloc) => bloc.add(const ClearCommissionFailureEvent()),
      expect: () => [firstPage],
    );
  });
}
