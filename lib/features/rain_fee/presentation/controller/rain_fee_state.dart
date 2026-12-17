import 'package:delivery_manager/features/rain_fee/domain/entities/rain_fee.dart';
import 'package:equatable/equatable.dart';

enum RainFeeStatus { loading, loaded, error }

/// What the manager may change on the page, one at a time.
enum RainFeeAction { saveLevels, force, stop }

class RainFeeState extends Equatable {
  final RainFeeStatus status;

  /// The page as the server keeps it; null until read.
  final RainFee? rainFee;

  /// Why the page could not be read.
  final String? errorMessage;

  /// The change being sent.
  final RainFeeAction? busy;

  /// The change that went through, which the page confirms once.
  final RainFeeAction? done;

  /// Why a change failed: the manager's levels stay, and the page says it
  /// once.
  final String? actionFailure;

  const RainFeeState({
    this.status = RainFeeStatus.loading,
    this.rainFee,
    this.errorMessage,
    this.busy,
    this.done,
    this.actionFailure,
  });

  RainFeeState copyWith({
    RainFeeStatus? status,
    RainFee? rainFee,
    String? errorMessage,
    bool clearErrorMessage = false,
    RainFeeAction? busy,
    bool clearBusy = false,
    RainFeeAction? done,
    bool clearDone = false,
    String? actionFailure,
    bool clearActionFailure = false,
  }) => RainFeeState(
    status: status ?? this.status,
    rainFee: rainFee ?? this.rainFee,
    errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
    busy: clearBusy ? null : busy ?? this.busy,
    done: clearDone ? null : done ?? this.done,
    actionFailure: clearActionFailure
        ? null
        : actionFailure ?? this.actionFailure,
  );

  @override
  List<Object?> get props => [
    status,
    rainFee,
    errorMessage,
    busy,
    done,
    actionFailure,
  ];
}
