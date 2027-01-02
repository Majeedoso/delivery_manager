/// Each unit of a package, in the letters it is printed in: how the catalog
/// writes it, and its grams (a liter weighs a kilogram).
const _units = {
  'g': ('g', 1),
  'gr': ('g', 1),
  'grs': ('g', 1),
  'gram': ('g', 1),
  'grams': ('g', 1),
  'gramme': ('g', 1),
  'grammes': ('g', 1),
  'kg': ('kg', 1000),
  'kilo': ('kg', 1000),
  'kilos': ('kg', 1000),
  'ml': ('ml', 1),
  'cl': ('cl', 10),
  'dl': ('dl', 100),
  'l': ('L', 1000),
  'litre': ('L', 1000),
  'litres': ('L', 1000),
  'liter': ('L', 1000),
  'liters': ('L', 1000),
  'غ': ('g', 1),
  'غرام': ('g', 1),
  'كغ': ('kg', 1000),
  'كلغ': ('kg', 1000),
  'مل': ('ml', 1),
  'ل': ('L', 1000),
  'لتر': ('L', 1000),
};

final _size = RegExp(
  // Not the end of a longer number, nor of "3-6 kg", the babies of a nappy
  r'(?<![\d.,])(?<!\d[-/])'
  r'(?:(\d{1,3})\s*[x×*]\s*)?(\d{1,5}(?:[.,]\d{1,3})?)\s*'
  '(${(_units.keys.toList()..sort((a, b) => b.length - a.length)).join('|')})'
  // The whole word: neither "5 grains" nor "2 L'Oréal"
  "(?!(?![x×*]\\s*\\d)\\p{L}|['’])"
  r'(?:\s*[x×*]\s*(\d{1,3})(?![\d.,]))?',
  caseSensitive: false,
  unicode: true,
);

/// The first size in the text, as the catalog writes it ("6 x 33 cl"), and
/// what it weighs; null without one. The server's script has the same rule
/// (prepare_catalog_import.py): change them together.
({String text, int grams})? readSize(String text) {
  for (final found in _size.allMatches(text)) {
    final packs = int.parse(found[1] ?? found[4] ?? '1');
    final number = double.parse(found[2]!.replaceAll(',', '.'));
    final (unit, weight) = _units[found[3]!.toLowerCase()]!;
    final grams = (number * weight * packs).round();
    // The most a product may weigh, as the server says
    if (grams < 1 || grams > 100000) continue;
    final written = '$number'
        .replaceFirst(RegExp(r'\.0$'), '')
        .replaceAll('.', ',');
    return (
      text: '${packs > 1 ? '$packs x ' : ''}$written $unit',
      grams: grams,
    );
  }
  return null;
}

/// A size typed, written as the others when it is nothing but a size.
String writeSize(String typed) {
  final text = typed.trim();
  final size = readSize(text);
  return size != null && _size.matchAsPrefix(text)?.end == text.length
      ? size.text
      : text;
}
