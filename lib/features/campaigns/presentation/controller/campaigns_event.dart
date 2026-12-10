import 'package:delivery_manager/features/campaigns/domain/entities/campaign.dart';
import 'package:equatable/equatable.dart';

abstract class CampaignsEvent extends Equatable {
  const CampaignsEvent();

  @override
  List<Object?> get props => [];
}

/// Reads the first page of the campaigns whose name holds [search]: on
/// opening, new words, a pull, a retry, a return from a campaign.
class LoadCampaignsEvent extends CampaignsEvent {
  final String search;

  const LoadCampaignsEvent([this.search = '']);

  @override
  List<Object?> get props => [search];
}

/// Reads the next page as the list is scrolled.
class LoadMoreCampaignsEvent extends CampaignsEvent {
  const LoadMoreCampaignsEvent();
}

/// Makes a campaign, or renames one.
class SaveCampaignEvent extends CampaignsEvent {
  final CampaignDraft draft;

  const SaveCampaignEvent(this.draft);

  @override
  List<Object?> get props => [draft];
}

/// Reads a campaign's page.
class LoadCampaignEvent extends CampaignsEvent {
  final int id;

  const LoadCampaignEvent(this.id);

  @override
  List<Object?> get props => [id];
}

/// Reads a code's page.
class LoadCouponResultsEvent extends CampaignsEvent {
  final int couponId;

  const LoadCouponResultsEvent(this.couponId);

  @override
  List<Object?> get props => [couponId];
}

/// The page said why a next page or a save failed.
class ClearCampaignsFailureEvent extends CampaignsEvent {
  const ClearCampaignsFailureEvent();
}
