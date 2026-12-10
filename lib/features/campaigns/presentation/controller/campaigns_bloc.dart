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

  /// Counts the first pages asked for: an answer to older words, arriving
  /// late, is dropped.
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
            ),
          );
        } else if (state.details case final details?) {
          emit(
            state.copyWith(
              details: CampaignDetails(
                campaign: saved,
                results: details.results,
                codes: details.codes,
              ),
            ),
          );
        }
      },
    );
  }

  Future<void> _onLoadCampaign(
    LoadCampaignEvent event,
    Emitter<CampaignsState> emit,
  ) async {
    emit(
      state.copyWith(
        detailsStatus: CampaignsStatus.loading,
        clearDetailsError: true,
      ),
    );
    final result = await getCampaign(event.id);
    result.fold(
      (failure) => emit(
        state.copyWith(
          detailsStatus: CampaignsStatus.error,
          detailsError: failure.message,
        ),
      ),
      (details) => emit(
        state.copyWith(detailsStatus: CampaignsStatus.loaded, details: details),
      ),
    );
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
