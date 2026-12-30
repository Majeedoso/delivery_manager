import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/places/data/datasource/places_remote_data_source.dart';
import 'package:delivery_manager/features/places/data/models/place_model.dart';
import 'package:delivery_manager/features/places/data/repository/places_repository_impl.dart';
import 'package:delivery_manager/features/places/domain/entities/place.dart';
import 'package:delivery_manager/features/places/domain/repository/base_places_repository.dart';
import 'package:delivery_manager/features/places/domain/usecases/places_usecases.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/api_json.dart';
import '../../../helpers/fake_backend.dart';
import '../../../helpers/locator.dart';
import '../../../helpers/usecases.dart';
import '../places_json.dart';

class _MockSource extends Mock implements BasePlacesRemoteDataSource {}

class _MockRepository extends Mock implements BasePlacesRepository {}

/// The restaurants and stores the manager hides from customers or shows again
/// (the owner's ask, 2026-12-25), as the server lists them
/// (`/manager/places`) and changes them (`/manager/places/{id}/visibility`).
void main() {
  const hide = PlaceVisibilityChange(id: 4, hidden: true);

  setUpAll(() {
    registerFallbackValue(const PlacesQuery());
    registerFallbackValue(hide);
  });

  group('a place', () {
    test('a restaurant shown, a store hidden', () {
      final restaurant = PlaceModel.fromJson(placeJson());
      final store = PlaceModel.fromJson(
        placeJson(id: 9, name: 'Superette Nour', storeType: 'store', kindId: 5, hidden: true),
      );

      expect(restaurant.isStore, isFalse);
      expect(restaurant.isHidden, isFalse);
      expect(store.isStore, isTrue);
      expect(store.isHidden, isTrue);
      expect(store.kindId, 5);
    });

    test('one a server sends without the fields is a shown restaurant', () {
      final bare = PlaceModel.fromJson({'id': 3});

      expect(bare.name, '');
      expect(bare.isStore, isFalse);
      expect(bare.isHidden, isFalse);
      expect(bare.kindId, isNull);
    });
  });

  group('the server', () {
    late FakeBackend backend;
    late PlacesRemoteDataSource source;

    setUp(() {
      backend = FakeBackend();
      source = PlacesRemoteDataSource(dio: testDio(backend), logger: silentLogger());
    });

    test('lists a page, 10 at a time, with the name searched', () async {
      backend.reply(
        'GET',
        '/manager/places',
        body: placesJson([
          placeJson(id: 9, name: 'Superette Nour', storeType: 'store', hidden: true),
          placeJson(),
        ], currentPage: 2, lastPage: 3),
      );

      final page = await source.getPlaces(const PlacesQuery(page: 2, search: 'nour'));

      expect(page.items.map((place) => place.name), ['Superette Nour', 'Pizzeria Le Phare']);
      expect(page.currentPage, 2);
      expect(page.lastPage, 3);
      expect(backend.last('GET', '/manager/places').query, {
        'page': 2,
        'per_page': 10,
        'search': 'nour',
      });
    });

    test('hides a place without telling its owner', () async {
      backend.reply(
        'PUT',
        '/manager/places/4/visibility',
        body: ok(placeJson(hidden: true)),
      );

      final place = await source.setVisibility(hide);

      expect(place.isHidden, isTrue);
      expect(backend.last('PUT', '/manager/places/4/visibility').json, {
        'hidden': true,
        'tell_owner': false,
      });
    });

    test('tells the owner, with the manager\'s words trimmed', () async {
      backend.reply(
        'PUT',
        '/manager/places/4/visibility',
        body: ok(placeJson()),
      );

      await source.setVisibility(
        const PlaceVisibilityChange(id: 4, hidden: false, tellOwner: true, message: '  Welcome back  '),
      );

      expect(backend.last('PUT', '/manager/places/4/visibility').json, {
        'hidden': false,
        'tell_owner': true,
        'message': 'Welcome back',
      });
    });

    test('sends no words when the owner is not told', () async {
      backend.reply(
        'PUT',
        '/manager/places/4/visibility',
        body: ok(placeJson(hidden: true)),
      );

      await source.setVisibility(
        const PlaceVisibilityChange(id: 4, hidden: true, message: 'typed, then switched off'),
      );

      expect(
        backend.last('PUT', '/manager/places/4/visibility').json,
        isNot(contains('message')),
      );
    });

    test('sends a message to a place\'s owner', () async {
      backend.reply('POST', '/manager/places/4/tell-owner', body: ok(null));

      await source.tellOwner((id: 4, message: 'We fixed your prices'));

      expect(backend.last('POST', '/manager/places/4/tell-owner').json, {
        'message': 'We fixed your prices',
      });
    });

    group('a failed request', () {
      test('offline: the network failed', () async {
        backend.fail('GET', '/manager/places', DioExceptionType.connectionError);

        await expectLater(
          source.getPlaces(const PlacesQuery()),
          throwsA(isA<NetworkException>()),
        );
      });

      test('a place that no longer exists says why', () async {
        backend.reply(
          'PUT',
          '/manager/places/4/visibility',
          status: 404,
          body: {'success': false, 'message': 'Restaurant not found.'},
        );

        await expectLater(
          source.setVisibility(hide),
          throwsA(
            isA<ServerException>().having((e) => e.message, 'message', 'Restaurant not found.'),
          ),
        );
      });
    });
  });

  group('the repository', () {
    late _MockSource source;
    late PlacesRepositoryImpl repository;
    final place = PlaceModel.fromJson(placeJson(hidden: true));

    setUp(() {
      source = _MockSource();
      repository = PlacesRepositoryImpl(remoteDataSource: source);
    });

    test('passes a change through', () async {
      when(() => source.setVisibility(any())).thenAnswer((_) async => place);

      expect(await repository.setVisibility(hide), Right<Failure, Place>(place));
    });

    test('passes a message to the owner through', () async {
      const message = (id: 4, message: 'We fixed your prices');
      when(() => source.tellOwner(message)).thenAnswer((_) async {});

      expect((await repository.tellOwner(message)).isRight(), isTrue);
      verify(() => source.tellOwner(message));
    });

    test('a server\'s reason is a server failure, with its words', () async {
      when(() => source.setVisibility(any())).thenAnswer(
        (_) async => throw const ServerException(message: 'Restaurant not found.'),
      );

      expect(
        await repository.setVisibility(hide),
        const Left<Failure, Place>(ServerFailure('Restaurant not found.')),
      );
    });

    test('the network is a network failure', () async {
      when(() => source.getPlaces(any())).thenAnswer(
        (_) async => throw const NetworkException(message: 'Network connection error'),
      );

      expect(
        await repository.getPlaces(const PlacesQuery()),
        const Left<Failure, PlacesPage>(NetworkFailure('Network connection error')),
      );
    });
  });

  group('the use cases', () {
    late _MockRepository repository;
    const query = PlacesQuery(page: 2, search: 'nour');
    final place = PlaceModel.fromJson(placeJson());
    final page = PlacesPage(items: [place], currentPage: 1, lastPage: 1);

    setUp(() => repository = _MockRepository());

    test('get a page', () async {
      await expectPassThrough<PlacesPage>(
        stub: (answer) => when(() => repository.getPlaces(query)).thenAnswer((_) async => answer),
        run: () => GetPlacesUseCase(repository)(query),
        value: page,
        verifyForwarded: () => verify(() => repository.getPlaces(query)),
      );
    });

    test('tell a place\'s owner', () async {
      const message = (id: 4, message: 'We fixed your prices');
      await expectPassThrough<void>(
        stub: (answer) => when(() => repository.tellOwner(message)).thenAnswer((_) async => answer),
        run: () => TellPlaceOwnerUseCase(repository)(message),
        value: null,
        verifyForwarded: () => verify(() => repository.tellOwner(message)),
      );
    });

    test('hide or show a place', () async {
      await expectPassThrough<Place>(
        stub: (answer) => when(() => repository.setVisibility(hide)).thenAnswer((_) async => answer),
        run: () => SetPlaceVisibilityUseCase(repository)(hide),
        value: place,
        verifyForwarded: () => verify(() => repository.setVisibility(hide)),
      );
    });
  });
}
