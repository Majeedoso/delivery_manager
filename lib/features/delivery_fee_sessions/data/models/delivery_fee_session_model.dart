import 'package:delivery_manager/features/delivery_fee_sessions/domain/entities/delivery_fee_session.dart';

/// A slot as `/manager/delivery-fee-sessions` sends it. Its price is PHP's
/// float: 0.05, or 1 for a whole one. Read as the plain entity, so that a
/// slot read compares equal to the same slot written on the page.
DeliveryFeeSession deliveryFeeSessionFromJson(Map<String, dynamic> json) =>
    DeliveryFeeSession(
      day: json['day'] as String? ?? '',
      startTime: json['start_time'] as String? ?? '',
      endTime: json['end_time'] as String? ?? '',
      pricePerMeter: double.tryParse('${json['price_per_meter'] ?? ''}') ?? 0,
      isActive: json['is_active'] as bool? ?? true,
    );

/// What the server is sent: the whole week, which it keeps in place of the
/// one it had.
Map<String, dynamic> deliveryFeeWeekBody(List<DeliveryFeeSession> week) => {
  'sessions': [
    for (final slot in week)
      {
        'day': slot.day,
        'start_time': slot.startTime,
        'end_time': slot.endTime,
        'price_per_meter': slot.pricePerMeter,
        'is_active': slot.isActive,
      },
  ],
};
