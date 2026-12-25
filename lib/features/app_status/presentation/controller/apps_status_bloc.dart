import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/app_status/domain/usecases/apps_status_usecases.dart';
import 'package:delivery_manager/features/app_status/presentation/controller/apps_status_event.dart';
import 'package:delivery_manager/features/app_status/presentation/controller/apps_status_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The apps' status (the owner's ask, 2026-12-25): each app Online, Offline
/// or Preview, and the note of the Offline screen. A save answers the page as
/// it then stands.
class AppsStatusBloc extends Bloc<AppsStatusEvent, AppsStatusState> {
  final GetAppsStatusUseCase getAppsStatus;
  final SaveAppsStatusUseCase saveAppsStatus;

  AppsStatusBloc({required this.getAppsStatus, required this.saveAppsStatus})
    : super(const AppsStatusState()) {
    on<LoadAppsStatusEvent>(_onLoad);
    on<SaveAppsStatusEvent>(_onSave);
    on<ClearAppsStatusOutcomeEvent>(
      (event, emit) => emit(state.copyWith(saved: false, clearSaveFailure: true)),
    );
  }

  Future<void> _onLoad(
    LoadAppsStatusEvent event,
    Emitter<AppsStatusState> emit,
  ) async {
    emit(
      state.copyWith(status: AppsStatusLoad.loading, clearErrorMessage: true),
    );
    final result = await getAppsStatus(const NoParameters());
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AppsStatusLoad.error,
          errorMessage: failure.message,
        ),
      ),
      (appsStatus) => emit(
        state.copyWith(status: AppsStatusLoad.loaded, appsStatus: appsStatus),
      ),
    );
  }

  /// One save at a time: another asked while one is sent is ignored.
  Future<void> _onSave(
    SaveAppsStatusEvent event,
    Emitter<AppsStatusState> emit,
  ) async {
    if (state.saving) return;
    emit(state.copyWith(saving: true, saved: false, clearSaveFailure: true));
    final result = await saveAppsStatus(
      SaveAppsStatusParameters(apps: event.apps, note: event.note),
    );
    result.fold(
      (failure) =>
          emit(state.copyWith(saving: false, saveFailure: failure.message)),
      (appsStatus) => emit(
        state.copyWith(saving: false, saved: true, appsStatus: appsStatus),
      ),
    );
  }
}
