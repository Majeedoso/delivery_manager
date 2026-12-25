import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/kinds/data/datasource/kinds_remote_data_source.dart';
import 'package:delivery_manager/features/kinds/data/models/kind_model.dart';
import 'package:delivery_manager/features/kinds/data/repository/kinds_repository_impl.dart';
import 'package:delivery_manager/features/kinds/domain/entities/kind.dart';
import 'package:delivery_manager/features/kinds/domain/repository/base_kinds_repository.dart';
import 'package:delivery_manager/features/kinds/domain/usecases/kinds_usecases.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/api_json.dart';
import '../../../helpers/fake_backend.dart';
import '../../../helpers/locator.dart';
import '../../../helpers/platform.dart';
import '../../../helpers/usecases.dart';

class _MockSource extends Mock implements BaseKindsRemoteDataSource {}

class _MockRepository extends Mock implements BaseKindsRepository {}

/// The kinds of places on the customer's home (the owner's ask, 2026-12-24),
/// on the server's `/manager/kinds`: every answer gives them all, in the
/// home's order. And the kind of one place, on its account's card.
void main() {
  const path = '/manager/kinds';

  setUpAll(() => registerFallbackValue(const KindDraft()));

  group('a kind', () {
    test('reads its names, its picture, what it works like and its places', () {
      final kind = KindModel.fromJson(kindJson(isActive: false));

      expect(kind.id, 1);
      expect(kind.nameIn('ar'), 'المطاعم');
      expect(kind.nameIn('fr'), 'Restaurants');
      expect(kind.nameIn('en'), 'Restaurants');
      expect(kind.isStore, isFalse);
      expect(kind.imageUrl, 'http://test.local/images/kinds/restaurant.png');
      expect(kind.isActive, isFalse);
      expect(kind.placesCount, 7);
    });

    test('of stores works like a store', () {
      expect(KindModel.fromJson(kindJson(storeType: 'store')).isStore, isTrue);
    });
  });

  group('the server', () {
    late FakeBackend backend;
    late KindsRemoteDataSource source;

    setUp(() {
      backend = FakeBackend();
      source = KindsRemoteDataSource(
        dio: testDio(backend),
        logger: silentLogger(),
      );
    });

    test('gives every kind, in the home\'s order', () async {
      backend.reply(
        'GET',
        path,
        body: kindsJson([kindJson(id: 2), kindJson(id: 1)]),
      );

      expect((await source.getKinds()).map((kind) => kind.id), [2, 1]);
    });

    test('adds one without a picture', () async {
      backend.reply(
        'POST',
        path,
        status: 201,
        body: kindsJson([kindJson(), kindJson(id: 30)]),
      );

      final kinds = await source.saveKind(
        const KindDraft(
          nameAr: 'المخابز',
          nameFr: 'Boulangeries',
          nameEn: 'Bakeries',
          isStore: true,
        ),
      );

      expect(backend.last('POST', path).data, {
        'name_ar': 'المخابز',
        'name_fr': 'Boulangeries',
        'name_en': 'Bakeries',
        'store_type': 'store',
      });
      expect(kinds.map((kind) => kind.id), [1, 30]);
    });

    test('changes only what is sent: hiding one says nothing else', () async {
      backend.reply('PUT', '$path/2', body: kindsJson([kindJson()]));

      await source.saveKind(const KindDraft(id: 2, isActive: false));

      expect(backend.last('PUT', '$path/2').data, {'is_active': 0});
    });

    test('a picture goes in a form, which PHP reads from a POST only, and '
        'which can be sent again', () async {
      final picture = File('${testTempFolder.path}/bakery.png')
        ..writeAsBytesSync([1, 2, 3]);
      RequestOptions? sent;
      final source = KindsRemoteDataSource(
        dio: testDio(
          backend,
          interceptors: [
            InterceptorsWrapper(
              onRequest: (options, handler) {
                sent = options;
                handler.next(options);
              },
            ),
          ],
        ),
        logger: silentLogger(),
      );
      backend
        ..reply('POST', path, status: 201, body: kindsJson([kindJson()]))
        ..reply('POST', '$path/2', body: kindsJson([kindJson()]));

      await source.saveKind(
        KindDraft(
          nameAr: 'المخابز',
          nameFr: 'Boulangeries',
          nameEn: 'Bakeries',
          isStore: false,
          isActive: false,
          picture: picture,
        ),
      );
      final added = backend.last('POST', path).data as FormData;
      expect(Map.fromEntries(added.fields), {
        'name_ar': 'المخابز',
        'name_fr': 'Boulangeries',
        'name_en': 'Bakeries',
        'store_type': 'restaurant',
        // The server refuses the word "false" in a form
        'is_active': '0',
      });
      expect(added.files.single.key, 'image');
      expect(added.files.single.value.filename, 'bakery.png');
      // RetryInterceptor builds the form again from it: a form is read once
      expect(sent!.extra['originalData'], {
        'name_ar': 'المخابز',
        'name_fr': 'Boulangeries',
        'name_en': 'Bakeries',
        'store_type': 'restaurant',
        'is_active': 0,
        'image': picture,
      });

      await source.saveKind(
        KindDraft(id: 2, nameFr: 'Boulangeries', picture: picture),
      );
      final edited = backend.last('POST', '$path/2').data as FormData;
      expect(Map.fromEntries(edited.fields), {
        'name_fr': 'Boulangeries',
        '_method': 'PUT',
      });
    });

    test('orders them: all their ids', () async {
      backend.reply('PUT', '$path/order', body: kindsJson([kindJson(id: 2)]));

      final kinds = await source.orderKinds([2, 1]);

      expect(backend.last('PUT', '$path/order').data, {
        'ids': [2, 1],
      });
      expect(kinds.single.id, 2);
    });

    test('gives a place its kind', () async {
      backend.reply(
        'PUT',
        '/manager/restaurants/12/kind',
        body: ok({'restaurant_id': 12, 'kind_id': 3}),
      );

      await source.setPlaceKind(restaurantId: 12, kindId: 3);

      expect(backend.last('PUT', '/manager/restaurants/12/kind').data, {
        'kind_id': 3,
      });
    });

    test('a refusal gives the server\'s own reason', () async {
      backend.reply(
        'PUT',
        '$path/1',
        status: 422,
        body: validationFailure({
          'is_active': ['Au moins un type doit rester visible'],
        }),
      );

      await expectLater(
        source.saveKind(const KindDraft(id: 1, isActive: false)),
        throwsA(
          isA<ServerException>().having(
            (said) => said.message,
            'message',
            'Au moins un type doit rester visible',
          ),
        ),
      );
    });

    test('no network is not the server\'s fault', () async {
      backend
        ..fail('GET', path, DioExceptionType.connectionError)
        ..fail('PUT', '$path/order', DioExceptionType.connectionError)
        ..fail(
          'PUT',
          '/manager/restaurants/12/kind',
          DioExceptionType.connectionError,
        );

      for (final request in [
        source.getKinds,
        () => source.orderKinds([1]),
        () => source.setPlaceKind(restaurantId: 12, kindId: 3),
      ]) {
        await expectLater(request(), throwsA(isA<NetworkException>()));
      }
    });
  });

  group('the repository', () {
    late _MockSource source;
    late KindsRepositoryImpl repository;
    final kinds = [KindModel.fromJson(kindJson())];

    setUp(() {
      source = _MockSource();
      repository = KindsRepositoryImpl(remoteDataSource: source);
    });

    test('hands on what the server answers', () async {
      when(source.getKinds).thenAnswer((_) async => kinds);
      when(() => source.saveKind(any())).thenAnswer((_) async => kinds);
      when(() => source.orderKinds([1])).thenAnswer((_) async => kinds);
      when(
        () => source.setPlaceKind(restaurantId: 12, kindId: 3),
      ).thenAnswer((_) async {});

      for (final answer in [
        await repository.getKinds(),
        await repository.saveKind(const KindDraft(id: 1, isActive: true)),
        await repository.orderKinds([1]),
      ]) {
        expect(answer, Right<Failure, List<Kind>>(kinds));
      }
      expect(
        (await repository.setPlaceKind(restaurantId: 12, kindId: 3)).isRight(),
        isTrue,
      );
    });

    test('turns each failure into its own kind', () async {
      for (final (error, failure) in [
        (
          const ServerException(message: 'Refusé', errorCode: 'NOT_FOUND'),
          const ServerFailure('Refusé', errorCode: 'NOT_FOUND'),
        ),
        (
          const NetworkException(message: 'Request timeout'),
          const NetworkFailure('Request timeout'),
        ),
      ]) {
        when(source.getKinds).thenThrow(error);

        expect(await repository.getKinds(), Left<Failure, List<Kind>>(failure));
      }
    });
  });

  group('the use cases ask the repository', () {
    late _MockRepository repository;
    const kinds = [
      Kind(
        id: 1,
        nameAr: 'المطاعم',
        nameFr: 'Restaurants',
        nameEn: 'Restaurants',
        isStore: false,
        imageUrl: 'http://test.local/images/kinds/restaurant.png',
        isActive: true,
        placesCount: 7,
      ),
    ];

    setUp(() => repository = _MockRepository());

    test('for the kinds', () {
      return expectPassThrough<List<Kind>>(
        stub: (answer) =>
            when(repository.getKinds).thenAnswer((_) async => answer),
        run: () => GetKindsUseCase(repository)(const NoParameters()),
        value: kinds,
        verifyForwarded: () => verify(repository.getKinds).called(1),
      );
    });

    test('to save one', () {
      const draft = KindDraft(id: 1, isActive: false);
      return expectPassThrough<List<Kind>>(
        stub: (answer) => when(
          () => repository.saveKind(draft),
        ).thenAnswer((_) async => answer),
        run: () => SaveKindUseCase(repository)(draft),
        value: kinds,
        verifyForwarded: () =>
            verify(() => repository.saveKind(draft)).called(1),
      );
    });

    test('to order them', () {
      return expectPassThrough<List<Kind>>(
        stub: (answer) => when(
          () => repository.orderKinds([2, 1]),
        ).thenAnswer((_) async => answer),
        run: () => OrderKindsUseCase(repository)([2, 1]),
        value: kinds,
        verifyForwarded: () =>
            verify(() => repository.orderKinds([2, 1])).called(1),
      );
    });

    test('to give a place its kind', () {
      return expectPassThrough<void>(
        stub: (answer) => when(
          () => repository.setPlaceKind(restaurantId: 12, kindId: 3),
        ).thenAnswer((_) async => answer),
        run: () => SetPlaceKindUseCase(repository)(
          const PlaceKind(restaurantId: 12, kindId: 3),
        ),
        value: null,
        verifyForwarded: () => verify(
          () => repository.setPlaceKind(restaurantId: 12, kindId: 3),
        ).called(1),
      );
    });
  });
}
