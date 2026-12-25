import 'package:delivery_manager/features/app_status/domain/entities/apps_status.dart';
import 'package:equatable/equatable.dart';

enum AppsStatusLoad { loading, loaded, error }

class AppsStatusState extends Equatable {
  final AppsStatusLoad status;

  /// The page as the server keeps it; null until read.
  final AppsStatus? appsStatus;

  /// Why the page could not be read.
  final String? errorMessage;

  /// A save is being sent.
  final bool saving;

  /// The save went through, which the page confirms once.
  final bool saved;

  /// Why the save failed: the manager's choices stay, and the page says it
  /// once.
  final String? saveFailure;

  const AppsStatusState({
    this.status = AppsStatusLoad.loading,
    this.appsStatus,
    this.errorMessage,
    this.saving = false,
    this.saved = false,
    this.saveFailure,
  });

  AppsStatusState copyWith({
    AppsStatusLoad? status,
    AppsStatus? appsStatus,
    String? errorMessage,
    bool clearErrorMessage = false,
    bool? saving,
    bool? saved,
    String? saveFailure,
    bool clearSaveFailure = false,
  }) => AppsStatusState(
    status: status ?? this.status,
    appsStatus: appsStatus ?? this.appsStatus,
    errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
    saving: saving ?? this.saving,
    saved: saved ?? this.saved,
    saveFailure: clearSaveFailure ? null : saveFailure ?? this.saveFailure,
  );

  @override
  List<Object?> get props => [
    status,
    appsStatus,
    errorMessage,
    saving,
    saved,
    saveFailure,
  ];
}
