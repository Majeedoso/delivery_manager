import 'dart:math';

/// A new id no other phone makes (a version 4 UUID): what is sent under it can
/// be sent again without being written twice.
String newUuid() {
  final random = Random.secure();
  final bytes = [for (var i = 0; i < 16; i++) random.nextInt(256)];
  bytes[6] = bytes[6] & 0x0f | 0x40;
  bytes[8] = bytes[8] & 0x3f | 0x80;
  return [
    for (final (place, byte) in bytes.indexed)
      '${const {4, 6, 8, 10}.contains(place) ? '-' : ''}'
          '${byte.toRadixString(16).padLeft(2, '0')}',
  ].join();
}
