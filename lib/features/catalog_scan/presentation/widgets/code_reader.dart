import 'package:clock/clock.dart';

/// Tells which barcode counts among all the camera reads: one that two
/// pictures in a row agree on, then not again while it stays in sight, nor in
/// the 3 seconds after, unless another one counted meanwhile.
class CodeReader {
  static const _rest = Duration(seconds: 3);

  /// The barcodes of the picture before.
  var _before = <String>{};

  /// Those that counted, with when each was last in sight.
  final _resting = <String, DateTime>{};

  /// The barcode that counts in a picture that shows these [codes], the one to
  /// prefer first; null for none.
  String? read(List<String> codes) {
    final now = clock.now();
    _resting.removeWhere((_, seen) => now.difference(seen) >= _rest);
    for (final code in codes) {
      if (_resting.containsKey(code)) _resting[code] = now;
    }
    final read = codes
        .where((code) => _before.contains(code) && !_resting.containsKey(code))
        .firstOrNull;
    _before = codes.toSet();
    if (read != null) {
      _resting.removeWhere((code, _) => !codes.contains(code));
      _resting[read] = now;
    }
    return read;
  }

  /// The camera is back after a pause: what was in front of it still is.
  void resume() => _resting.updateAll((_, _) => clock.now());
}
