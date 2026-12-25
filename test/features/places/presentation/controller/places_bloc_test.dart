import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/places/domain/entities/place.dart';
import 'package:delivery_manager/features/places/domain/usecases/places_usecases.dart';
import 'package:delivery_manager/features/places/presentation/controller/places_bloc.dart';
import 'package:delivery_manager/features/places/presentation/controller/places_event.dart';
import 'package:delivery_manager/features/places/presentation/controller/places_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetPlaces extends Mock implements GetPlacesUseCase {}

class _MockSetVisibility extends Mock implements SetPlaceVisibilityUseCase {}

/// The page of places: a page at a time, the search, and a place hidden or
/// shown again that changes its row where it is, or says why it failed while
/// the list stays.
void main() {
  late _MockGetPlaces getPlaces;
  late _MockSetVisibility setVisibility;

  const nour = Place(id: 9, name: 'Superette Nour', isStore: true, isHidden: true);
  const phare = Place(id: 4, name: 'Pizzeria Le Phare');
  const tajine = Place(id: 6, name: 'Le Tajine Bleu');

  PlacesPage page(List<Place> items, {int current = 1, int last = 1}) =>
      PlacesPage(items: items, currentPage: current, lastPage: last);

  const firstPage = PlacesState(
    status: PlacesStatus.loaded,
    items: [nour, phare],
    lastPage: 2,
  );

  setUpAll(() {
    registerFallbackValue(const PlacesQuery());
    registerFallbackValue(const PlaceVisibilityChange(id: 0, hidden: true));
  });

  setUp(() {
    getPlaces = _MockGetPlaces();
    setVisibility = _MockSetVisibility();
    when(() => getPlaces(const PlacesQuery()))
        .thenAnswer((_) async => Right(page([nour, phare], last: 2)));
  });

  PlacesBloc build() => PlacesBloc(getPlaces: getPlaces, setVisibility: setVisibility);

  group('the list', () {
    blocTest<PlacesBloc, PlacesState>(
      'comes a page at a time',
      build: build,
      act: (bloc) => bloc.add(const LoadPlacesEvent()),
      expect: () => [const PlacesState(), firstPage],
    );

    blocTest<PlacesBloc, PlacesState>(
      'adds the next page under the first',
      setUp: () => when(() => getPlaces(const PlacesQuery(page: 2)))
          .thenAnswer((_) async => Right(page([tajine], current: 2, last: 2))),
      build: build,
      seed: () => firstPage,
      act: (bloc) => bloc.add(const LoadPlacesEvent(page: 2)),
      expect: () => [
        firstPage.copyWith(isLoadingMore: true),
        firstPage.copyWith(items: [nour, phare, tajine], currentPage: 2),
      ],
    );

    blocTest<PlacesBloc, PlacesState>(
      'a next page that failed keeps the list and says why',
      setUp: () => when(() => getPlaces(const PlacesQuery(page: 2)))
          .thenAnswer((_) async => const Left(NetworkFailure('Network connection error'))),
      build: build,
      seed: () => firstPage,
      act: (bloc) => bloc.add(const LoadPlacesEvent(page: 2)),
      expect: () => [
        firstPage.copyWith(isLoadingMore: true),
        firstPage.copyWith(actionFailure: 'Network connection error'),
      ],
    );

    blocTest<PlacesBloc, PlacesState>(
      'a first page that failed says why',
      setUp: () => when(() => getPlaces(const PlacesQuery()))
          .thenAnswer((_) async => const Left(ServerFailure('Server error'))),
      build: build,
      act: (bloc) => bloc.add(const LoadPlacesEvent()),
      expect: () => [
        const PlacesState(),
        const PlacesState(status: PlacesStatus.error, errorMessage: 'Server error'),
      ],
    );

    blocTest<PlacesBloc, PlacesState>(
      'a search asks the first page of what it names',
      setUp: () => when(() => getPlaces(const PlacesQuery(search: 'pizza')))
          .thenAnswer((_) async => Right(page([phare]))),
      build: build,
      seed: () => firstPage,
      act: (bloc) => bloc.add(const LoadPlacesEvent(search: 'pizza')),
      expect: () => [
        firstPage.copyWith(status: PlacesStatus.loading, search: 'pizza'),
        firstPage.copyWith(search: 'pizza', items: [phare], lastPage: 1),
      ],
    );

    test('an answer for a search typed over is dropped', () async {
      final slow = Completer<Either<Failure, PlacesPage>>();
      when(() => getPlaces(const PlacesQuery(search: 'pi'))).thenAnswer((_) => slow.future);
      when(() => getPlaces(const PlacesQuery(search: 'pizza')))
          .thenAnswer((_) async => Right(page([phare])));
      final bloc = build();

      bloc.add(const LoadPlacesEvent(search: 'pi'));
      bloc.add(const LoadPlacesEvent(search: 'pizza'));
      await pumpEventQueue();
      slow.complete(Right(page([nour, phare, tajine])));
      await pumpEventQueue();

      expect(bloc.state.items, [phare]);
      await bloc.close();
    });
  });

  group('a change', () {
    const shownAgain = Place(id: 9, name: 'Superette Nour', isStore: true);
    const change = PlaceVisibilityChange(id: 9, hidden: false, tellOwner: true, message: 'Welcome back');

    blocTest<PlacesBloc, PlacesState>(
      'sends what the manager chose, and changes the row where it is',
      setUp: () => when(() => setVisibility(change)).thenAnswer((_) async => const Right(shownAgain)),
      build: build,
      seed: () => firstPage,
      act: (bloc) => bloc.add(
        const SetPlaceVisibilityEvent(id: 9, hidden: false, tellOwner: true, message: 'Welcome back'),
      ),
      expect: () => [
        firstPage.copyWith(busyId: 9),
        firstPage.copyWith(items: [shownAgain, phare]),
      ],
      verify: (_) => verify(() => setVisibility(change)).called(1),
    );

    blocTest<PlacesBloc, PlacesState>(
      'that failed keeps the row and says why',
      setUp: () => when(() => setVisibility(any()))
          .thenAnswer((_) async => const Left(ServerFailure('Restaurant not found.'))),
      build: build,
      seed: () => firstPage,
      act: (bloc) => bloc.add(const SetPlaceVisibilityEvent(id: 4, hidden: true)),
      expect: () => [
        firstPage.copyWith(busyId: 4),
        firstPage.copyWith(actionFailure: 'Restaurant not found.'),
      ],
    );

    blocTest<PlacesBloc, PlacesState>(
      'waits for the one being sent: a second tap sends nothing',
      build: build,
      seed: () => firstPage.copyWith(busyId: 9),
      act: (bloc) => bloc.add(const SetPlaceVisibilityEvent(id: 4, hidden: true)),
      expect: () => const <PlacesState>[],
      verify: (_) => verifyNever(() => setVisibility(any())),
    );

    blocTest<PlacesBloc, PlacesState>(
      'a failure said once is cleared',
      build: build,
      seed: () => firstPage.copyWith(actionFailure: 'Restaurant not found.'),
      act: (bloc) => bloc.add(const ClearPlacesFailureEvent()),
      expect: () => [firstPage],
    );
  });
}
