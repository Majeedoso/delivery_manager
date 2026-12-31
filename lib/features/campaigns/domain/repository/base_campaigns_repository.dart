import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/campaigns/domain/entities/campaign.dart';

abstract class BaseCampaignsRepository {
  Future<Either<Failure, CampaignsPage>> getCampaigns(CampaignsQuery query);

  Future<Either<Failure, Campaign>> saveCampaign(CampaignDraft draft);

  Future<Either<Failure, CampaignDetails>> getCampaign(int id, {int page});

  Future<Either<Failure, CouponResults>> getCouponResults(int couponId);
}
