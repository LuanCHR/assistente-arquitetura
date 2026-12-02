import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Estado global do app (terrenos, cálculos e favoritos), salvo no aparelho.
class AppStore extends ChangeNotifier {
  AppStore._();
  static final AppStore instance = AppStore._();

  static const _kTerrenos = 'terrenos_v1';
  static const _kCalculos = 'calculos_v1';
  static const _kFavoritos = 'favoritos_v1';

  List<Terreno> terrenos = [];
  List<SavedCalc> calculos = [];
  Set<String> favoritos = {};

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final t = prefs.getString(_kTerrenos);
      if (t != null) {
        terrenos = (jsonDecode(t) as List)
            .map((e) => Terreno.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      final c = prefs.getString(_kCalculos);
      if (c != null) {
        calculos = (jsonDecode(c) as List)
            .map((e) => SavedCalc.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // dados corrompidos: começa vazio em vez de travar o app
      terrenos = [];
      calculos = [];
    }
    favoritos = (prefs.getStringList(_kFavoritos) ?? []).toSet();
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _kTerrenos, jsonEncode(terrenos.map((e) => e.toJson()).toList()));
    await prefs.setString(
        _kCalculos, jsonEncode(calculos.map((e) => e.toJson()).toList()));
    await prefs.setStringList(_kFavoritos, favoritos.toList());
  }

  Future<void> addTerreno(Terreno t) async {
    terrenos.insert(0, t); // mais recente primeiro
    notifyListeners();
    await _persist();
  }

  Future<void> removeTerreno(String id) async {
    terrenos.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> addCalculo(SavedCalc c) async {
    calculos.insert(0, c);
    notifyListeners();
    await _persist();
  }

  Future<void> removeCalculo(String id) async {
    calculos.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
  }

  bool isFavorito(String id) => favoritos.contains(id);

  Future<void> toggleFavorito(String id) async {
    if (!favoritos.remove(id)) favoritos.add(id);
    notifyListeners();
    await _persist();
  }
}
