import 'package:equatable/equatable.dart';

/// Who pays the platform a commission the manager may agree on (the owner's
/// ask, 2026-12-06): a restaurant on its dishes (the global rate is
/// system_manager_order_percentage), a driver on each delivery fee
/// (system_manager_delivery_fee_percentage).
///
/// [driverWeights] is the most each driver carries in one order (the owner's
/// ask, 2026-12-31), general or agreed with them just the same: its numbers
/// are whole kilograms, not percentages.
enum CommissionParty { restaurants, drivers, driverWeights }

/// A restaurant's or a driver's commission. Its own rate is agreed with the
/// manager; without one it pays the global rate (Platform settings → Commissions). 0 is
/// a rate: no commission at all.
class Commission extends Equatable {
  /// The restaurant's id, or the driver's user id.
  final int id;
  final String name;

  /// Whether the restaurant is a shop.
  final bool isStore;

  /// The rate agreed with them; null when they pay the global one.
  final double? ownPercentage;

  /// The rate their new orders are charged.
  final double percentage;

  const Commission({
    required this.id,
    required this.name,
    this.isStore = false,
    this.ownPercentage,
    required this.percentage,
  });

  @override
  List<Object?> get props => [id, name, isStore, ownPercentage, percentage];
}

/// A page of the restaurants or drivers by name, with the global rate.
class CommissionsPage extends Equatable {
  final List<Commission> items;
  final double globalPercentage;
  final int currentPage;
  final int lastPage;

  const CommissionsPage({
    required this.items,
    required this.globalPercentage,
    required this.currentPage,
    required this.lastPage,
  });

  @override
  List<Object?> get props => [items, globalPercentage, currentPage, lastPage];
}

/// Which page of whose commissions, and the name searched ('' for all).
class CommissionsQuery extends Equatable {
  final CommissionParty party;
  final int page;
  final String search;

  const CommissionsQuery({
    required this.party,
    this.page = 1,
    this.search = '',
  });

  @override
  List<Object?> get props => [party, page, search];
}

/// A rate as the manager sets it: null gives the global one back.
class CommissionChange extends Equatable {
  final CommissionParty party;
  final int id;
  final double? percentage;

  const CommissionChange({
    required this.party,
    required this.id,
    this.percentage,
  });

  @override
  List<Object?> get props => [party, id, percentage];
}

/// A rate as the manager reads it: "10", "12.5".
String percentText(double percentage) => percentage == percentage.truncate()
    ? '${percentage.truncate()}'
    : '$percentage';
