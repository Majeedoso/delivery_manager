import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/network/api_constance.dart';
import 'package:delivery_manager/core/network/request_failure.dart';
import 'package:delivery_manager/core/services/logging_service.dart';
import 'package:delivery_manager/features/catalog_scan/data/models/catalog_review_json.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_review.dart';
import 'package:delivery_manager/features/catalog_scan/domain/repository/base_catalog_review_repository.dart';
import 'package:dio/dio.dart';

/// The checks made in the shops, the visits and the progress, on the server's
/// `/catalog/...`.
class CatalogReviewRemoteDataSource {
  final Dio dio;
  final LoggingService _logger;

  CatalogReviewRemoteDataSource({required this.dio, LoggingService? logger})
    : _logger = logger ?? LoggingService();

  Future<Rows<CatalogCheck>> getChecks(ChecksQuery query, int page) =>
      _rows('checks', ApiConstance.catalogChecksPath, checkFromJson, {
        'page': page,
        'per_page': 10,
        'state': ?query.state?.name,
        'result': ?query.result?.key,
        'product_id': ?query.productId,
        'visit': ?query.visit,
        'place': ?query.place,
        'city': ?query.city,
      });

  Future<Rows<PastVisit>> getVisits(int page) => _rows(
    'visits',
    ApiConstance.catalogVisitsPath,
    visitFromJson,
    {'page': page, 'per_page': 10},
  );

  Future<CatalogCheck> decide(
    int id, {
    required bool isTaken,
    required List<String>? fields,
    required String note,
  }) => _asked('decide on check $id', () async {
    try {
      final response = await dio.post(
        ApiConstance.catalogCheckDecisionPath(id),
        data: {
          'action': isTaken ? 'accept' : 'refuse',
          'fields': ?fields,
          'note': note,
        },
      );
      return checkFromJson(
        response.data['data']['check'] as Map<String, dynamic>,
      );
    } on DioException catch (error) {
      if (!const [404, 409].contains(error.response?.statusCode)) rethrow;
      throw ServerException(
        message: failureText(requestFailureOf(error)),
        errorCode: BaseCatalogReviewRepository.decidedAlready,
      );
    }
  });

  Future<CatalogProgress> getProgress() => _asked('get the progress', () async {
    final response = await dio.get(ApiConstance.catalogProgressPath);
    return progressFromJson(response.data['data'] as Map<String, dynamic>);
  });

  Future<Rows<T>> _rows<T>(
    String name,
    String path,
    T Function(Map<String, dynamic> row) read,
    Map<String, dynamic> query,
  ) => _asked('get the $name', () async {
    final response = await dio.get(path, queryParameters: query);
    final data = response.data['data'];
    return Rows([
      for (final row in data[name] as List) read(row as Map<String, dynamic>),
    ], hasMore: data['pagination']['has_more_pages'] as bool);
  });

  Future<T> _asked<T>(String request, Future<T> Function() ask) async {
    try {
      return await ask();
    } on ServerException {
      rethrow;
    } catch (error) {
      _logger.error('CatalogReview: $request failed', error: error);
      throw requestFailureOf(error);
    }
  }
}
