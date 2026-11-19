import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tafortin/core/utils/masks.dart';

TextEditingValue _type(TextInputFormatter formatter, String oldText, String newText) {
  return formatter.formatEditUpdate(
    TextEditingValue(text: oldText),
    TextEditingValue(text: newText),
  );
}

void main() {
  test('aplica a máscara só até onde há dígitos', () {
    expect(Masks.apply('5299', Masks.cpf), '529.9');
    expect(Masks.apply('52998224725', Masks.cpf), '529.982.247-25');
    expect(Masks.apply('', Masks.cpf), '');
  });

  test('telefone fixo com 10 dígitos e celular com 11', () {
    expect(Masks.phone('1134567890'), '(11) 3456-7890');
    expect(Masks.phone('11987654321'), '(11) 98765-4321');
  });

  test('o campo aceita só dígitos e respeita o tamanho da máscara', () {
    final formatter = MaskedInputFormatter(Masks.zipCode);

    expect(_type(formatter, '', '01310a100').text, '01310-100');
    expect(_type(formatter, '01310-100', '01310-1009').text, '01310-100');
  });

  test('apagar um separador apaga o dígito antes dele', () {
    final formatter = MaskedInputFormatter(Masks.cpf);

    expect(_type(formatter, '529.982', '529982').text, '529.98');
  });
}
