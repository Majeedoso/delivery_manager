import 'package:delivery_manager/features/delivery_fee_sessions/domain/entities/delivery_fee_session.dart';
import 'package:equatable/equatable.dart';

enum DeliveryFeeSessionsStatus { loading, loaded, error }

class DeliveryFeeSessionsState extends Equatable {
  final DeliveryFeeSessionsStatus status;

  /// The week the server keeps, in the week's order.
  final List<DeliveryFeeSession> sessions;

  /// Why the week could not be read.
  final String? errorMessage;

  /// The week being sent.
  final bool saving;

  /// Why a save failed: the manager's changes stay, and the page says it
  /// once.
  final String? actionFailure;

  const DeliveryFeeSessionsState({
    this.status = DeliveryFeeSessionsStatus.loading,
    this.sessions = const [],
    this.errorMessage,
    this.saving = false,
    this.actionFailure,
  });

  DeliveryFeeSessionsState copyWith({
    DeliveryFeeSessionsStatus? status,
    List<DeliveryFeeSession>? sessions,
    String? errorMessage,
    bool clearErrorMessage = false,
    bool? saving,
    String? actionFailure,
    bool clearActionFailure = false,
  }) => DeliveryFeeSessionsState(
    status: status ?? this.status,
    sessions: sessions ?? this.sessions,
    errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
    saving: saving ?? this.saving,
    actionFailure: clearActionFailure
        ? null
        : actionFailure ?? this.actionFailure,
  );

  @override
  List<Object?> get props => [
    status,
    sessions,
    errorMessage,
    saving,
    actionFailure,
  ];
}
