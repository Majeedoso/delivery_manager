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

/// Reads a campaign's page from its first codes. On the way back from one of
/// them ([codeId]), those scrolled to stay, and that one is read again.
class LoadCampaignEvent extends CampaignsEvent {
  final int id;
  final int? codeId;

  const LoadCampaignEvent(this.id, {this.codeId});

  @override
  List<Object?> get props => [id, codeId];
}

/// Reads the campaign's next codes as its page is scrolled.
class LoadMoreCodesEvent extends CampaignsEvent {
  const LoadMoreCodesEvent();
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
