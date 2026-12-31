import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/campaigns/domain/entities/campaign.dart';
import 'package:delivery_manager/features/campaigns/domain/repository/base_campaigns_repository.dart';

/// A page of campaigns, the newest first.
class GetCampaignsUseCase extends BaseUseCase<CampaignsPage, CampaignsQuery> {
  final BaseCampaignsRepository repository;

  GetCampaignsUseCase(this.repository);

  @override
  Future<Either<Failure, CampaignsPage>> call(CampaignsQuery parameters) =>
      repository.getCampaigns(parameters);
}

/// Makes a campaign, or renames one.
class SaveCampaignUseCase extends BaseUseCase<Campaign, CampaignDraft> {
  final BaseCampaignsRepository repository;

  SaveCampaignUseCase(this.repository);

  @override
  Future<Either<Failure, Campaign>> call(CampaignDraft parameters) =>
      repository.saveCampaign(parameters);
}

/// A campaign, what its codes brought together, and a line per code of the
/// page asked for.
class GetCampaignDetailsUseCase
    extends BaseUseCase<CampaignDetails, ({int id, int page})> {
  final BaseCampaignsRepository repository;

  GetCampaignDetailsUseCase(this.repository);

  @override
  Future<Either<Failure, CampaignDetails>> call(
    ({int id, int page}) parameters,
  ) => repository.getCampaign(parameters.id, page: parameters.page);
}

/// What one code brought.
class GetCouponResultsUseCase extends BaseUseCase<CouponResults, int> {
  final BaseCampaignsRepository repository;

  GetCouponResultsUseCase(this.repository);

  @override
  Future<Either<Failure, CouponResults>> call(int parameters) =>
      repository.getCouponResults(parameters);
}
