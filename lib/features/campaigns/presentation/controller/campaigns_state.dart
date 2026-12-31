import 'package:delivery_manager/features/campaigns/domain/entities/campaign.dart';
import 'package:equatable/equatable.dart';

enum CampaignsStatus { loading, loaded, error }

class CampaignsState extends Equatable {
  /// The campaigns asked for, and the last page read.
  final CampaignsQuery query;
  final CampaignsStatus status;

  /// The newest first, each once.
  final List<Campaign> campaigns;
  final bool hasMore;

  /// The next campaigns, or a campaign's next codes, are on their way.
  final bool isLoadingMore;

  /// The campaign just made: its page opens, where its codes are made.
  final Campaign? created;

  /// Why the list could not be read.
  final String? errorMessage;

  /// Why a next page or a save failed: the page stays, and says it once.
  final String? actionFailure;

  /// The campaign's page, or the code's, each on its own bloc.
  final CampaignsStatus detailsStatus;
  final CampaignDetails? details;
  final CouponResults? couponResults;
  final String? detailsError;

  const CampaignsState({
    this.query = const CampaignsQuery(),
    this.status = CampaignsStatus.loading,
    this.campaigns = const [],
    this.hasMore = false,
    this.isLoadingMore = false,
    this.created,
    this.errorMessage,
    this.actionFailure,
    this.detailsStatus = CampaignsStatus.loading,
    this.details,
    this.couponResults,
    this.detailsError,
  });

  CampaignsState copyWith({
    CampaignsQuery? query,
    CampaignsStatus? status,
    List<Campaign>? campaigns,
    bool? hasMore,
    bool? isLoadingMore,
    Campaign? created,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? actionFailure,
    bool clearActionFailure = false,
    CampaignsStatus? detailsStatus,
    CampaignDetails? details,
    CouponResults? couponResults,
    String? detailsError,
    bool clearDetailsError = false,
  }) => CampaignsState(
    query: query ?? this.query,
    status: status ?? this.status,
    campaigns: campaigns ?? this.campaigns,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    created: created ?? this.created,
    errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
    actionFailure: clearActionFailure
        ? null
        : actionFailure ?? this.actionFailure,
    detailsStatus: detailsStatus ?? this.detailsStatus,
    details: details ?? this.details,
    couponResults: couponResults ?? this.couponResults,
    detailsError: clearDetailsError ? null : detailsError ?? this.detailsError,
  );

  @override
  List<Object?> get props => [
    query,
    status,
    campaigns,
    hasMore,
    isLoadingMore,
    created,
    errorMessage,
    actionFailure,
    detailsStatus,
    details,
    couponResults,
    detailsError,
  ];
}
