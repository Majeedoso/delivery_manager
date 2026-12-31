import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/campaigns/data/datasource/campaigns_remote_data_source.dart';
import 'package:delivery_manager/features/campaigns/data/models/campaign_model.dart';
import 'package:delivery_manager/features/campaigns/data/repository/campaigns_repository_impl.dart';
import 'package:delivery_manager/features/campaigns/domain/entities/campaign.dart';
import 'package:delivery_manager/features/campaigns/domain/repository/base_campaigns_repository.dart';
import 'package:delivery_manager/features/campaigns/domain/usecases/campaigns_usecases.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/api_json.dart';
import '../../../helpers/fake_backend.dart';
import '../../../helpers/locator.dart';
import '../../../helpers/usecases.dart';

class _MockSource extends Mock implements BaseCampaignsRemoteDataSource {}

class _MockRepository extends Mock implements BaseCampaignsRepository {}

/// The manager's advertising campaigns (the owner's ask, 2026-12-09): named
/// groups of coupon codes, listed 10 at a time (`/manager/campaigns`), made
/// and renamed there, and what their codes brought, together and code by code,
/// 10 at a time, with those made together (`/manager/campaigns/{id}`), or one
/// code alone (`/manager/coupons/{id}`).
void main() {
  setUpAll(() {
    registerFallbackValue(const CampaignsQuery());
    registerFallbackValue(const CampaignDraft(name: '', oncePerCustomer: true));
  });

  group('a campaign on the list', () {
    test('reads its codes, their days and what they brought', () {
      final campaign = CampaignModel.fromJson(campaignJson());

      expect(campaign.id, 8);
      expect(campaign.name, 'Ramadan');
      expect(campaign.description, 'Facebook and the flyers');
      expect(campaign.oncePerCustomer, isFalse);
      expect(campaign.codesCount, 3);
      expect(campaign.activeCodesCount, 2);
      expect(campaign.startsOn, DateTime(2026, 3, 1));
      expect(campaign.endsOn, DateTime(2026, 3, 30));
      expect(campaign.orders, 95);
      expect(campaign.customers, 80);
      expect(campaign.discount, 39000);
    });

    test('a new one: no code, no days, nothing brought yet', () {
      final campaign = CampaignModel.fromJson(
        campaignJson(
          description: null,
          codesCount: 0,
          activeCodesCount: 0,
          startsOn: null,
          endsOn: null,
          brought: false,
        ),
      );

      expect(campaign.description, isNull);
      expect(campaign.codesCount, 0);
      expect(campaign.startsOn, isNull);
      expect(campaign.endsOn, isNull);
      expect(campaign.orders, 0);
      expect(campaign.discount, 0);
    });

    test('one use for each customer, which an older server does not tell', () {
      final json = campaignJson(oncePerCustomer: true);
      expect(CampaignModel.fromJson(json).oncePerCustomer, isTrue);

      json.remove('once_per_customer');
      expect(CampaignModel.fromJson(json).oncePerCustomer, isFalse);
    });
  });

  group('what the codes brought', () {
    test('reads every number the server worked out', () {
      final results = CampaignResultsModel.fromJson(campaignResultsJson());

      expect(results.orders, 12);
      expect(results.delivered, 9);
      expect(results.failed, 2);
      expect(results.inProgress, 1);
      expect(results.customers, 10);
      expect(results.newCustomers, 6);
      expect(results.discountPlatform, 2700);
      expect(results.discountRestaurants, 500);
      expect(results.sales, 36000);
      expect(results.averageOrder, 4000);
      expect(results.platformEarned, 4100);
      expect(
        results.after,
        const ResultsAfter(
          customers: 4,
          orders: 7,
          sales: 21000,
          platformEarned: 2300,
        ),
      );
      expect(results.platformBalance, 4100 + 2300 - 2700);
      expect(results.costPerNewCustomer, 450);
    });

    test('reads the local days and the restaurants', () {
      final results = CampaignResultsModel.fromJson(campaignResultsJson());

      expect(results.byDay, [
        DayCount(day: DateTime(2026, 3, 1), orders: 5),
        DayCount(day: DateTime(2026, 3, 2), orders: 4),
        DayCount(day: DateTime(2026, 3, 4), orders: 3),
      ]);
      expect(results.restaurants, const [
        RestaurantCount(id: 4, name: 'Pizzeria Le Phare', orders: 8),
        RestaurantCount(id: 9, name: 'Tacos Hydra', orders: 4),
      ]);
    });

    test('a shop among them, which an older server does not tell', () {
      final results = CampaignResultsModel.fromJson(
        campaignResultsJson(
          restaurants: [
            for (final storeType in ['store', 'restaurant', null])
              {
                'id': 9,
                'name': 'Superette Nour',
                'store_type': ?storeType,
                'orders': 4,
              },
          ],
        ),
      );
      const restaurant = RestaurantCount(
        id: 9,
        name: 'Superette Nour',
        orders: 4,
      );

      expect(results.restaurants, const [
        RestaurantCount(
          id: 9,
          name: 'Superette Nour',
          orders: 4,
          isStore: true,
        ),
        restaurant,
        restaurant,
      ]);
    });

    test('a code nobody used: zeros, and nothing to divide', () {
      final results = CampaignResultsModel.fromJson(
        campaignResultsJson(
          orders: 0,
          delivered: 0,
          failed: 0,
          customers: 0,
          newCustomers: 0,
          discountPlatform: 0,
          discountRestaurants: 0,
          sales: 0,
          platformEarned: 0,
          afterCustomers: 0,
          afterOrders: 0,
          afterSales: 0,
          afterPlatformEarned: 0,
          byDay: const [],
          restaurants: const [],
        ),
      );

      expect(results.orders, 0);
      expect(results.averageOrder, isNull);
      expect(results.costPerNewCustomer, isNull);
      expect(results.byDay, isEmpty);
    });

    test('a code\'s line on its campaign\'s page has no days', () {
      final results = CampaignResultsModel.fromJson(
        campaignResultsJson(byDay: null, restaurants: null),
      );

      expect(results.byDay, isEmpty);
      expect(results.restaurants, isEmpty);
    });
  });

  group('a campaign\'s page', () {
    test('reads the campaign, its totals and a line per code', () {
      final details = CampaignDetailsModel.fromJson(
        campaignDetailsJson(
          codes: [
            campaignCodeJson(),
            campaignCodeJson(
              id: 32,
              code: 'FREEDEL',
              discountTarget: 'delivery_fee',
              type: 'fixed',
              value: 200,
              status: 'disabled',
              issuerType: 'restaurant',
              results: campaignResultsJson(
                orders: 3,
                delivered: 3,
                failed: 0,
                byDay: null,
                restaurants: null,
              ),
            ),
          ],
        )['data'] as Map<String, dynamic>,
      );

      expect(details.campaign.name, 'Ramadan');
      expect(details.results.orders, 12);
      expect(details.codes, hasLength(2));
      final freeDelivery = details.codes[1];
      expect(freeDelivery.id, 32);
      expect(freeDelivery.code, 'FREEDEL');
      expect(freeDelivery.discountTarget, 'delivery_fee');
      expect(freeDelivery.type, 'fixed');
      expect(freeDelivery.value, 200);
      expect(freeDelivery.status, 'disabled');
      expect(freeDelivery.issuerType, 'restaurant');
      expect(freeDelivery.results.orders, 3);
    });

    test('its codes made together, all of them, the last made first', () {
      final details = CampaignDetailsModel.fromJson(
        campaignDetailsJson(
              total: 27,
              batches: [
                campaignBatchJson(
                  madeAt: '2026-03-05T18:30:00.000000Z',
                  type: 'fixed_amount',
                  value: 200,
                  discountTarget: 'delivery_fee',
                  codes: ['FB10', 'INSTA10', 'FLYER10'],
                ),
                campaignBatchJson(),
              ],
            )['data']
            as Map<String, dynamic>,
      );

      expect(details.batches, [
        CodeBatch(
          madeAt: DateTime.utc(2026, 3, 5, 18, 30).toLocal(),
          type: 'fixed_amount',
          value: 200,
          discountTarget: 'delivery_fee',
          codes: const ['FB10', 'INSTA10', 'FLYER10'],
        ),
        CodeBatch(
          madeAt: DateTime.utc(2026, 2, 28, 9, 5).toLocal(),
          type: 'percentage',
          value: 10,
          discountTarget: 'subtotal',
          codes: const ['HANYA7K4RWX2F', 'HANYA3RY9FHKW'],
        ),
      ]);
      expect(details.hasMoreCodes, isTrue, reason: '1 line of 27');
    });

    test('its next codes come without the results', () {
      final details = CampaignDetailsModel.fromJson(
        campaignDetailsJson(page: 2, total: 11)['data'] as Map<String, dynamic>,
      );

      expect(details.campaign.codesCount, 11);
      expect(details.codes.single.code, 'FB10');
      expect(details.batches, isEmpty);
      expect(details.results.orders, 0);
    });

    test('no more codes once every line is there', () {
      final details = CampaignDetailsModel.fromJson(
        campaignDetailsJson()['data'] as Map<String, dynamic>,
      );

      expect(details.hasMoreCodes, isFalse);
    });

    test('a code\'s page reads the coupon and what it brought', () {
      final page = CouponResultsModel.fromJson(
        couponResultsJson(
          coupon: couponJson(code: 'FB10'),
        )['data'] as Map<String, dynamic>,
      );

      expect(page.coupon.code, 'FB10');
      expect(page.results.delivered, 9);
    });
  });

  group('the server', () {
    late FakeBackend backend;
    late CampaignsRemoteDataSource source;

    setUp(() {
      backend = FakeBackend();
      source = CampaignsRemoteDataSource(
        dio: testDio(backend),
        logger: silentLogger(),
      );
    });

    test('lists a page of campaigns whose name holds the words', () async {
      backend.reply(
        'GET',
        '/manager/campaigns',
        body: campaignsPageJson(
          [campaignJson(), campaignJson(id: 5, name: 'Rentrée')],
          currentPage: 2,
          hasMore: true,
        ),
      );

      final page = await source.getCampaigns(
        const CampaignsQuery(search: 'Ra', page: 2),
      );

      expect(page.campaigns.map((campaign) => campaign.name), [
        'Ramadan',
        'Rentrée',
      ]);
      expect(page.currentPage, 2);
      expect(page.hasMore, isTrue);
      expect(backend.last('GET', '/manager/campaigns').query, {
        'page': 2,
        'per_page': 10,
        'search': 'Ra',
      });
    });

    test('no words: every campaign', () async {
      backend.reply('GET', '/manager/campaigns', body: campaignsPageJson([]));

      final page = await source.getCampaigns(const CampaignsQuery());

      expect(page.campaigns, isEmpty);
      expect(page.hasMore, isFalse);
      expect(backend.last('GET', '/manager/campaigns').query, {
        'page': 1,
        'per_page': 10,
      });
    });

    test('makes a campaign', () async {
      backend.reply(
        'POST',
        '/manager/campaigns',
        status: 201,
        body: ok(
          campaignJson(id: 12, name: 'Summer', description: null, brought: false),
        ),
      );

      final campaign = await source.saveCampaign(
        const CampaignDraft(name: 'Summer', oncePerCustomer: true),
      );

      expect(campaign.id, 12);
      expect(campaign.name, 'Summer');
      expect(backend.last('POST', '/manager/campaigns').json, {
        'name': 'Summer',
        'description': null,
        'once_per_customer': true,
      });
    });

    test('renames one: a description taken away is sent empty', () async {
      backend.reply(
        'PUT',
        '/manager/campaigns/8',
        body: ok(campaignJson(name: 'Ramadan 2026', description: null)),
      );

      final campaign = await source.saveCampaign(
        const CampaignDraft(
          id: 8,
          name: 'Ramadan 2026',
          oncePerCustomer: false,
        ),
      );

      expect(campaign.name, 'Ramadan 2026');
      expect(backend.last('PUT', '/manager/campaigns/8').json, {
        'name': 'Ramadan 2026',
        'description': null,
        'once_per_customer': false,
      });
    });

    test('reads a campaign\'s page', () async {
      backend.reply('GET', '/manager/campaigns/8', body: campaignDetailsJson());

      final details = await source.getCampaign(8);

      expect(details.campaign.id, 8);
      expect(details.codes.single.code, 'FB10');
      expect(backend.last('GET', '/manager/campaigns/8').query, {
        'page': 1,
        'per_page': 10,
      });
    });

    test('reads a campaign\'s next codes', () async {
      backend.reply(
        'GET',
        '/manager/campaigns/8',
        body: campaignDetailsJson(page: 3, total: 21),
      );

      await source.getCampaign(8, page: 3);

      expect(backend.last('GET', '/manager/campaigns/8').query, {
        'page': 3,
        'per_page': 10,
      });
    });

    test('reads what one code brought', () async {
      backend.reply('GET', '/manager/coupons/31', body: couponResultsJson());

      final page = await source.getCouponResults(31);

      expect(page.results.orders, 12);
    });

    group('a failed request', () {
      test('offline: the network failed', () async {
        backend.fail(
          'GET',
          '/manager/campaigns',
          DioExceptionType.connectionError,
        );

        await expectLater(
          source.getCampaigns(const CampaignsQuery()),
          throwsA(isA<NetworkException>()),
        );
      });

      test('a campaign that does not exist says so', () async {
        backend.reply(
          'GET',
          '/manager/campaigns/99',
          status: 404,
          body: failure('Campaign not found.'),
        );

        await expectLater(
          source.getCampaign(99),
          throwsA(
            isA<ServerException>().having(
              (e) => e.message,
              'message',
              'Campaign not found.',
            ),
          ),
        );
      });
    });
  });

  group('the repository', () {
    late _MockSource source;
    late CampaignsRepositoryImpl repository;
    final details = CampaignDetailsModel.fromJson(
      campaignDetailsJson()['data'] as Map<String, dynamic>,
    );

    setUp(() {
      source = _MockSource();
      repository = CampaignsRepositoryImpl(remoteDataSource: source);
    });

    test('passes a campaign\'s page through', () async {
      when(
        () => source.getCampaign(8, page: 2),
      ).thenAnswer((_) async => details);

      expect(
        await repository.getCampaign(8, page: 2),
        Right<Failure, CampaignDetails>(details),
      );
    });

    test('a server\'s reason is a server failure, with its words', () async {
      when(() => source.saveCampaign(any())).thenAnswer(
        (_) async => throw const ServerException(message: 'Name is too long'),
      );

      expect(
        await repository.saveCampaign(
          const CampaignDraft(name: 'Ramadan', oncePerCustomer: true),
        ),
        const Left<Failure, Campaign>(ServerFailure('Name is too long')),
      );
    });

    test('the network is a network failure', () async {
      when(() => source.getCampaigns(any())).thenAnswer(
        (_) async =>
            throw const NetworkException(message: 'Network connection error'),
      );

      expect(
        await repository.getCampaigns(const CampaignsQuery()),
        const Left<Failure, CampaignsPage>(
          NetworkFailure('Network connection error'),
        ),
      );
    });
  });

  group('the use cases', () {
    late _MockRepository repository;
    const query = CampaignsQuery(search: 'Ra', page: 2);
    const draft = CampaignDraft(id: 8, name: 'Ramadan', oncePerCustomer: false);
    final details = CampaignDetailsModel.fromJson(
      campaignDetailsJson()['data'] as Map<String, dynamic>,
    );
    final couponPage = CouponResultsModel.fromJson(
      couponResultsJson()['data'] as Map<String, dynamic>,
    );

    setUp(() => repository = _MockRepository());

    test('get a page', () async {
      const page = CampaignsPage(campaigns: [], currentPage: 2, hasMore: false);
      await expectPassThrough<CampaignsPage>(
        stub: (answer) => when(
          () => repository.getCampaigns(query),
        ).thenAnswer((_) async => answer),
        run: () => GetCampaignsUseCase(repository)(query),
        value: page,
        verifyForwarded: () => verify(() => repository.getCampaigns(query)),
      );
    });

    test('save a campaign', () async {
      await expectPassThrough<Campaign>(
        stub: (answer) => when(
          () => repository.saveCampaign(draft),
        ).thenAnswer((_) async => answer),
        run: () => SaveCampaignUseCase(repository)(draft),
        value: details.campaign,
        verifyForwarded: () => verify(() => repository.saveCampaign(draft)),
      );
    });

    test('get a campaign\'s page', () async {
      await expectPassThrough<CampaignDetails>(
        stub: (answer) => when(
          () => repository.getCampaign(8, page: 2),
        ).thenAnswer((_) async => answer),
        run: () => GetCampaignDetailsUseCase(repository)((id: 8, page: 2)),
        value: details,
        verifyForwarded: () => verify(() => repository.getCampaign(8, page: 2)),
      );
    });

    test('get what a code brought', () async {
      await expectPassThrough<CouponResults>(
        stub: (answer) => when(
          () => repository.getCouponResults(31),
        ).thenAnswer((_) async => answer),
        run: () => GetCouponResultsUseCase(repository)(31),
        value: couponPage,
        verifyForwarded: () => verify(() => repository.getCouponResults(31)),
      );
    });
  });
}
