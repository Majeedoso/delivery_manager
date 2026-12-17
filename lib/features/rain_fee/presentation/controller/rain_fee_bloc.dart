import 'package:dartz/dartz.dart';
import 'package:delivery_manager/core/error/failure.dart';
import 'package:delivery_manager/core/usecase/base_usecase.dart';
import 'package:delivery_manager/features/rain_fee/domain/entities/rain_fee.dart';
import 'package:delivery_manager/features/rain_fee/domain/usecases/rain_fee_usecases.dart';
import 'package:delivery_manager/features/rain_fee/presentation/controller/rain_fee_event.dart';
import 'package:delivery_manager/features/rain_fee/presentation/controller/rain_fee_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The delivery fee in the rain (the owner's ask, 2026-12-17): the levels,
/// the override of the forecast and each zone now. Every change answers the
/// page as it then stands.
class RainFeeBloc extends Bloc<RainFeeEvent, RainFeeState> {
  final GetRainFeeUseCase getRainFee;
  final SaveRainFeeLevelsUseCase saveLevels;
  final ForceRainUseCase forceRain;
  final StopRainUseCase stopRain;

  RainFeeBloc({
    required this.getRainFee,
    required this.saveLevels,
    required this.forceRain,
    required this.stopRain,
  }) : super(const RainFeeState()) {
    on<LoadRainFeeEvent>(_onLoad);
    on<SaveRainFeeLevelsEvent>(
      (event, emit) =>
          _change(RainFeeAction.saveLevels, () => saveLevels(event.levels), emit),
    );
    on<ForceRainEvent>(
      (event, emit) => _change(
        RainFeeAction.force,
        () => forceRain(
          ForceRainParameters(mmPerHour: event.mmPerHour, hours: event.hours),
        ),
        emit,
      ),
    );
    on<StopRainEvent>(
      (event, emit) => _change(
        RainFeeAction.stop,
        () => stopRain(const NoParameters()),
        emit,
      ),
    );
    on<ClearRainFeeOutcomeEvent>(
      (event, emit) =>
          emit(state.copyWith(clearDone: true, clearActionFailure: true)),
    );
  }

  Future<void> _onLoad(
    LoadRainFeeEvent event,
    Emitter<RainFeeState> emit,
  ) async {
    emit(
      state.copyWith(status: RainFeeStatus.loading, clearErrorMessage: true),
    );
    final result = await getRainFee(const NoParameters());
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: RainFeeStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (rainFee) => emit(
        state.copyWith(status: RainFeeStatus.loaded, rainFee: rainFee),
      ),
    );
  }

  /// One change at a time: another asked while one is sent is ignored.
  Future<void> _change(
    RainFeeAction action,
    Future<Either<Failure, RainFee>> Function() send,
    Emitter<RainFeeState> emit,
  ) async {
    if (state.busy != null) return;
    emit(
      state.copyWith(busy: action, clearDone: true, clearActionFailure: true),
    );
    final result = await send();
    result.fold(
      (failure) => emit(
        state.copyWith(clearBusy: true, actionFailure: failure.message),
      ),
      (rainFee) =>
          emit(state.copyWith(clearBusy: true, rainFee: rainFee, done: action)),
    );
  }
}
