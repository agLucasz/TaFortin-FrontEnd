import 'package:flutter_test/flutter_test.dart';
import 'package:tafortin/core/utils/search_text.dart';

void main() {
  test('ignora maiúsculas e acentos', () {
    expect(SearchText.matches('Elevação Lateral', 'elevacao'), isTrue);
    expect(SearchText.matches('Supino reto', 'SUPINO'), isTrue);
  });

  test('exige todas as palavras, em qualquer ordem', () {
    expect(SearchText.matches('Rosca direta com barra', 'barra rosca'), isTrue);
    expect(SearchText.matches('Rosca direta com barra', 'rosca halter'), isFalse);
  });

  test('busca vazia encontra tudo', () {
    expect(SearchText.matches('Agachamento', '   '), isTrue);
  });
}
