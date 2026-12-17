import 'package:equatable/equatable.dart';

/// A level of the delivery fee in the rain (the owner's ask, 2026-12-17):
/// from [minMmPerHour] of rain in the hour, a delivery costs [extraFee] DZD
/// more. The highest level the rain reaches applies; below the lowest,
/// nothing.
class RainFeeLevel extends Equatable {
  final double minMmPerHour;
  final int extraFee;

  const RainFeeLevel({required this.minMmPerHour, required this.extraFee});

  /// The rain as the manager typed it: "0.5", "2".
  String get mmText => _numberText(minMmPerHour);

  /// By amount of rain, as the server answers them.
  static int byRain(RainFeeLevel a, RainFeeLevel b) =>
      a.minMmPerHour.compareTo(b.minMmPerHour);

  @override
  List<Object?> get props => [minMmPerHour, extraFee];
}

/// The manager's word over met.no's forecast: [mmPerHour] of rain in the
/// hour (0: no rain) in every delivery zone until [endsAt], set by [by] (null
/// once that account is gone).
class RainOverride extends Equatable {
  final double mmPerHour;
  final DateTime endsAt;
  final String? by;

  const RainOverride({
    required this.mmPerHour,
    required this.endsAt,
    this.by,
  });

  bool get noRain => mmPerHour == 0;

  String get mmText => _numberText(mmPerHour);

  @override
  List<Object?> get props => [mmPerHour, endsAt, by];
}

/// A delivery zone switched on, now: met.no's rain this hour at its centre
/// ([mm], null when it gave none) and what a delivery there pays for the rain
/// now ([extra]: the override's level while one is in force). Worked out
/// while rain prices are switched off too, for the manager to see first.
class RainZoneNow extends Equatable {
  final int zoneId;
  final String zoneName;
  final double? mm;
  final int extra;

  const RainZoneNow({
    required this.zoneId,
    required this.zoneName,
    required this.mm,
    required this.extra,
  });

  String? get mmText => mm == null ? null : _numberText(mm!);

  @override
  List<Object?> get props => [zoneId, zoneName, mm, extra];
}

/// The rain page: the switch (a Delivery setting), the levels by amount of
/// rain, the override in force ([forced]) and each zone switched on now.
class RainFee extends Equatable {
  final bool enabled;
  final List<RainFeeLevel> levels;
  final RainOverride? forced;
  final List<RainZoneNow> now;

  const RainFee({
    required this.enabled,
    required this.levels,
    this.forced,
    required this.now,
  });

  @override
  List<Object?> get props => [enabled, levels, forced, now];
}

String _numberText(double value) =>
    value == value.truncate() ? '${value.truncate()}' : '$value';
