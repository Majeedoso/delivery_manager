import 'package:delivery_manager/features/commissions/domain/entities/commission.dart';

/// The server's names for a party's rates.
extension CommissionPartyJson on CommissionParty {
  /// Its own rate, as listed and as a change sends it.
  String get rateKey => switch (this) {
    CommissionParty.restaurants => 'system_manager_order_percentage',
    CommissionParty.drivers => 'system_manager_delivery_fee_percentage',
    CommissionParty.driverWeights => 'max_weight_kg',
  };

  /// The rate charged: its own, or the global one.
  String get effectiveKey => switch (this) {
    CommissionParty.restaurants => 'effective_order_percentage',
    CommissionParty.drivers => 'effective_delivery_fee_percentage',
    CommissionParty.driverWeights => 'effective_max_weight_kg',
  };

  String get globalKey => switch (this) {
    CommissionParty.restaurants => 'global_order_percentage',
    CommissionParty.drivers => 'global_delivery_fee_percentage',
    CommissionParty.driverWeights => 'global_max_weight_kg',
  };
}

/// Reads a rate as the server may send it: a number, or MySQL's decimal as a
/// string ("10.00").
double? _rate(Object? value) =>
    value == null ? null : double.tryParse('$value');

/// A commission as `/manager/restaurant-commissions` or
/// `/manager/driver-commissions` sends it.
class CommissionModel extends Commission {
  const CommissionModel({
    required super.id,
    required super.name,
    super.isStore,
    super.ownPercentage,
    required super.percentage,
  });

  factory CommissionModel.fromJson(
    Map<String, dynamic> json,
    CommissionParty party,
  ) => CommissionModel(
    id: json['id'] as int,
    name: json['name'] as String? ?? '',
    isStore: json['store_type'] == 'store',
    ownPercentage: _rate(json[party.rateKey]),
    percentage: _rate(json[party.effectiveKey]) ?? 0,
  );
}

/// A page of commissions by name, with the global rate.
class CommissionsPageModel extends CommissionsPage {
  const CommissionsPageModel({
    required super.items,
    required super.globalPercentage,
    required super.currentPage,
    required super.lastPage,
  });

  factory CommissionsPageModel.fromJson(
    Map<String, dynamic> json,
    CommissionParty party,
  ) {
    final pagination = json['pagination'] as Map<String, dynamic>? ?? const {};
    return CommissionsPageModel(
      items: (json['data'] as List? ?? const [])
          .cast<Map<String, dynamic>>()
          .map((item) => CommissionModel.fromJson(item, party))
          .toList(),
      globalPercentage: _rate(json[party.globalKey]) ?? 0,
      currentPage: pagination['current_page'] as int? ?? 1,
      lastPage: pagination['last_page'] as int? ?? 1,
    );
  }
}
