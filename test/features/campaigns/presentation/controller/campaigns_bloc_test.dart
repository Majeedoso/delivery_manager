import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/campaigns/data/models/campaign_model.dart';
import 'package:delivery_manager/features/campaigns/domain/entities/campaign.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_bloc.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_event.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/api_json.dart';
import '../../../../helpers/fakes.dart';

/// The Campaigns pages' state: the campaigns whose name holds some words, the
/// next page as the list is scrolled (each once), an answer to older words
/// dropped, a campaign made or renamed in place, a failure said while the
/// page stays; a campaign's page, and a code's.
void main() {
  late MockGetCampaignsUseCase getCampaigns;
  late MockSaveCampaignUseCase saveCampaign;
  late MockGetCampaignDetailsUseCase getCampaign;
  late MockGetCouponResultsUseCase getCouponResults;

  Campaign campaign(int id) =>
      CampaignModel.fromJson(campaignJson(id: id, name: 'Campaign $id'));

  const all = CampaignsQuery();
  const ra = CampaignsQuery(search: 'Ra');
  final firstTen = [for (var id = 20; id > 10; id--) campaign(id)];
  final details = CampaignDetailsModel.fromJson(
    campaignDetailsJson()['data'] as Map<String, dynamic>,
  );
  final couponPage = CouponResultsModel.fromJson(
    couponResultsJson()['data'] as Map<String, dynamic>,
  );

  setUpAll(registerFallbacks);

  setUp(() {
    getCampaigns = MockGetCampaignsUseCase();
    saveCampaign = MockSaveCampaignUseCase();
    getCampaign = MockGetCampaignDetailsUseCase();
    getCouponResults = MockGetCouponResultsUseCase();
    when(() => getCampaigns(all)).thenAnswer(
      (_) async => Right(
        CampaignsPage(campaigns: firstTen, currentPage: 1, hasMore: true),
      ),
    );
  });

  CampaignsBloc build() => CampaignsBloc(
    getCampaigns: getCampaigns,
    saveCampaign: saveCampaign,
    getCampaign: getCampaign,
    getCouponResults: getCouponResults,
  );

  final firstPage = CampaignsState(
    status: CampaignsStatus.loaded,
    campaigns: firstTen,
    hasMore: true,
  );

  group('the list', () {
    blocTest<CampaignsBloc, CampaignsState>(
      'reads the first page of every campaign',
      build: build,
      act: (bloc) => bloc.add(const LoadCampaignsEvent()),
      expect: () => [const CampaignsState(), firstPage],
    );

    blocTest<CampaignsBloc, CampaignsState>(
      'words read their own first page',
      setUp: () => when(() => getCampaigns(ra)).thenAnswer(
        (_) async => Right(
          CampaignsPage(campaigns: [campaign(8)], currentPage: 1, hasMore: false),
        ),
      ),
      build: build,
      seed: () => firstPage,
      act: (bloc) => bloc.add(const LoadCampaignsEvent('Ra')),
      expect: () => [
        firstPage.copyWith(query: ra, status: CampaignsStatus.loading),
        CampaignsState(
          query: ra,
          status: CampaignsStatus.loaded,
          campaigns: [campaign(8)],
        ),
      ],
    );

    blocTest<CampaignsBloc, CampaignsState>(
      'the next page is added under it, each campaign once',
      setUp: () => when(() => getCampaigns(all.nextPage())).thenAnswer(
        // A campaign made meanwhile pushed 11 onto the second page
        (_) async => Right(
          CampaignsPage(
            campaigns: [campaign(11), campaign(10)],
            currentPage: 2,
            hasMore: false,
          ),
        ),
      ),
      build: build,
      seed: () => firstPage,
      act: (bloc) => bloc.add(const LoadMoreCampaignsEvent()),
      expect: () => [
        firstPage.copyWith(isLoadingMore: true),
        firstPage.copyWith(
          query: all.nextPage(),
          campaigns: [...firstTen, campaign(10)],
          hasMore: false,
        ),
      ],
    );

    blocTest<CampaignsBloc, CampaignsState>(
      'nothing more is asked while a page is on its way',
      build: build,
      seed: () => firstPage.copyWith(isLoadingMore: true),
      act: (bloc) => bloc.add(const LoadMoreCampaignsEvent()),
      expect: () => <CampaignsState>[],
      verify: (_) => verifyNever(() => getCampaigns(all.nextPage())),
    );

    blocTest<CampaignsBloc, CampaignsState>(
      'nothing more is asked after the last page',
      build: build,
      seed: () => firstPage.copyWith(hasMore: false),
      act: (bloc) => bloc.add(const LoadMoreCampaignsEvent()),
      expect: () => <CampaignsState>[],
      verify: (_) => verifyNever(() => getCampaigns(all.nextPage())),
    );

    blocTest<CampaignsBloc, CampaignsState>(
      'a next page that fails is said, and the list stays',
      setUp: () => when(() => getCampaigns(all.nextPage())).thenAnswer(
        (_) async => const Left(NetworkFailure('Network connection error')),
      ),
      build: build,
      seed: () => firstPage,
      act: (bloc) async {
        bloc.add(const LoadMoreCampaignsEvent());
        await pumpEventQueue();
        bloc.add(const ClearCampaignsFailureEvent());
      },
      expect: () => [
        firstPage.copyWith(isLoadingMore: true),
        firstPage.copyWith(actionFailure: 'Network connection error'),
        firstPage,
      ],
    );

    blocTest<CampaignsBloc, CampaignsState>(
      'a first page that fails says why',
      setUp: () => when(() => getCampaigns(all)).thenAnswer(
        (_) async => const Left(ServerFailure('Server error occurred')),
      ),
      build: build,
      act: (bloc) => bloc.add(const LoadCampaignsEvent()),
      expect: () => [
        const CampaignsState(),
        const CampaignsState(
          status: CampaignsStatus.error,
          errorMessage: 'Server error occurred',
        ),
      ],
    );

    test('an answer to older words, arriving late, is dropped', () async {
      final slow = Completer<Either<Failure, CampaignsPage>>();
      when(() => getCampaigns(all)).thenAnswer((_) => slow.future);
      when(() => getCampaigns(ra)).thenAnswer(
        (_) async => Right(
          CampaignsPage(campaigns: [campaign(8)], currentPage: 1, hasMore: false),
        ),
      );
      final bloc = build()
        ..add(const LoadCampaignsEvent())
        ..add(const LoadCampaignsEvent('Ra'));
      await pumpEventQueue();

      slow.complete(
        Right(CampaignsPage(campaigns: firstTen, currentPage: 1, hasMore: true)),
      );
      await pumpEventQueue();

      expect(bloc.state.query, ra);
      expect(bloc.state.campaigns, [campaign(8)]);
      await bloc.close();
    });

    test('a next page for older words, arriving late, is dropped', () async {
      final slow = Completer<Either<Failure, CampaignsPage>>();
      when(() => getCampaigns(all.nextPage())).thenAnswer((_) => slow.future);
      when(() => getCampaigns(ra)).thenAnswer(
        (_) async => Right(
          CampaignsPage(campaigns: [campaign(8)], currentPage: 1, hasMore: false),
        ),
      );
      final bloc = build()..add(const LoadCampaignsEvent());
      await pumpEventQueue();
      bloc
        ..add(const LoadMoreCampaignsEvent())
        ..add(const LoadCampaignsEvent('Ra'));
      await pumpEventQueue();

      slow.complete(
        Right(
          CampaignsPage(campaigns: [campaign(10)], currentPage: 2, hasMore: false),
        ),
      );
      await pumpEventQueue();

      expect(bloc.state.query, ra);
      expect(bloc.state.campaigns, [campaign(8)]);
      expect(bloc.state.isLoadingMore, isFalse);
      await bloc.close();
    });
  });

  group('a campaign saved', () {
    const summer = CampaignDraft(name: 'Summer');
    final made = CampaignModel.fromJson(
      campaignJson(id: 21, name: 'Summer', codesCount: 0, brought: false),
    );

    blocTest<CampaignsBloc, CampaignsState>(
      'a new one goes on top of the list, the newest',
      setUp: () => when(
        () => saveCampaign(summer),
      ).thenAnswer((_) async => Right(made)),
      build: build,
      seed: () => firstPage,
      act: (bloc) => bloc.add(const SaveCampaignEvent(summer)),
      expect: () => [
        firstPage.copyWith(campaigns: [made, ...firstTen]),
      ],
    );

    blocTest<CampaignsBloc, CampaignsState>(
      'the first one shows the list',
      setUp: () => when(
        () => saveCampaign(summer),
      ).thenAnswer((_) async => Right(made)),
      build: build,
      seed: () => const CampaignsState(status: CampaignsStatus.loaded),
      act: (bloc) => bloc.add(const SaveCampaignEvent(summer)),
      expect: () => [
        CampaignsState(status: CampaignsStatus.loaded, campaigns: [made]),
      ],
    );

    blocTest<CampaignsBloc, CampaignsState>(
      'a renamed one is renamed on its page, its results kept',
      setUp: () => when(
        () => saveCampaign(const CampaignDraft(id: 8, name: 'Ramadan 2026')),
      ).thenAnswer(
        (_) async => Right(
          CampaignModel.fromJson(
            campaignJson(name: 'Ramadan 2026', brought: false),
          ),
        ),
      ),
      build: build,
      seed: () => CampaignsState(
        detailsStatus: CampaignsStatus.loaded,
        details: details,
      ),
      act: (bloc) => bloc.add(
        const SaveCampaignEvent(CampaignDraft(id: 8, name: 'Ramadan 2026')),
      ),
      verify: (bloc) {
        expect(bloc.state.details?.campaign.name, 'Ramadan 2026');
        expect(bloc.state.details?.results, details.results);
        expect(bloc.state.details?.codes, details.codes);
      },
    );

    blocTest<CampaignsBloc, CampaignsState>(
      'one that fails is said, and nothing changes',
      setUp: () => when(() => saveCampaign(summer)).thenAnswer(
        (_) async => const Left(NetworkFailure('Network connection error')),
      ),
      build: build,
      seed: () => firstPage,
      act: (bloc) => bloc.add(const SaveCampaignEvent(summer)),
      expect: () => [
        firstPage.copyWith(actionFailure: 'Network connection error'),
      ],
    );
  });

  group('a campaign\'s page', () {
    blocTest<CampaignsBloc, CampaignsState>(
      'reads what its codes brought',
      setUp: () => when(
        () => getCampaign(8),
      ).thenAnswer((_) async => Right(details)),
      build: build,
      act: (bloc) => bloc.add(const LoadCampaignEvent(8)),
      expect: () => [
        const CampaignsState(),
        CampaignsState(detailsStatus: CampaignsStatus.loaded, details: details),
      ],
    );

    blocTest<CampaignsBloc, CampaignsState>(
      'read again, it keeps what it shows until the answer',
      setUp: () => when(
        () => getCampaign(8),
      ).thenAnswer((_) async => Right(details)),
      build: build,
      seed: () => CampaignsState(
        detailsStatus: CampaignsStatus.loaded,
        details: details,
      ),
      act: (bloc) => bloc.add(const LoadCampaignEvent(8)),
      expect: () => [
        CampaignsState(details: details),
        CampaignsState(detailsStatus: CampaignsStatus.loaded, details: details),
      ],
    );

    blocTest<CampaignsBloc, CampaignsState>(
      'one that cannot be read says why',
      setUp: () => when(() => getCampaign(99)).thenAnswer(
        (_) async => const Left(ServerFailure('Campaign not found.')),
      ),
      build: build,
      act: (bloc) => bloc.add(const LoadCampaignEvent(99)),
      expect: () => [
        const CampaignsState(),
        const CampaignsState(
          detailsStatus: CampaignsStatus.error,
          detailsError: 'Campaign not found.',
        ),
      ],
    );
  });

  group('a code\'s page', () {
    blocTest<CampaignsBloc, CampaignsState>(
      'reads the coupon and what it brought',
      setUp: () => when(
        () => getCouponResults(31),
      ).thenAnswer((_) async => Right(couponPage)),
      build: build,
      act: (bloc) => bloc.add(const LoadCouponResultsEvent(31)),
      expect: () => [
        const CampaignsState(),
        CampaignsState(
          detailsStatus: CampaignsStatus.loaded,
          couponResults: couponPage,
        ),
      ],
    );

    blocTest<CampaignsBloc, CampaignsState>(
      'one that cannot be read says why',
      setUp: () => when(() => getCouponResults(31)).thenAnswer(
        (_) async => const Left(NetworkFailure('Network connection error')),
      ),
      build: build,
      act: (bloc) => bloc.add(const LoadCouponResultsEvent(31)),
      expect: () => [
        const CampaignsState(),
        const CampaignsState(
          detailsStatus: CampaignsStatus.error,
          detailsError: 'Network connection error',
        ),
      ],
    );
  });
}
