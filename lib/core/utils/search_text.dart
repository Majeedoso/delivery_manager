/// The letters written more than one way, under the plain one.
const _forms = {
  'a': 'àâäáãå',
  'c': 'ç',
  'e': 'éèêë',
  'i': 'îïíì',
  'o': 'ôöóòõ',
  'u': 'ûüùú',
  'y': 'ÿý',
  'n': 'ñ',
  'oe': 'œ',
  'ae': 'æ',
  'ا': 'أإآٱ',
  'ي': 'ىئ',
  'و': 'ؤ',
  'ه': 'ة',
  // The Arabic vowel signs, and the line that stretches a word
  '': '\u064B-\u0652\u0670\u0640',
};

/// [text] as a search compares it: without capitals, accents nor the forms an
/// Arabic letter takes ("epices" finds "Épices", "الاحشاء" finds "الأحشاء").
String searchText(String text) => _forms.entries.fold(
  text.trim().toLowerCase(),
  (plain, form) => plain.replaceAll(RegExp('[${form.value}]'), form.key),
);
