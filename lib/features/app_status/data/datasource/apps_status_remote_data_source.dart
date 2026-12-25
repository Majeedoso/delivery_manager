import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/network/api_constance.dart';
import 'package:delivery_manager/core/network/request_failure.dart';
import 'package:delivery_manager/core/services/logging_service.dart';
import 'package:delivery_manager/features/app_status/data/models/apps_status_model.dart';
import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:dio/dio.dart';

/// Each call answers the page as it then stands.
abstract class BaseAppsStatusRemoteDataSource {
  Future<AppsStatus> getAppsStatus();

  /// Saves the five apps and the note, in place of what the server had.
  Future<AppsStatus> saveAppsStatus(
    Map<ManagedApp, AppStatus> apps,
    String? note,
  );
}

/// The apps' status, on the server's `/manager/app-status`.
class AppsStatusRemoteDataSource implements BaseAppsStatusRemoteDataSource {
  final Dio dio;
  final LoggingService _logger;

  AppsStatusRemoteDataSource({required this.dio, LoggingService? logger})
    : _logger = logger ?? LoggingService();

  @override
  Future<AppsStatus> getAppsStatus() =>
      _page(() => dio.get(ApiConstance.managerAppStatusPath), 'get');

  @override
  Future<AppsStatus> saveAppsStatus(
    Map<ManagedApp, AppStatus> apps,
    String? note,
  ) => _page(
    () => dio.put(
      ApiConstance.managerAppStatusPath,
      data: appsStatusBody(apps, note),
    ),
    'save',
  );

  Future<AppsStatus> _page(
    Future<Response> Function() request,
    String what,
  ) async {
    try {
      final response = await request();
      return appsStatusFromJson(response.data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw _failure(e, '$what the apps status');
    }
  }

  /// What a failed request tells the manager: the server's reason, or that
  /// the network failed ([requestFailureOf]).
  Exception _failure(Object error, String request) {
    _logger.error('AppsStatusRemoteDataSource: $request failed', error: error);
    if (error is ServerException) return error;
    if (error is NetworkException) return error;
    return requestFailureOf(error);
  }
}
