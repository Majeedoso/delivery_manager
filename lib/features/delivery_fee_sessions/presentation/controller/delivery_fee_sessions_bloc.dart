import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/domain/entities/delivery_fee_session.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/domain/usecases/delivery_fee_sessions_usecases.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/controller/delivery_fee_sessions_event.dart';
import 'package:delivery_manager/features/delivery_fee_sessions/presentation/controller/delivery_fee_sessions_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The delivery fee by hour (the owner's ask, 2026-12-16): the week of slots,
/// each with its own price per metre, read and saved whole.
class DeliveryFeeSessionsBloc
    extends Bloc<DeliveryFeeSessionsEvent, DeliveryFeeSessionsState> {
  final GetDeliveryFeeSessionsUseCase getSessions;
  final SaveDeliveryFeeSessionsUseCase saveSessions;

  DeliveryFeeSessionsBloc({
    required this.getSessions,
    required this.saveSessions,
  }) : super(const DeliveryFeeSessionsState()) {
    on<LoadDeliveryFeeSessionsEvent>(_onLoad);
    on<SaveDeliveryFeeSessionsEvent>(_onSave);
    on<ClearDeliveryFeeSessionFailureEvent>(
      (event, emit) => emit(state.copyWith(clearActionFailure: true)),
    );
  }

  Future<void> _onLoad(
    LoadDeliveryFeeSessionsEvent event,
    Emitter<DeliveryFeeSessionsState> emit,
  ) async {
    emit(
      state.copyWith(
        status: DeliveryFeeSessionsStatus.loading,
        clearErrorMessage: true,
      ),
    );
    final result = await getSessions(const NoParameters());
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: DeliveryFeeSessionsStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (sessions) => emit(
        state.copyWith(
          status: DeliveryFeeSessionsStatus.loaded,
          sessions: _inWeekOrder(sessions),
        ),
      ),
    );
  }

  Future<void> _onSave(
    SaveDeliveryFeeSessionsEvent event,
    Emitter<DeliveryFeeSessionsState> emit,
  ) async {
    if (state.saving) return;
    emit(state.copyWith(saving: true, clearActionFailure: true));
    final result = await saveSessions(event.week);
    result.fold(
      (failure) =>
          emit(state.copyWith(saving: false, actionFailure: failure.message)),
      (sessions) =>
          emit(state.copyWith(saving: false, sessions: _inWeekOrder(sessions))),
    );
  }

  static List<DeliveryFeeSession> _inWeekOrder(
    List<DeliveryFeeSession> sessions,
  ) => [...sessions]..sort(DeliveryFeeSession.inWeekOrder);
}
