import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';

/// Each call answers the page as it then stands.
abstract class BaseAppsStatusRepository {
  Future<Either<Failure, AppsStatus>> getAppsStatus();

  Future<Either<Failure, AppsStatus>> saveAppsStatus(
    Map<ManagedApp, AppStatus> apps,
    String? note,
  );
}
