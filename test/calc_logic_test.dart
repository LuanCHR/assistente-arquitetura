import 'package:arq_assistente/calc_logic.dart';
import 'package:arq_assistente/services/solar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('escala', () {
    test('2 cm no papel em 1:50 = 1 m real', () {
      expect(escalaPapelParaReal(0.02, 50), closeTo(1.0, 1e-9));
    });
    test('5 m reais em 1:100 = 5 cm no papel', () {
      expect(escalaRealParaPapel(5, 100), closeTo(0.05, 1e-9));
    });
  });

  group('unidades', () {
    test('1 ha = 10000 m²', () {
      expect(converterUnidade(1, fatorArea['ha']!, fatorArea['m²']!),
          closeTo(10000, 1e-6));
    });
    test('1 m = 100 cm', () {
      expect(converterUnidade(1, fatorComprimento['m']!, fatorComprimento['cm']!),
          closeTo(100, 1e-9));
    });
    test('parseNum aceita vírgula', () {
      expect(parseNum('1,5'), 1.5);
      expect(parseNum('abc'), isNull);
    });
    test('fmtSig', () {
      expect(fmtSig(12.5), '12,5');
      expect(fmtSig(0.001), '0,001');
      expect(fmtSig(10000), '10000');
    });
  });

  group('área e perímetro', () {
    test('triângulo 3-4-5 tem área 6', () {
      final r = especificacoesArea[1]
          .calcula({'Lado a (m)': 3, 'Lado b (m)': 4, 'Lado c (m)': 5});
      expect(r.first, 'Área: 6,00 m²');
    });
    test('triângulo impossível lança erro', () {
      expect(
        () => especificacoesArea[1]
            .calcula({'Lado a (m)': 1, 'Lado b (m)': 1, 'Lado c (m)': 5}),
        throwsFormatException,
      );
    });
  });

  group('materiais', () {
    test('piso 20 m² com peça 60x60 e 10% de perda = 62 peças', () {
      final r = especificacoesMateriais[0].calcula({
        'Área a revestir (m²)': 20,
        'Peça: comprimento (cm)': 60,
        'Peça: largura (cm)': 60,
        'Perda (%)': 10,
      });
      expect(r, contains('Peças necessárias: 62'));
    });
    test('alvenaria 10 m² com bloco 39x19 e junta 1 = 132 blocos', () {
      final r = especificacoesMateriais[2].calcula({
        'Área da parede (m²)': 10,
        'Bloco: comprimento (cm)': 39,
        'Bloco: altura (cm)': 19,
        'Junta (cm)': 1,
        'Perda (%)': 5,
      });
      expect(r, contains('Blocos necessários: 132'));
    });
    test('tinta 50 m², 2 demãos, 10 m²/L = 10 L', () {
      final r = especificacoesMateriais[1].calcula({
        'Área a pintar (m²)': 50,
        'Demãos': 2,
        'Rendimento (m²/L por demão)': 10,
      });
      expect(r.first, 'Tinta necessária: 10,00 L');
    });
  });

  group('sol', () {
    test('nascer do sol em São Paulo no solstício de dezembro (~116°)', () {
      expect(azimuteNascer(-23.55, DateTime(2026, 12, 21)), closeTo(115.7, 0.6));
    });
    test('pontos cardeais', () {
      expect(pontoCardeal(0), 'N');
      expect(pontoCardeal(90), 'L');
      expect(pontoCardeal(225), 'SO');
      expect(pontoCardeal(350), 'N');
    });
  });
}
