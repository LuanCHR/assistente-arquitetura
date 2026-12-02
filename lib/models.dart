/// Terreno salvo pelo usuário (módulo Terrenos).
class Terreno {
  final String id;
  final String nome;
  final String endereco;
  final double lat;
  final double lng;
  final double? areaM2;
  final double? testadaM;
  final String topografia;
  final String notas;
  final DateTime createdAt;

  const Terreno({
    required this.id,
    required this.nome,
    required this.endereco,
    required this.lat,
    required this.lng,
    this.areaM2,
    this.testadaM,
    required this.topografia,
    required this.notas,
    required this.createdAt,
  });

  factory Terreno.fromJson(Map<String, dynamic> j) => Terreno(
        id: j['id'] as String,
        nome: j['nome'] as String,
        endereco: j['endereco'] as String,
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
        areaM2: (j['area_m2'] as num?)?.toDouble(),
        testadaM: (j['testada_m'] as num?)?.toDouble(),
        topografia: (j['topografia'] as String?) ?? 'Plano',
        notas: (j['notas'] as String?) ?? '',
        createdAt: DateTime.parse(j['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'endereco': endereco,
        'lat': lat,
        'lng': lng,
        'area_m2': areaM2,
        'testada_m': testadaM,
        'topografia': topografia,
        'notas': notas,
        'created_at': createdAt.toIso8601String(),
      };
}

/// Cálculo salvo pelo usuário (módulo Calculadora).
class SavedCalc {
  final String id;
  final String tipo; // Escala, Unidades, Área e perímetro, Volume, Materiais
  final String titulo;
  final String resultado;
  final DateTime createdAt;

  const SavedCalc({
    required this.id,
    required this.tipo,
    required this.titulo,
    required this.resultado,
    required this.createdAt,
  });

  factory SavedCalc.fromJson(Map<String, dynamic> j) => SavedCalc(
        id: j['id'] as String,
        tipo: j['tipo'] as String,
        titulo: j['titulo'] as String,
        resultado: j['resultado'] as String,
        createdAt: DateTime.parse(j['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'tipo': tipo,
        'titulo': titulo,
        'resultado': resultado,
        'created_at': createdAt.toIso8601String(),
      };
}

/// Item da biblioteca CAD/BIM: comando (com atalho) ou referência de ferramenta.
class CadEntry {
  final String id;
  final String kind; // 'comando' ou 'referencia'
  final String software; // 'AutoCAD' ou 'Revit'
  final String nome;
  final String atalho;
  final String categoria;
  final String descricao;
  final String dica;

  const CadEntry({
    required this.id,
    required this.kind,
    required this.software,
    required this.nome,
    required this.atalho,
    required this.categoria,
    required this.descricao,
    required this.dica,
  });
}

class Tutorial {
  final String software;
  final String titulo;
  final List<String> passos;
  const Tutorial(this.software, this.titulo, this.passos);
}

class Problema {
  final String software;
  final String problema;
  final String solucao;
  const Problema(this.software, this.problema, this.solucao);
}

/// Formata número no padrão brasileiro (vírgula decimal).
String fmt(double v, [int casas = 2]) =>
    v.toStringAsFixed(casas).replaceAll('.', ',');

String fmtData(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
