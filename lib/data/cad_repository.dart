import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models.dart';

class CadData {
  final List<CadEntry> entradas; // comandos + referências
  final List<Tutorial> tutoriais;
  final List<Problema> problemas;
  const CadData(this.entradas, this.tutoriais, this.problemas);

  List<CadEntry> get comandos =>
      entradas.where((e) => e.kind == 'comando').toList();
  List<CadEntry> get referencias =>
      entradas.where((e) => e.kind == 'referencia').toList();
}

/// Carrega a biblioteca CAD/BIM do arquivo assets/data/comandos.json (uma vez só).
class CadRepository {
  static Future<CadData>? _cache;

  static Future<CadData> load() => _cache ??= _load();

  static Future<CadData> _load() async {
    final raw = await rootBundle.loadString('assets/data/comandos.json');
    final j = jsonDecode(raw) as Map<String, dynamic>;

    final entradas = <CadEntry>[];
    for (final c in j['comandos'] as List) {
      final m = c as Map<String, dynamic>;
      entradas.add(CadEntry(
        id: 'cmd|${m['software']}|${m['nome']}',
        kind: 'comando',
        software: m['software'] as String,
        nome: m['nome'] as String,
        atalho: m['atalho'] as String,
        categoria: m['categoria'] as String,
        descricao: m['descricao'] as String,
        dica: (m['dica'] as String?) ?? '',
      ));
    }
    for (final r in j['referencias'] as List) {
      final m = r as Map<String, dynamic>;
      entradas.add(CadEntry(
        id: 'ref|${m['software']}|${m['nome']}',
        kind: 'referencia',
        software: m['software'] as String,
        nome: m['nome'] as String,
        atalho: '',
        categoria: 'Referência',
        descricao: m['descricao'] as String,
        dica: '',
      ));
    }

    final tutoriais = (j['tutoriais'] as List).map((t) {
      final m = t as Map<String, dynamic>;
      return Tutorial(m['software'] as String, m['titulo'] as String,
          List<String>.from(m['passos'] as List));
    }).toList();

    final problemas = (j['problemas'] as List).map((p) {
      final m = p as Map<String, dynamic>;
      return Problema(
          m['software'] as String, m['problema'] as String, m['solucao'] as String);
    }).toList();

    return CadData(entradas, tutoriais, problemas);
  }
}
