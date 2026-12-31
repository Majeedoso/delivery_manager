import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/campaigns/data/datasource/campaigns_remote_data_source.dart';
import 'package:delivery_manager/features/campaigns/domain/entities/campaign.dart';
import 'package:delivery_manager/features/campaigns/domain/repository/base_campaigns_repository.dart';

class CampaignsRepositoryImpl implements BaseCampaignsRepository {
  final BaseCampaignsRemoteDataSource remoteDataSource;

  CampaignsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, CampaignsPage>> getCampaigns(CampaignsQuery query) =>
      _guard(() => remoteDataSource.getCampaigns(query));

  @override
  Future<Either<Failure, Campaign>> saveCampaign(CampaignDraft draft) =>
      _guard(() => remoteDataSource.saveCampaign(draft));

  @override
  Future<Either<Failure, CampaignDetails>> getCampaign(
    int id, {
    int page = 1,
  }) => _guard(() => remoteDataSource.getCampaign(id, page: page));

  @override
  Future<Either<Failure, CouponResults>> getCouponResults(int couponId) =>
      _guard(() => remoteDataSource.getCouponResults(couponId));

  static Future<Either<Failure, T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } catch (error) {
      return Left(_failureOf(error));
    }
  }

  static Failure _failureOf(Object error) => switch (error) {
    ServerException(:final message, :final errorCode) => ServerFailure(
      message,
      errorCode: errorCode,
    ),
    NetworkException(:final message) => NetworkFailure(message),
    _ => ServerFailure(error.toString()),
  };
}
