import 'package:delivery_manager/core/utils/week.dart';
import 'package:equatable/equatable.dart';

/// A slot of the delivery fee by hour (the owner's ask, 2026-12-16): on its
/// [day], from [startTime] to [endTime] on the local clock, each metre of road
/// costs [pricePerMeter] instead of the price per metre of the Delivery
/// settings, while it [isActive]. The fixed fee, the minimum and the maximum
/// stay the settings'.
class DeliveryFeeSession extends Equatable {
  /// As the server names it: "friday".
  final String day;

  /// "22:00", "06:00": an end before the start runs into the next day, the
  /// same hour for both is the whole day.
  final String startTime;
  final String endTime;
  final double pricePerMeter;

  /// Switched off, a slot is kept for later and may overlap another.
  final bool isActive;

  const DeliveryFeeSession({
    required this.day,
    required this.startTime,
    required this.endTime,
    required this.pricePerMeter,
    this.isActive = true,
  });

  bool get allDay => startTime == endTime;

  bool get runsPastMidnight => endTime.compareTo(startTime) < 0;

  /// The price as the manager typed it: "0.05", "1".
  String get priceText => pricePerMeter == pricePerMeter.truncate()
      ? '${pricePerMeter.truncate()}'
      : '$pricePerMeter';

  DeliveryFeeSession copyWith({
    String? startTime,
    String? endTime,
    double? pricePerMeter,
    bool? isActive,
  }) => DeliveryFeeSession(
    day: day,
    startTime: startTime ?? this.startTime,
    endTime: endTime ?? this.endTime,
    pricePerMeter: pricePerMeter ?? this.pricePerMeter,
    isActive: isActive ?? this.isActive,
  );

  static const _week = 7 * 1440;

  /// Its minutes in the week (Sunday 00:00 is 0): where it starts and how
  /// long it lasts, past midnight into the next day, a whole day for the same
  /// hour twice. As the server counts (DeliveryFeeSession::interval).
  (int, int) get _interval {
    final start = _minutes(startTime);
    final length = (_minutes(endTime) - start) % 1440;
    return (
      weekDayNames.indexOf(day) * 1440 + start,
      length == 0 ? 1440 : length,
    );
  }

  static int _minutes(String clock) {
    final parts = clock.split(':');
    return (int.tryParse(parts.first) ?? 0) * 60 +
        (int.tryParse(parts.last) ?? 0);
  }

  /// Whether a moment falls in both: Saturday 23:00–02:00 meets Sunday
  /// 01:00, one that ends at 12:00 does not meet one that starts then.
  bool overlaps(DeliveryFeeSession other) {
    final (start, length) = _interval;
    final (otherStart, otherLength) = other._interval;
    return (otherStart - start) % _week < length ||
        (start - otherStart) % _week < otherLength;
  }

  /// The first of [others] switched on that this slot would overlap.
  DeliveryFeeSession? firstOverlapIn(Iterable<DeliveryFeeSession> others) =>
      others.where((other) => other.isActive && overlaps(other)).firstOrNull;

  /// The week's order: by day from Sunday, then by start (and the rest, so
  /// that a week sorted twice reads the same).
  static int inWeekOrder(DeliveryFeeSession a, DeliveryFeeSession b) {
    final byDay = weekDayNames.indexOf(a.day) - weekDayNames.indexOf(b.day);
    if (byDay != 0) return byDay;
    final byStart = a.startTime.compareTo(b.startTime);
    if (byStart != 0) return byStart;
    final byEnd = a.endTime.compareTo(b.endTime);
    if (byEnd != 0) return byEnd;
    final byPrice = a.pricePerMeter.compareTo(b.pricePerMeter);
    if (byPrice != 0) return byPrice;
    return a.isActive == b.isActive ? 0 : (a.isActive ? -1 : 1);
  }

  @override
  List<Object?> get props => [day, startTime, endTime, pricePerMeter, isActive];
}
