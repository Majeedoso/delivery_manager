import 'package:delivery_manager/features/campaigns/domain/entities/campaign.dart';
import 'package:delivery_manager/features/campaigns/domain/usecases/campaigns_usecases.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_event.dart';
import 'package:delivery_manager/features/campaigns/presentation/controller/campaigns_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The manager's advertising campaigns (the owner's ask, 2026-12-09): the
/// list, 10 at a time as it is scrolled, a campaign made or renamed, and what
/// a campaign's codes brought, or one code's. Each page holds its own bloc.
class CampaignsBloc extends Bloc<CampaignsEvent, CampaignsState> {
  final GetCampaignsUseCase getCampaigns;
  final SaveCampaignUseCase saveCampaign;
  final GetCampaignDetailsUseCase getCampaign;
  final GetCouponResultsUseCase getCouponResults;

  /// Counts the first pages asked for: an answer to older words, or a
  /// campaign's codes read before its page was read again, arriving late, is
  /// dropped.
  int _listRequest = 0;

  CampaignsBloc({
    required this.getCampaigns,
    required this.saveCampaign,
    required this.getCampaign,
    required this.getCouponResults,
  }) : super(const CampaignsState()) {
    on<LoadCampaignsEvent>(_onLoad);
    on<LoadMoreCampaignsEvent>(_onLoadMore);
    on<SaveCampaignEvent>(_onSave);
    on<LoadCampaignEvent>(_onLoadCampaign);
    on<LoadMoreCodesEvent>(_onLoadMoreCodes);
    on<LoadCouponResultsEvent>(_onLoadCouponResults);
    on<ClearCampaignsFailureEvent>(
      (event, emit) => emit(state.copyWith(clearActionFailure: true)),
    );
  }

  Future<void> _onLoad(
    LoadCampaignsEvent event,
    Emitter<CampaignsState> emit,
  ) async {
    final request = ++_listRequest;
    final query = CampaignsQuery(search: event.search);
    emit(
      state.copyWith(
        query: query,
        status: CampaignsStatus.loading,
        isLoadingMore: false,
        clearErrorMessage: true,
      ),
    );

    final result = await getCampaigns(query);
    if (request != _listRequest) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CampaignsStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (page) => emit(
        state.copyWith(
          status: CampaignsStatus.loaded,
          campaigns: page.campaigns,
          hasMore: page.hasMore,
        ),
      ),
    );
  }

  Future<void> _onLoadMore(
    LoadMoreCampaignsEvent event,
    Emitter<CampaignsState> emit,
  ) async {
    if (state.status != CampaignsStatus.loaded ||
        !state.hasMore ||
        state.isLoadingMore) {
      return;
    }
    final request = _listRequest;
    final next = state.query.nextPage();
    emit(state.copyWith(isLoadingMore: true));

    final result = await getCampaigns(next);
    // Other words were typed meanwhile: their own first page is on its way
    if (request != _listRequest) return;

    result.fold(
      (failure) => emit(
        state.copyWith(isLoadingMore: false, actionFailure: failure.message),
      ),
      (page) {
        // A campaign made meanwhile pushed the last ones onto this page
        final shown = {for (final campaign in state.campaigns) campaign.id};
        emit(
          state.copyWith(
            query: next,
            campaigns: [
              ...state.campaigns,
              ...page.campaigns.where((c) => !shown.contains(c.id)),
            ],
            hasMore: page.hasMore,
            isLoadingMore: false,
          ),
        );
      },
    );
  }

  Future<void> _onSave(
    SaveCampaignEvent event,
    Emitter<CampaignsState> emit,
  ) async {
    final result = await saveCampaign(event.draft);
    result.fold(
      (failure) => emit(state.copyWith(actionFailure: failure.message)),
      (saved) {
        if (event.draft.id == null) {
          // The newest: the list's first
          emit(
            state.copyWith(
              status: CampaignsStatus.loaded,
              campaigns: [saved, ...state.campaigns],
              created: saved,
            ),
          );
        } else if (state.details case final details?) {
          emit(state.copyWith(details: details.copyWith(campaign: saved)));
        }
      },
    );
  }

  Future<void> _onLoadCampaign(
    LoadCampaignEvent event,
    Emitter<CampaignsState> emit,
  ) async {
    final request = ++_listRequest;
    emit(
      state.copyWith(
        detailsStatus: CampaignsStatus.loading,
        isLoadingMore: false,
        clearDetailsError: true,
      ),
    );

    var codes = event.codeId == null
        ? const <CampaignCode>[]
        : state.details?.codes ?? const <CampaignCode>[];
    final at = codes.indexWhere((code) => code.id == event.codeId);
    CampaignDetails? details;
    // The first page has the results; the code's own may be further down
    for (final page in {1, at ~/ CampaignDetails.pageSize + 1}) {
      final result = await getCampaign((id: event.id, page: page));
      if (request != _listRequest) return;

      final read = result.fold((failure) {
        emit(
          state.copyWith(
            detailsStatus: CampaignsStatus.error,
            detailsError: failure.message,
          ),
        );
        return null;
      }, (read) => read);
      if (read == null) return;
      codes = _withPage(codes, page, read.codes);
      details = (details ?? read).copyWith(
        campaign: read.campaign,
        codes: codes,
      );
    }
    emit(
      state.copyWith(detailsStatus: CampaignsStatus.loaded, details: details),
    );
  }

  Future<void> _onLoadMoreCodes(
    LoadMoreCodesEvent event,
    Emitter<CampaignsState> emit,
  ) async {
    final details = state.details;
    if (details == null ||
        state.detailsStatus != CampaignsStatus.loaded ||
        !details.hasMoreCodes ||
        state.isLoadingMore) {
      return;
    }
    final request = _listRequest;
    final page = details.codes.length ~/ CampaignDetails.pageSize + 1;
    emit(state.copyWith(isLoadingMore: true));

    final result = await getCampaign((id: details.campaign.id, page: page));
    // The page is being read again from its first codes
    if (request != _listRequest) return;

    result.fold(
      (failure) => emit(
        state.copyWith(isLoadingMore: false, actionFailure: failure.message),
      ),
      (next) => emit(
        state.copyWith(
          isLoadingMore: false,
          details: details.copyWith(
            campaign: next.campaign,
            codes: _withPage(details.codes, page, next.codes),
          ),
        ),
      ),
    );
  }

  /// [shown] with a page of codes read (again), each code once: one that left
  /// the campaign moved the next ones up a place.
  static List<CampaignCode> _withPage(
    List<CampaignCode> shown,
    int page,
    List<CampaignCode> read,
  ) {
    final start = (page - 1) * CampaignDetails.pageSize;
    final ids = {for (final code in read) code.id};
    bool elsewhere(CampaignCode code) => !ids.contains(code.id);
    return [
      ...shown.take(start).where(elsewhere),
      ...read,
      ...shown.skip(start + CampaignDetails.pageSize).where(elsewhere),
    ];
  }

  Future<void> _onLoadCouponResults(
    LoadCouponResultsEvent event,
    Emitter<CampaignsState> emit,
  ) async {
    emit(
      state.copyWith(
        detailsStatus: CampaignsStatus.loading,
        clearDetailsError: true,
      ),
    );
    final result = await getCouponResults(event.couponId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          detailsStatus: CampaignsStatus.error,
          detailsError: failure.message,
        ),
      ),
      (page) => emit(
        state.copyWith(
          detailsStatus: CampaignsStatus.loaded,
          couponResults: page,
        ),
      ),
    );
  }
}
