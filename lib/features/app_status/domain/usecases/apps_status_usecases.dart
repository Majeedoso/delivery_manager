import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:delivery_manager/features/app_status/domain/repository/base_apps_status_repository.dart';
import 'package:equatable/equatable.dart';

/// The page: each app's status, the note and the orders in progress.
class GetAppsStatusUseCase extends BaseUseCase<AppsStatus, NoParameters> {
  final BaseAppsStatusRepository repository;

  GetAppsStatusUseCase(this.repository);

  @override
  Future<Either<Failure, AppsStatus>> call(NoParameters parameters) =>
      repository.getAppsStatus();
}

/// The five apps and the note, saved together.
class SaveAppsStatusParameters extends Equatable {
  final Map<ManagedApp, AppStatus> apps;
  final String? note;

  const SaveAppsStatusParameters({required this.apps, this.note});

  @override
  List<Object?> get props => [apps, note];
}

class SaveAppsStatusUseCase
    extends BaseUseCase<AppsStatus, SaveAppsStatusParameters> {
  final BaseAppsStatusRepository repository;

  SaveAppsStatusUseCase(this.repository);

  @override
  Future<Either<Failure, AppsStatus>> call(
    SaveAppsStatusParameters parameters,
  ) => repository.saveAppsStatus(parameters.apps, parameters.note);
}
