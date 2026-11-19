/// Converte os trechos de HTML simples que vêm da API (ex.: descrições de
/// exercícios importadas do wger) em texto puro.
abstract final class HtmlText {
  static final _lineBreaks = RegExp(r'<\s*(br|/p|/li|/h\d|/div)\s*/?>', caseSensitive: false);
  static final _listItems = RegExp(r'<\s*li[^>]*>', caseSensitive: false);
  static final _tags = RegExp(r'<[^>]*>');
  static final _extraBlankLines = RegExp(r'\n{3,}');

  static const _entities = {
    '&nbsp;': ' ',
    '&quot;': '"',
    '&#39;': "'",
    '&apos;': "'",
    '&lt;': '<',
    '&gt;': '>',
    // Por último, para não gerar novas entidades ao decodificar.
    '&amp;': '&',
  };

  static String toPlainText(String html) {
    var text = html
        .replaceAll(_lineBreaks, '\n')
        .replaceAll(_listItems, '• ')
        .replaceAll(_tags, '');

    for (final entry in _entities.entries) {
      text = text.replaceAll(entry.key, entry.value);
    }

    return text
        .split('\n')
        .map((line) => line.trim())
        .join('\n')
        .replaceAll(_extraBlankLines, '\n\n')
        .trim();
  }
}
