import 'package:delivery_manager/features/delivery_fee_sessions/domain/entities/delivery_fee_session.dart';
import 'package:equatable/equatable.dart';

abstract class DeliveryFeeSessionsEvent extends Equatable {
  const DeliveryFeeSessionsEvent();

  @override
  List<Object?> get props => [];
}

/// Reads the week (again).
class LoadDeliveryFeeSessionsEvent extends DeliveryFeeSessionsEvent {
  const LoadDeliveryFeeSessionsEvent();
}

/// The week the manager wrote, sent whole.
class SaveDeliveryFeeSessionsEvent extends DeliveryFeeSessionsEvent {
  final List<DeliveryFeeSession> week;

  const SaveDeliveryFeeSessionsEvent(this.week);

  @override
  List<Object?> get props => [week];
}

/// The page said why a save failed.
class ClearDeliveryFeeSessionFailureEvent extends DeliveryFeeSessionsEvent {
  const ClearDeliveryFeeSessionFailureEvent();
}
