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
/// dropped, a campaign made (its page then opens) or changed in place, a
/// failure said while the page stays; a campaign's page, its codes read as it
/// is scrolled, and a code's.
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

  /// A campaign's page as the bloc holds it.
  CampaignDetails detailsOf(Map<String, dynamic> json) =>
      CampaignDetailsModel.fromJson(
        json['data'] as Map<String, dynamic>,
      ).copyWith();
  final details = detailsOf(
    campaignDetailsJson(batches: [campaignBatchJson()]),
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
    const summer = CampaignDraft(name: 'Summer', oncePerCustomer: true);
    final made = CampaignModel.fromJson(
      campaignJson(id: 21, name: 'Summer', codesCount: 0, brought: false),
    );

    blocTest<CampaignsBloc, CampaignsState>(
      'a new one goes on top of the list, the newest, and is to open',
      setUp: () => when(
        () => saveCampaign(summer),
      ).thenAnswer((_) async => Right(made)),
      build: build,
      seed: () => firstPage,
      act: (bloc) => bloc.add(const SaveCampaignEvent(summer)),
      expect: () => [
        firstPage.copyWith(campaigns: [made, ...firstTen], created: made),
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
        CampaignsState(
          status: CampaignsStatus.loaded,
          campaigns: [made],
          created: made,
        ),
      ],
    );

    group('changed on its page', () {
      const changed = CampaignDraft(
        id: 8,
        name: 'Ramadan 2026',
        oncePerCustomer: true,
      );

      blocTest<CampaignsBloc, CampaignsState>(
        'it is changed there, its results and its codes kept; it opens nothing',
        setUp: () => when(() => saveCampaign(changed)).thenAnswer(
          (_) async => Right(
            CampaignModel.fromJson(
              campaignJson(
                name: 'Ramadan 2026',
                oncePerCustomer: true,
                brought: false,
              ),
            ),
          ),
        ),
        build: build,
        seed: () => CampaignsState(
          detailsStatus: CampaignsStatus.loaded,
          details: details,
        ),
        act: (bloc) => bloc.add(const SaveCampaignEvent(changed)),
        verify: (bloc) {
          final shown = bloc.state.details!;
          expect(shown.campaign.name, 'Ramadan 2026');
          expect(shown.campaign.oncePerCustomer, isTrue);
          expect(shown.results, details.results);
          expect(shown.batches, details.batches);
          expect(shown.codes, details.codes);
          expect(bloc.state.created, isNull);
        },
      );
    });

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
        () => getCampaign((id: 8, page: 1)),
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
        () => getCampaign((id: 8, page: 1)),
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
      setUp: () => when(() => getCampaign((id: 99, page: 1))).thenAnswer(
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

  // Hundreds of them once they are made together (2026-12-30)
  group('a campaign\'s codes', () {
    /// A page of the campaign as the server gives it: the codes [ids], out of
    /// [total].
    CampaignDetails read(int page, Iterable<int> ids, {int total = 25}) =>
        detailsOf(
          campaignDetailsJson(
            page: page,
            total: total,
            codes: [
              for (final id in ids) campaignCodeJson(id: id, code: 'CODE$id'),
            ],
          ),
        );

    Iterable<int> ids(int from, int to) => [for (var i = from; i <= to; i++) i];

    void answers(int page, CampaignDetails details) => when(
      () => getCampaign((id: 8, page: page)),
    ).thenAnswer((_) async => Right(details));

    CampaignsState showing(CampaignDetails details) =>
        CampaignsState(detailsStatus: CampaignsStatus.loaded, details: details);

    List<int> shownBy(CampaignsBloc bloc) => [
      for (final code in bloc.state.details!.codes) code.id,
    ];

    /// The first page, with every code of the 25 scrolled to.
    final all25 = read(1, ids(1, 25));

    blocTest<CampaignsBloc, CampaignsState>(
      'the next ones are added under the first, the results kept',
      setUp: () => answers(2, read(2, ids(11, 20))),
      build: build,
      seed: () => showing(read(1, ids(1, 10))),
      act: (bloc) => bloc.add(const LoadMoreCodesEvent()),
      expect: () => [
        showing(read(1, ids(1, 10))).copyWith(isLoadingMore: true),
        showing(read(1, ids(1, 20))),
      ],
    );

    blocTest<CampaignsBloc, CampaignsState>(
      'the last ones: nothing more is asked after them',
      setUp: () => answers(3, read(3, ids(21, 25))),
      build: build,
      seed: () => showing(read(1, ids(1, 20))),
      act: (bloc) async {
        bloc.add(const LoadMoreCodesEvent());
        await pumpEventQueue();
        bloc.add(const LoadMoreCodesEvent());
      },
      expect: () => [
        showing(read(1, ids(1, 20))).copyWith(isLoadingMore: true),
        showing(all25),
      ],
      verify: (_) => verify(() => getCampaign(any())).called(1),
    );

    // The codes come in the order they were made: one taken out of the
    // campaign meanwhile moved the next ones up a place
    blocTest<CampaignsBloc, CampaignsState>(
      'each is shown once, though one left the campaign meanwhile',
      setUp: () => answers(2, read(2, ids(12, 21), total: 24)),
      build: build,
      seed: () => showing(read(1, ids(1, 10))),
      act: (bloc) => bloc.add(const LoadMoreCodesEvent()),
      verify: (bloc) {
        expect(shownBy(bloc), [...ids(1, 10), ...ids(12, 21)]);
        expect(bloc.state.details!.campaign.codesCount, 24);
        expect(bloc.state.details!.hasMoreCodes, isTrue);
      },
    );

    for (final (moment, busy) in [
      (
        'a page is on its way',
        showing(read(1, ids(1, 10))).copyWith(isLoadingMore: true),
      ),
      (
        'the campaign is read again',
        showing(
          read(1, ids(1, 10)),
        ).copyWith(detailsStatus: CampaignsStatus.loading),
      ),
    ]) {
      blocTest<CampaignsBloc, CampaignsState>(
        'nothing more is asked while $moment',
        build: build,
        seed: () => busy,
        act: (bloc) => bloc.add(const LoadMoreCodesEvent()),
        expect: () => <CampaignsState>[],
        verify: (_) => verifyNever(() => getCampaign(any())),
      );
    }

    blocTest<CampaignsBloc, CampaignsState>(
      'next ones that fail are said, and the page stays',
      setUp: () => when(() => getCampaign((id: 8, page: 2))).thenAnswer(
        (_) async => const Left(NetworkFailure('Network connection error')),
      ),
      build: build,
      seed: () => showing(read(1, ids(1, 10))),
      act: (bloc) => bloc.add(const LoadMoreCodesEvent()),
      expect: () => [
        showing(read(1, ids(1, 10))).copyWith(isLoadingMore: true),
        showing(
          read(1, ids(1, 10)),
        ).copyWith(actionFailure: 'Network connection error'),
      ],
    );

    blocTest<CampaignsBloc, CampaignsState>(
      'a pull reads the campaign again from its first ones',
      setUp: () => answers(1, read(1, ids(1, 10))),
      build: build,
      seed: () => showing(all25),
      act: (bloc) => bloc.add(const LoadCampaignEvent(8)),
      expect: () => [
        showing(all25).copyWith(detailsStatus: CampaignsStatus.loading),
        showing(read(1, ids(1, 10))),
      ],
    );

    blocTest<CampaignsBloc, CampaignsState>(
      'back from one of the first, only they are read again; the others stay',
      setUp: () => answers(1, read(1, ids(1, 10))),
      build: build,
      seed: () => showing(all25),
      act: (bloc) => bloc.add(const LoadCampaignEvent(8, codeId: 4)),
      expect: () => [
        showing(all25).copyWith(detailsStatus: CampaignsStatus.loading),
        showing(all25),
      ],
      verify: (_) => verify(() => getCampaign(any())).called(1),
    );

    blocTest<CampaignsBloc, CampaignsState>(
      'back from one further down, its own page is read again too',
      setUp: () {
        answers(1, read(1, ids(1, 10)));
        // 17 was switched off on its page
        answers(
          2,
          detailsOf(
            campaignDetailsJson(
              page: 2,
              total: 25,
              codes: [
                for (final id in ids(11, 20))
                  campaignCodeJson(
                    id: id,
                    code: 'CODE$id',
                    status: id == 17 ? 'disabled' : 'active',
                  ),
              ],
            ),
          ),
        );
      },
      build: build,
      seed: () => showing(all25),
      act: (bloc) => bloc.add(const LoadCampaignEvent(8, codeId: 17)),
      verify: (bloc) {
        verify(() => getCampaign(any())).called(2);
        expect(shownBy(bloc), ids(1, 25));
        expect(bloc.state.details!.codes[16].status, 'disabled');
        expect(bloc.state.details!.campaign.activeCodesCount, 24);
        expect(bloc.state.details!.results, details.results);
        expect(bloc.state.detailsStatus, CampaignsStatus.loaded);
      },
    );

    blocTest<CampaignsBloc, CampaignsState>(
      'back from one taken out of the campaign, it is gone and the others are '
      'shown once',
      setUp: () {
        answers(1, read(1, ids(1, 10), total: 24));
        answers(2, read(2, [...ids(11, 16), ...ids(18, 21)], total: 24));
      },
      build: build,
      seed: () => showing(all25),
      act: (bloc) => bloc.add(const LoadCampaignEvent(8, codeId: 17)),
      verify: (bloc) {
        expect(shownBy(bloc), [...ids(1, 16), ...ids(18, 25)]);
        expect(bloc.state.details!.hasMoreCodes, isFalse);
      },
    );

    blocTest<CampaignsBloc, CampaignsState>(
      'back from one whose page cannot be read, the campaign says why',
      setUp: () {
        answers(1, read(1, ids(1, 10)));
        when(() => getCampaign((id: 8, page: 2))).thenAnswer(
          (_) async => const Left(NetworkFailure('Network connection error')),
        );
      },
      build: build,
      seed: () => showing(all25),
      act: (bloc) => bloc.add(const LoadCampaignEvent(8, codeId: 17)),
      expect: () => [
        showing(all25).copyWith(detailsStatus: CampaignsStatus.loading),
        showing(all25).copyWith(
          detailsStatus: CampaignsStatus.error,
          detailsError: 'Network connection error',
        ),
      ],
    );

    test('next ones asked before the campaign was read again, arriving late, '
        'are dropped', () async {
      final slow = Completer<Either<Failure, CampaignDetails>>();
      answers(1, read(1, ids(1, 10)));
      when(() => getCampaign((id: 8, page: 2))).thenAnswer((_) => slow.future);
      final bloc = build()..add(const LoadCampaignEvent(8));
      await pumpEventQueue();
      bloc
        ..add(const LoadMoreCodesEvent())
        ..add(const LoadCampaignEvent(8));
      await pumpEventQueue();

      slow.complete(Right(read(2, ids(11, 20))));
      await pumpEventQueue();

      expect(shownBy(bloc), ids(1, 10));
      expect(bloc.state.isLoadingMore, isFalse);
      await bloc.close();
    });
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
