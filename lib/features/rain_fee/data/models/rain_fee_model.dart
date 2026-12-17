import 'package:delivery_manager/features/rain_fee/domain/entities/rain_fee.dart';

/// The rain page as every answer of `/manager/rain-fee`,
/// `/manager/rain-fee-levels` and `/manager/rain-override` carries it
/// (RainFeeController::page). Its amounts of rain are PHP's floats: 0.5, or 2
/// for a whole one.
RainFee rainFeeFromJson(Map<String, dynamic> json) {
  final override = json['override'] as Map<String, dynamic>?;
  return RainFee(
    enabled: json['enabled'] as bool? ?? false,
    levels: [
      for (final level
          in (json['levels'] as List? ?? []).cast<Map<String, dynamic>>())
        RainFeeLevel(
          minMmPerHour: _number(level['min_mm_per_hour']) ?? 0,
          extraFee: (level['extra_fee'] as num?)?.toInt() ?? 0,
        ),
    ],
    forced: override == null
        ? null
        : RainOverride(
            mmPerHour: _number(override['mm_per_hour']) ?? 0,
            endsAt: DateTime.parse(override['ends_at'] as String),
            by: override['by'] as String?,
          ),
    now: [
      for (final zone
          in (json['now'] as List? ?? []).cast<Map<String, dynamic>>())
        RainZoneNow(
          zoneId: (zone['zone_id'] as num?)?.toInt() ?? 0,
          zoneName: zone['zone_name'] as String? ?? '',
          mm: _number(zone['mm']),
          extra: (zone['extra'] as num?)?.toInt() ?? 0,
        ),
    ],
  );
}

/// What the server is sent: every level, which it keeps in place of the ones
/// it had.
Map<String, dynamic> rainFeeLevelsBody(List<RainFeeLevel> levels) => {
  'levels': [
    for (final level in levels)
      {'min_mm_per_hour': level.minMmPerHour, 'extra_fee': level.extraFee},
  ],
};

double? _number(Object? value) => value == null ? null : double.tryParse('$value');
