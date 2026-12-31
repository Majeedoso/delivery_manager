import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/commissions/data/datasource/commissions_remote_data_source.dart';
import 'package:delivery_manager/features/commissions/data/models/commission_model.dart';
import 'package:delivery_manager/features/commissions/data/repository/commissions_repository_impl.dart';
import 'package:delivery_manager/features/commissions/domain/entities/commission.dart';
import 'package:delivery_manager/features/commissions/domain/repository/base_commissions_repository.dart';
import 'package:delivery_manager/features/commissions/domain/usecases/commissions_usecases.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/api_json.dart';
import '../../../helpers/fake_backend.dart';
import '../../../helpers/locator.dart';
import '../../../helpers/usecases.dart';

class _MockSource extends Mock implements BaseCommissionsRemoteDataSource {}

class _MockRepository extends Mock implements BaseCommissionsRepository {}

/// Each restaurant's and each driver's commission (the owner's ask,
/// 2026-12-06), as the server lists them (`/manager/restaurant-commissions`,
/// `/manager/driver-commissions`) and sets them
/// (`/manager/restaurants/{id}/commission`, `/manager/drivers/{id}/commission`):
/// their own rate, or null for the global one; 0 is a rate. And the most each
/// driver carries in one order (2026-12-31), on `/manager/driver-weight-limits`
/// and `/manager/drivers/{id}/weight-limit`.
void main() {
  const restaurants = CommissionParty.restaurants;
  const drivers = CommissionParty.drivers;
  const weights = CommissionParty.driverWeights;
  const change = CommissionChange(party: restaurants, id: 4, percentage: 7.5);

  setUpAll(() {
    registerFallbackValue(const CommissionsQuery(party: restaurants));
    registerFallbackValue(change);
  });

  group('a commission', () {
    test('its own rate, as a number or as MySQL\'s decimal', () {
      final own = CommissionModel.fromJson(
        commissionJson(own: 5, effective: 5),
        restaurants,
      );
      final decimal = CommissionModel.fromJson({
        ...commissionJson(),
        'system_manager_order_percentage': '12.50',
        'effective_order_percentage': '12.50',
      }, restaurants);

      expect(own.ownPercentage, 5);
      expect(own.percentage, 5);
      expect(decimal.ownPercentage, 12.5);
    });

    test('a driver\'s is read from the delivery fee\'s names', () {
      final driver = CommissionModel.fromJson(
        commissionJson(driver: true, id: 12, name: 'Karim', own: 15, effective: 15),
        drivers,
      );

      expect(driver.id, 12);
      expect(driver.ownPercentage, 15);
      expect(driver.percentage, 15);
    });

    test('a shop\'s, which an older server does not tell from a '
        'restaurant\'s', () {
      Commission of(Map<String, dynamic> json) =>
          CommissionModel.fromJson(json, restaurants);

      expect(of(commissionJson(storeType: 'store')).isStore, isTrue);
      expect(of(commissionJson()).isStore, isFalse);
      expect(of(commissionJson()..remove('store_type')).isStore, isFalse);
      expect(
        of(commissionJson(storeType: 'store')),
        isNot(of(commissionJson())),
      );
    });

    test('none of their own: null, and they pay the global rate', () {
      final global = CommissionModel.fromJson(
        commissionJson(effective: 10),
        restaurants,
      );

      expect(global.ownPercentage, isNull);
      expect(global.percentage, 10);
    });

    test('0 is a rate of their own, not "none"', () {
      final none = CommissionModel.fromJson(
        commissionJson(driver: true, own: 0, effective: 0),
        drivers,
      );

      expect(none.ownPercentage, 0);
      expect(none.percentage, 0);
    });

    test('a rate reads as the manager writes it', () {
      expect(percentText(10), '10');
      expect(percentText(12.5), '12.5');
      expect(percentText(0), '0');
    });
  });

  group('the server', () {
    late FakeBackend backend;
    late CommissionsRemoteDataSource source;

    setUp(() {
      backend = FakeBackend();
      source = CommissionsRemoteDataSource(
        dio: testDio(backend),
        logger: silentLogger(),
      );
    });

    test('lists a page of restaurants, 10 at a time, with the global rate', () async {
      backend.reply(
        'GET',
        '/manager/restaurant-commissions',
        body: commissionsJson(
          [
            commissionJson(),
            commissionJson(id: 5, name: 'Chez Zoubida', own: 0, effective: 0),
          ],
          global: 20,
          currentPage: 2,
          lastPage: 3,
        ),
      );

      final page = await source.getCommissions(
        const CommissionsQuery(party: restaurants, page: 2),
      );

      expect(page.items.map((r) => r.name), [
        'Pizzeria Le Phare',
        'Chez Zoubida',
      ]);
      expect(page.globalPercentage, 20);
      expect(page.currentPage, 2);
      expect(page.lastPage, 3);
      expect(backend.last('GET', '/manager/restaurant-commissions').query, {
        'page': 2,
        'per_page': 10,
      });
    });

    test('lists the drivers, with the delivery fee\'s global rate', () async {
      backend.reply(
        'GET',
        '/manager/driver-commissions',
        body: commissionsJson(
          [commissionJson(driver: true, id: 12, name: 'Karim', effective: 20)],
          driver: true,
          global: 20,
        ),
      );

      final page = await source.getCommissions(
        const CommissionsQuery(party: drivers, search: 'kar'),
      );

      expect(page.items.single.name, 'Karim');
      expect(page.items.single.percentage, 20);
      expect(page.globalPercentage, 20);
      expect(
        backend.last('GET', '/manager/driver-commissions').query['search'],
        'kar',
      );
    });

    test('lists what each driver carries, with the general limit', () async {
      backend.reply(
        'GET',
        '/manager/driver-weight-limits',
        body: {
          ...commissionsJson([
            weightLimitJson(own: 60, effective: 60),
            weightLimitJson(id: 13, name: 'Samir'),
          ]),
          'global_max_weight_kg': 15,
        },
      );

      final page = await source.getCommissions(
        const CommissionsQuery(party: weights),
      );

      expect(
        [for (final driver in page.items) (driver.ownPercentage, driver.percentage)],
        [(60, 60), (null, 15)],
      );
      expect(page.globalPercentage, 15);
    });

    test('sets the most a driver carries, by their user id', () async {
      const path = '/manager/drivers/12/weight-limit';
      backend.reply(
        'PUT',
        path,
        body: ok(weightLimitJson(own: 60, effective: 60)),
      );

      final driver = await source.setCommission(
        const CommissionChange(party: weights, id: 12, percentage: 60),
      );
      expect(driver.ownPercentage, 60);
      expect(backend.last('PUT', path).json, {'max_weight_kg': 60});

      await source.setCommission(const CommissionChange(party: weights, id: 12));
      expect(backend.last('PUT', path).json, {'max_weight_kg': null});
    });

    test('sets a restaurant\'s own rate', () async {
      backend.reply(
        'PUT',
        '/manager/restaurants/4/commission',
        body: ok(commissionJson(own: 7.5, effective: 7.5)),
      );

      final restaurant = await source.setCommission(change);

      expect(restaurant.ownPercentage, 7.5);
      expect(backend.last('PUT', '/manager/restaurants/4/commission').json, {
        'system_manager_order_percentage': 7.5,
      });
    });

    test('sets a driver\'s own rate, by their user id', () async {
      backend.reply(
        'PUT',
        '/manager/drivers/12/commission',
        body: ok(commissionJson(driver: true, id: 12, own: 0, effective: 0)),
      );

      final driver = await source.setCommission(
        const CommissionChange(party: drivers, id: 12, percentage: 0),
      );

      expect(driver.ownPercentage, 0);
      expect(backend.last('PUT', '/manager/drivers/12/commission').json, {
        'system_manager_delivery_fee_percentage': 0,
      });
    });

    test('gives the global rate back: null is sent', () async {
      backend.reply(
        'PUT',
        '/manager/restaurants/4/commission',
        body: ok(commissionJson(effective: 10)),
      );

      final restaurant = await source.setCommission(
        const CommissionChange(party: restaurants, id: 4),
      );

      expect(restaurant.ownPercentage, isNull);
      expect(
        backend.last('PUT', '/manager/restaurants/4/commission').json,
        {'system_manager_order_percentage': null},
      );
    });

    group('a failed request', () {
      test('offline: the network failed', () async {
        backend.fail(
          'GET',
          '/manager/restaurant-commissions',
          DioExceptionType.connectionError,
        );

        await expectLater(
          source.getCommissions(const CommissionsQuery(party: restaurants)),
          throwsA(isA<NetworkException>()),
        );
      });

      test('a rate the server refused says why', () async {
        backend.reply(
          'PUT',
          '/manager/restaurants/4/commission',
          status: 422,
          body: validationFailure({
            'system_manager_order_percentage': [
              'The commission must be a percentage from 0 to 100, or empty for the global rate.',
            ],
          }),
        );

        await expectLater(
          source.setCommission(change),
          throwsA(
            isA<ServerException>().having(
              (e) => e.message,
              'message',
              'The commission must be a percentage from 0 to 100, or empty for the global rate.',
            ),
          ),
        );
      });
    });
  });

  group('the repository', () {
    late _MockSource source;
    late CommissionsRepositoryImpl repository;
    final restaurant = CommissionModel.fromJson(commissionJson(), restaurants);

    setUp(() {
      source = _MockSource();
      repository = CommissionsRepositoryImpl(remoteDataSource: source);
    });

    test('passes a rate set through', () async {
      when(
        () => source.setCommission(any()),
      ).thenAnswer((_) async => restaurant);

      expect(
        await repository.setCommission(change),
        Right<Failure, Commission>(restaurant),
      );
    });

    test('a server\'s reason is a server failure, with its words', () async {
      when(() => source.setCommission(any())).thenAnswer(
        (_) async =>
            throw const ServerException(message: 'Restaurant not found.'),
      );

      expect(
        await repository.setCommission(change),
        const Left<Failure, Commission>(ServerFailure('Restaurant not found.')),
      );
    });

    test('the network is a network failure', () async {
      when(() => source.getCommissions(any())).thenAnswer(
        (_) async =>
            throw const NetworkException(message: 'Network connection error'),
      );

      expect(
        await repository.getCommissions(
          const CommissionsQuery(party: drivers),
        ),
        const Left<Failure, CommissionsPage>(
          NetworkFailure('Network connection error'),
        ),
      );
    });
  });

  group('the use cases', () {
    late _MockRepository repository;
    const query = CommissionsQuery(party: drivers, page: 2, search: 'kar');
    final restaurant = CommissionModel.fromJson(commissionJson(), restaurants);
    final page = CommissionsPage(
      items: [restaurant],
      globalPercentage: 10,
      currentPage: 1,
      lastPage: 1,
    );

    setUp(() => repository = _MockRepository());

    test('get a page', () async {
      await expectPassThrough<CommissionsPage>(
        stub: (answer) => when(
          () => repository.getCommissions(query),
        ).thenAnswer((_) async => answer),
        run: () => GetCommissionsUseCase(repository)(query),
        value: page,
        verifyForwarded: () => verify(() => repository.getCommissions(query)),
      );
    });

    test('set a rate', () async {
      await expectPassThrough<Commission>(
        stub: (answer) => when(
          () => repository.setCommission(change),
        ).thenAnswer((_) async => answer),
        run: () => SetCommissionUseCase(repository)(change),
        value: restaurant,
        verifyForwarded: () => verify(() => repository.setCommission(change)),
      );
    });
  });
}
