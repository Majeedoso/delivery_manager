/// A barcode as the catalog keeps it, or null when its last digit does not
/// check the others: one misread or mistyped would never be found again.
/// Without its spaces and its extra zeros, a UPC-A in 12 digits, a short UPC-E
/// written in full. Some codes of 8 digits are right as both: one that begins
/// with 0 is a UPC-E, as scanners say. The server has the same rule
/// (CatalogProduct::cleanBarcode): change them together.
String? cleanBarcode(String code) {
  final digits = code.replaceAll(RegExp(r'\s+'), '');
  if (!RegExp(r'^(\d{8}|\d{12,14})$').hasMatch(digits)) return null;

  final whole = digits.length == 8 && '01'.contains(digits[0])
      ? _wholeUpc(digits)
      : '';
  if (_isRight(whole) && (digits[0] == '0' || !_isRight(digits))) return whole;

  return _isRight(digits)
      ? digits.replaceFirst(RegExp(r'^0{1,2}(?=\d{12,13}$)'), '')
      : null;
}

/// A clean code that one shop or one company prints for itself (a scale's
/// label), or that someone invented: the same one names another product next
/// door, so the catalog takes none.
bool isShopCode(String code) => code.length == 8
    ? '02'.contains(code[0])
    : RegExp('^(2|02|04|0{7})').hasMatch(code.padLeft(14, '0').substring(1));

/// Whether the last digit is the one the others give.
bool _isRight(String digits) {
  var sum = 0;
  for (var place = 0; place < digits.length; place++) {
    sum += int.parse(digits[digits.length - 1 - place]) * (place.isOdd ? 3 : 1);
  }
  return digits.isNotEmpty && sum % 10 == 0;
}

/// The UPC-A a UPC-E leaves the zeros out of: its last digit but one says
/// where they were.
String _wholeUpc(String short) {
  final maker = short.substring(1, 6);
  final last = short[6];
  final middle = switch (last) {
    '0' || '1' || '2' =>
      '${maker.substring(0, 2)}${last}0000${maker.substring(2)}',
    '3' => '${maker.substring(0, 3)}00000${maker.substring(3)}',
    '4' => '${maker.substring(0, 4)}00000${maker[4]}',
    _ => '${maker}0000$last',
  };
  return '${short[0]}$middle${short[7]}';
}
