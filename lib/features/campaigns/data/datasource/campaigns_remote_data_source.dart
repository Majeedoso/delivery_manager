import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/network/api_constance.dart';
import 'package:delivery_manager/core/network/request_failure.dart';
import 'package:delivery_manager/core/services/logging_service.dart';
import 'package:delivery_manager/features/campaigns/data/models/campaign_model.dart';
import 'package:delivery_manager/features/campaigns/domain/entities/campaign.dart';
import 'package:dio/dio.dart';

abstract class BaseCampaignsRemoteDataSource {
  Future<CampaignsPageModel> getCampaigns(CampaignsQuery query);

  Future<CampaignModel> saveCampaign(CampaignDraft draft);

  Future<CampaignDetailsModel> getCampaign(int id, {int page});

  Future<CouponResultsModel> getCouponResults(int couponId);
}

/// The campaigns on the server's `/manager/campaigns`, and what one code
/// brought on `/manager/coupons/{id}`.
class CampaignsRemoteDataSource implements BaseCampaignsRemoteDataSource {
  final Dio dio;
  final LoggingService _logger;

  CampaignsRemoteDataSource({required this.dio, LoggingService? logger})
    : _logger = logger ?? LoggingService();

  @override
  Future<CampaignsPageModel> getCampaigns(CampaignsQuery query) async {
    try {
      final response = await dio.get(
        ApiConstance.managerCampaignsPath,
        queryParameters: {
          'page': query.page,
          'per_page': 10,
          if (query.search.isNotEmpty) 'search': query.search,
        },
      );
      return CampaignsPageModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw _failure(e, 'get the campaigns');
    }
  }

  @override
  Future<CampaignModel> saveCampaign(CampaignDraft draft) async {
    final body = {
      'name': draft.name,
      'description': draft.description,
      'once_per_customer': draft.oncePerCustomer,
    };
    try {
      final response = draft.id == null
          ? await dio.post(ApiConstance.managerCampaignsPath, data: body)
          : await dio.put(
              ApiConstance.managerCampaignPath(draft.id!),
              data: body,
            );
      return CampaignModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw _failure(e, 'save campaign ${draft.id ?? 'new'}');
    }
  }

  @override
  Future<CampaignDetailsModel> getCampaign(int id, {int page = 1}) async {
    try {
      final response = await dio.get(
        ApiConstance.managerCampaignPath(id),
        queryParameters: {'page': page, 'per_page': CampaignDetails.pageSize},
      );
      return CampaignDetailsModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw _failure(e, 'get campaign $id');
    }
  }

  @override
  Future<CouponResultsModel> getCouponResults(int couponId) async {
    try {
      final response = await dio.get(
        ApiConstance.managerCouponByIdPath(couponId),
      );
      return CouponResultsModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw _failure(e, 'get the results of coupon $couponId');
    }
  }

  /// What a failed request tells the manager: the server's reason, or that
  /// the network failed ([requestFailureOf]).
  Exception _failure(Object error, String request) {
    _logger.error('CampaignsRemoteDataSource: $request failed', error: error);
    if (error is ServerException) return error;
    if (error is NetworkException) return error;
    return requestFailureOf(error);
  }
}
