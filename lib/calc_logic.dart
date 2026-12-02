import 'dart:math';

import 'models.dart' show fmt;

/// Lógica pura da calculadora (sem Flutter), para ser fácil de testar.

// Fatores de conversão para a unidade-base (m, m² e m³).
const fatorComprimento = <String, double>{
  'mm': 0.001,
  'cm': 0.01,
  'm': 1.0,
  'km': 1000.0,
  'pol': 0.0254,
  'pé': 0.3048,
};
const fatorArea = <String, double>{
  'mm²': 1e-6,
  'cm²': 1e-4,
  'm²': 1.0,
  'ha': 10000.0,
  'km²': 1e6,
  'pé²': 0.09290304,
};
const fatorVolume = <String, double>{
  'cm³': 1e-6,
  'L': 0.001,
  'm³': 1.0,
  'pé³': 0.028316846592,
};
const categoriasUnidade = <String, Map<String, double>>{
  'Comprimento': fatorComprimento,
  'Área': fatorArea,
  'Volume': fatorVolume,
};

const escalasComuns = <int>[20, 25, 50, 75, 100, 125, 200, 250, 500];

double converterUnidade(double valor, double fatorDe, double fatorPara) =>
    valor * fatorDe / fatorPara;

/// Medida no papel (em metros) -> medida real (em metros).
double escalaPapelParaReal(double papelM, double escala) => papelM * escala;

/// Medida real (em metros) -> medida no papel (em metros).
double escalaRealParaPapel(double realM, double escala) => realM / escala;

/// Formata um número de forma legível, sem zeros sobrando (ex.: 12,5 / 0,001 / 1,000e-6).
String fmtSig(double x) {
  if (x == 0) return '0';
  final a = x.abs();
  if (a >= 1e9 || a < 1e-4) {
    return x.toStringAsExponential(3).replaceAll('.', ',');
  }
  var s = a >= 1000 ? x.toStringAsFixed(2) : x.toStringAsPrecision(6);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '');
    s = s.replaceFirst(RegExp(r'\.$'), '');
  }
  return s.replaceAll('.', ',');
}

/// Aceita vírgula ou ponto como separador decimal.
double? parseNum(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

/// Arredonda para cima ignorando ruído de ponto flutuante (ex.: 5.0000000001).
int ceilSeguro(double x) => (x - 1e-9).ceil();

void _exige(bool ok, String msg) {
  if (!ok) throw FormatException(msg);
}

class FieldSpec {
  final String label;
  final String? padrao;
  const FieldSpec(this.label, [this.padrao]);
}

class CalcSpec {
  final String nome;
  final List<FieldSpec> campos;

  /// Recebe os valores por rótulo e devolve as linhas do resultado.
  /// Lança [FormatException] com mensagem amigável se os dados forem inválidos.
  final List<String> Function(Map<String, double> v) calcula;
  const CalcSpec(this.nome, this.campos, this.calcula);
}

// ----------------------------- Área e perímetro -----------------------------
final List<CalcSpec> especificacoesArea = [
  CalcSpec(
    'Retângulo',
    const [FieldSpec('Largura (m)'), FieldSpec('Altura (m)')],
    (v) {
      final w = v['Largura (m)']!, h = v['Altura (m)']!;
      return ['Área: ${fmt(w * h)} m²', 'Perímetro: ${fmt(2 * (w + h))} m'];
    },
  ),
  CalcSpec(
    'Triângulo (3 lados)',
    const [FieldSpec('Lado a (m)'), FieldSpec('Lado b (m)'), FieldSpec('Lado c (m)')],
    (v) {
      final a = v['Lado a (m)']!, b = v['Lado b (m)']!, c = v['Lado c (m)']!;
      _exige(a > 0 && b > 0 && c > 0, 'Os lados precisam ser maiores que zero.');
      _exige(a + b > c && a + c > b && b + c > a,
          'Esses lados não formam um triângulo.');
      final s = (a + b + c) / 2;
      final area = sqrt(s * (s - a) * (s - b) * (s - c));
      return ['Área: ${fmt(area)} m²', 'Perímetro: ${fmt(a + b + c)} m'];
    },
  ),
  CalcSpec(
    'Círculo',
    const [FieldSpec('Raio (m)')],
    (v) {
      final r = v['Raio (m)']!;
      return ['Área: ${fmt(pi * r * r)} m²', 'Perímetro: ${fmt(2 * pi * r)} m'];
    },
  ),
  CalcSpec(
    'Trapézio',
    const [
      FieldSpec('Base maior (m)'),
      FieldSpec('Base menor (m)'),
      FieldSpec('Altura (m)'),
      FieldSpec('Lado c (m)'),
      FieldSpec('Lado d (m)'),
    ],
    (v) {
      final bM = v['Base maior (m)']!, bm = v['Base menor (m)']!;
      final h = v['Altura (m)']!, c = v['Lado c (m)']!, d = v['Lado d (m)']!;
      return [
        'Área: ${fmt((bM + bm) * h / 2)} m²',
        'Perímetro: ${fmt(bM + bm + c + d)} m',
      ];
    },
  ),
];

// --------------------------------- Volume ----------------------------------
final List<CalcSpec> especificacoesVolume = [
  CalcSpec(
    'Paralelepípedo (laje, sapata, viga)',
    const [
      FieldSpec('Comprimento (m)'),
      FieldSpec('Largura (m)'),
      FieldSpec('Altura (m)'),
    ],
    (v) {
      final vol = v['Comprimento (m)']! * v['Largura (m)']! * v['Altura (m)']!;
      return ['Volume: ${fmt(vol, 3)} m³', 'Equivale a ${fmt(vol * 1000, 0)} litros'];
    },
  ),
  CalcSpec(
    'Cilindro (pilar redondo, tubo)',
    const [FieldSpec('Raio (m)'), FieldSpec('Altura (m)')],
    (v) {
      final r = v['Raio (m)']!;
      final vol = pi * r * r * v['Altura (m)']!;
      return ['Volume: ${fmt(vol, 3)} m³', 'Equivale a ${fmt(vol * 1000, 0)} litros'];
    },
  ),
  CalcSpec(
    'Prisma triangular (telhado, rampa)',
    const [
      FieldSpec('Base do triângulo (m)'),
      FieldSpec('Altura do triângulo (m)'),
      FieldSpec('Comprimento (m)'),
    ],
    (v) {
      final vol = v['Base do triângulo (m)']! *
          v['Altura do triângulo (m)']! /
          2 *
          v['Comprimento (m)']!;
      return ['Volume: ${fmt(vol, 3)} m³', 'Equivale a ${fmt(vol * 1000, 0)} litros'];
    },
  ),
];

// ------------------------- Estimativa de materiais --------------------------
final List<CalcSpec> especificacoesMateriais = [
  CalcSpec(
    'Piso / revestimento',
    const [
      FieldSpec('Área a revestir (m²)'),
      FieldSpec('Peça: comprimento (cm)', '60'),
      FieldSpec('Peça: largura (cm)', '60'),
      FieldSpec('Perda (%)', '10'),
    ],
    (v) {
      final pecaM2 =
          (v['Peça: comprimento (cm)']! / 100) * (v['Peça: largura (cm)']! / 100);
      _exige(pecaM2 > 0, 'As medidas da peça precisam ser maiores que zero.');
      final areaComPerda = v['Área a revestir (m²)']! * (1 + v['Perda (%)']! / 100);
      return [
        'Área com perda: ${fmt(areaComPerda)} m²',
        'Peças necessárias: ${ceilSeguro(areaComPerda / pecaM2)}',
        'Cada peça cobre ${fmt(pecaM2, 3)} m²',
      ];
    },
  ),
  CalcSpec(
    'Tinta',
    const [
      FieldSpec('Área a pintar (m²)'),
      FieldSpec('Demãos', '2'),
      FieldSpec('Rendimento (m²/L por demão)', '10'),
    ],
    (v) {
      _exige(v['Rendimento (m²/L por demão)']! > 0,
          'O rendimento precisa ser maior que zero.');
      final litros = v['Área a pintar (m²)']! *
          v['Demãos']! /
          v['Rendimento (m²/L por demão)']!;
      return [
        'Tinta necessária: ${fmt(litros)} L',
        'Cerca de ${ceilSeguro(litros / 18)} lata(s) de 18 L',
        'Confira o rendimento na embalagem do fabricante.',
      ];
    },
  ),
  CalcSpec(
    'Alvenaria (blocos)',
    const [
      FieldSpec('Área da parede (m²)'),
      FieldSpec('Bloco: comprimento (cm)', '39'),
      FieldSpec('Bloco: altura (cm)', '19'),
      FieldSpec('Junta (cm)', '1'),
      FieldSpec('Perda (%)', '5'),
    ],
    (v) {
      final c = (v['Bloco: comprimento (cm)']! + v['Junta (cm)']!) / 100;
      final h = (v['Bloco: altura (cm)']! + v['Junta (cm)']!) / 100;
      _exige(c > 0 && h > 0, 'As medidas do bloco precisam ser maiores que zero.');
      final porM2 = 1 / (c * h);
      final total = v['Área da parede (m²)']! * porM2 * (1 + v['Perda (%)']! / 100);
      return [
        'Blocos por m²: ${fmt(porM2, 1)}',
        'Blocos necessários: ${ceilSeguro(total)}',
      ];
    },
  ),
  CalcSpec(
    'Concreto',
    const [FieldSpec('Volume (m³)'), FieldSpec('Perda (%)', '5')],
    (v) {
      final comPerda = v['Volume (m³)']! * (1 + v['Perda (%)']! / 100);
      return [
        'Volume com perda: ${fmt(comPerda, 3)} m³',
        'Equivale a ${fmt(comPerda * 1000, 0)} litros',
      ];
    },
  ),
];
