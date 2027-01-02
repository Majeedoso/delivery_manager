import 'dart:convert';
import 'dart:io';

import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/network/api_constance.dart';
import 'package:delivery_manager/core/network/request_failure.dart';
import 'package:delivery_manager/core/services/logging_service.dart';
import 'package:delivery_manager/features/catalog_scan/domain/entities/catalog_scan.dart';
import 'package:dio/dio.dart';

/// A page of the catalog's copy; the last one brings the lists of the form.
typedef CatalogSyncPage = ({
  List<Map<String, dynamic>> products,
  String? cursor,
  bool hasMore,
  List? categories,
  List? kinds,
});

/// What the phone that scans tells the server and reads from it. Each request
/// fails with a [SyncException]; none repeats itself (the queue does).
class CatalogScanRemoteDataSource {
  final Dio dio;
  final LoggingService _logger;

  CatalogScanRemoteDataSource({required this.dio, LoggingService? logger})
    : _logger = logger ?? LoggingService();

  /// The RetryInterceptor counts from here: past its last try already.
  static final _once = Options(extra: {'retryCount': 99});

  /// What changed in the catalog since [cursor]: all of it without one.
  Future<CatalogSyncPage> sync(String? cursor) =>
      _asked('read the catalog', () async {
        final response = await dio.get(
          ApiConstance.catalogSyncPath,
          queryParameters: {'cursor': ?cursor},
          options: _once,
        );
        final data = response.data['data'] as Map<String, dynamic>;
        return (
          products: (data['products'] as List).cast<Map<String, dynamic>>(),
          cursor: data['cursor'] as String?,
          hasMore: data['has_more'] as bool,
          categories: data['categories'] as List?,
          kinds: data['kinds'] as List?,
        );
      });

  /// Whether the server keeps the check for a decision, and the product as it
  /// has it now.
  Future<({bool isInReview, Map<String, dynamic>? product})> sendCheck(
    Map<String, dynamic> check,
    File? photo,
  ) => _asked('send a check', () async {
    final response = await dio.post(
      ApiConstance.catalogChecksPath,
      data: FormData.fromMap({
        'check': jsonEncode(check),
        // (one lost since does not hold back what was written)
        if (photo != null && photo.existsSync())
          'photo': await MultipartFile.fromFile(
            photo.path,
            filename: photo.uri.pathSegments.last,
          ),
      }),
      options: _once,
    );
    final data = response.data['data'] as Map<String, dynamic>;
    return (
      isInReview: data['check']['state'] == 'waiting',
      product: data['product'] as Map<String, dynamic>?,
    );
  });

  Future<void> saveVisit(ShopVisit visit) => _asked(
    'send a visit',
    () => dio.put(
      ApiConstance.catalogVisitPath(visit.uuid),
      data: {
        'place': visit.place,
        'city': visit.city,
        'address': visit.address,
        'note': visit.note,
        'scanned': visit.scanned,
        'started_at': visit.startedAt.toUtc().toIso8601String(),
        'finished_at': visit.finishedAt?.toUtc().toIso8601String(),
      },
      options: _once,
    ),
  );

  Future<T> _asked<T>(String request, Future<T> Function() ask) async {
    try {
      return await ask();
    } catch (error) {
      _logger.error(
        'CatalogScanRemoteDataSource: $request failed',
        error: error,
      );
      throw _problemOf(error);
    }
  }

  SyncException _problemOf(Object error) {
    final response = error is DioException ? error.response : null;
    if (error is DioException && response == null) {
      return const SyncException(SyncProblem.offline);
    }
    final message = switch (requestFailureOf(error)) {
      ServerException(:final message) => message,
      _ => '',
    };
    final wait = switch (response?.data) {
      {'retry_after': final int seconds} => Duration(seconds: seconds),
      _ => null,
    };
    return SyncException(
      switch (response?.statusCode) {
        401 => SyncProblem.signedOut,
        403 || 408 || 429 => SyncProblem.notNow,
        final status? when status >= 400 && status < 500 => SyncProblem.refused,
        // The server failed, or answered what the app cannot read
        _ => SyncProblem.notNow,
      },
      message: message,
      wait: wait,
    );
  }
}
