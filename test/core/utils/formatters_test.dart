import 'package:flutter_test/flutter_test.dart';
import 'package:tafortin/core/utils/formatters.dart';
import 'package:tafortin/core/utils/html_text.dart';

void main() {
  test('Formatters.weight usa vírgula e remove zeros à direita', () {
    expect(Formatters.weight(42.5), '42,5');
    expect(Formatters.weight(20), '20');
    expect(Formatters.weight(0), '0');
    expect(Formatters.weight(100), '100');
    expect(Formatters.weight(12.25), '12,25');
  });

  test('Formatters.clock', () {
    expect(Formatters.clock(const Duration(seconds: 47)), '0:47');
    expect(Formatters.clock(const Duration(minutes: 18, seconds: 42)), '18:42');
    expect(Formatters.clock(const Duration(hours: 1, minutes: 2, seconds: 3)), '1:02:03');
    expect(Formatters.clock(const Duration(seconds: -5)), '0:00');
  });

  test('Formatters.rest', () {
    expect(Formatters.rest(const Duration(seconds: 90)), '90s');
    expect(Formatters.rest(const Duration(minutes: 2)), '2min');
    expect(Formatters.rest(const Duration(seconds: 150)), '2min 30s');
  });

  test('Formatters.integer e calories arredondam com separador de milhar', () {
    expect(Formatters.integer(3010), '3.010');
    expect(Formatters.integer(1234567.6), '1.234.568');
    expect(Formatters.integer(999.4), '999');
    expect(Formatters.integer(-1200), '-1.200');
    expect(Formatters.calories(2450.2), '2.450 kcal');
  });

  test('Formatters.grams e time', () {
    expect(Formatters.grams(150), '150 g');
    expect(Formatters.grams(12.5), '12,5 g');
    expect(Formatters.time(const Duration(hours: 7)), '07:00');
    expect(Formatters.time(const Duration(hours: 19, minutes: 5)), '19:05');
  });

  test('HtmlText.toPlainText', () {
    expect(
      HtmlText.toPlainText('<p>Deite no banco.</p><p>Desça a barra &amp; suba.</p>'),
      'Deite no banco.\nDesça a barra & suba.',
    );
    expect(HtmlText.toPlainText('<ul><li>Um</li><li>Dois</li></ul>'), '• Um\n• Dois');
    expect(HtmlText.toPlainText(''), '');
  });
}
