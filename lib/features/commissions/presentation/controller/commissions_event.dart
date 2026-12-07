import 'package:delivery_manager/features/commissions/domain/entities/commission.dart';
import 'package:equatable/equatable.dart';

abstract class CommissionsEvent extends Equatable {
  const CommissionsEvent();

  @override
  List<Object?> get props => [];
}

/// Reads a page of the [party]'s commissions: the first again (a new
/// [search], a refresh) or the next one as the list is scrolled. Without
/// [search] the one on screen stays.
class LoadCommissionsEvent extends CommissionsEvent {
  final CommissionParty party;
  final int page;
  final String? search;

  const LoadCommissionsEvent({
    required this.party,
    this.page = 1,
    this.search,
  });

  @override
  List<Object?> get props => [party, page, search];
}

/// Sets a restaurant's or a driver's own rate, or gives the global one back
/// ([percentage] null).
class SetCommissionEvent extends CommissionsEvent {
  final CommissionParty party;
  final int id;
  final double? percentage;

  const SetCommissionEvent({
    required this.party,
    required this.id,
    this.percentage,
  });

  @override
  List<Object?> get props => [party, id, percentage];
}

/// The page said why an action failed.
class ClearCommissionFailureEvent extends CommissionsEvent {
  const ClearCommissionFailureEvent();
}
