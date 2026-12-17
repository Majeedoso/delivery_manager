import 'package:delivery_manager/features/rain_fee/domain/entities/rain_fee.dart';
import 'package:equatable/equatable.dart';

abstract class RainFeeEvent extends Equatable {
  const RainFeeEvent();

  @override
  List<Object?> get props => [];
}

/// Reads the page (again).
class LoadRainFeeEvent extends RainFeeEvent {
  const LoadRainFeeEvent();
}

/// The levels the manager wrote, sent whole.
class SaveRainFeeLevelsEvent extends RainFeeEvent {
  final List<RainFeeLevel> levels;

  const SaveRainFeeLevelsEvent(this.levels);

  @override
  List<Object?> get props => [levels];
}

/// So much rain (0: none) in every zone for [hours], over the forecast.
class ForceRainEvent extends RainFeeEvent {
  final double mmPerHour;
  final int hours;

  const ForceRainEvent({required this.mmPerHour, required this.hours});

  @override
  List<Object?> get props => [mmPerHour, hours];
}

/// The override ended now: the forecast decides again.
class StopRainEvent extends RainFeeEvent {
  const StopRainEvent();
}

/// The page said what came of a change.
class ClearRainFeeOutcomeEvent extends RainFeeEvent {
  const ClearRainFeeOutcomeEvent();
}
