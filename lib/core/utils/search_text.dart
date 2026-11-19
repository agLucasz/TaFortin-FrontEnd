/// Normaliza textos para busca: minúsculas e sem acentos, para que
/// `supino` encontre `Supino` e `rosca` encontre `Rôsca`.
abstract final class SearchText {
  static const _accents = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', //
    'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
    'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', //
    'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', //
    'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', //
    'ç': 'c', 'ñ': 'n',
  };

  static String normalize(String value) {
    final buffer = StringBuffer();
    for (final char in value.toLowerCase().split('')) {
      buffer.write(_accents[char] ?? char);
    }
    return buffer.toString().trim();
  }

  /// `true` quando todas as palavras de [query] aparecem em [text].
  static bool matches(String text, String query) {
    final normalizedText = normalize(text);
    return normalize(query)
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .every(normalizedText.contains);
  }
}
