final _arabicMarks = RegExp(r'[\u0610-\u061A\u0640\u064B-\u065F\u0670\u06D6-\u06ED]');
final _alef = RegExp('[أإآٱ]');
final _searchSeparator = RegExp(r'[\s\u060C\u061B\u061F,.;:/!?()\[\]_-]+');

String normalizeRecordSearch(String value) => value.toLowerCase()
    .replaceAll(_arabicMarks, '').replaceAll(_alef, 'ا')
    .replaceAll('ى', 'ي').replaceAll('ی', 'ي').replaceAll('ک', 'ك')
    .replaceAll(_searchSeparator, ' ').trim();

List<String> recordSearchTerms(String query) {
  final normalized = normalizeRecordSearch(query);
  return normalized.isEmpty ? const [] : normalized.split(' ');
}

bool matchesRecordSearch(List<String> terms, Iterable<String?> fields) {
  if (terms.isEmpty) return true;
  final text = normalizeRecordSearch(fields.whereType<String>().join(' '));
  return terms.every(text.contains);
}
