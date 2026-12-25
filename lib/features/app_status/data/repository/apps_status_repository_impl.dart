import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/exceptions.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/features/app_status/data/datasource/apps_status_remote_data_source.dart';
import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:delivery_manager/features/app_status/domain/repository/base_apps_status_repository.dart';

class AppsStatusRepositoryImpl implements BaseAppsStatusRepository {
  final BaseAppsStatusRemoteDataSource remoteDataSource;

  AppsStatusRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, AppsStatus>> getAppsStatus() =>
      _guard(remoteDataSource.getAppsStatus);

  @override
  Future<Either<Failure, AppsStatus>> saveAppsStatus(
    Map<ManagedApp, AppStatus> apps,
    String? note,
  ) => _guard(() => remoteDataSource.saveAppsStatus(apps, note));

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
