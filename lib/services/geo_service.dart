import 'dart:convert';

import 'package:http/http.dart' as http;

class GeoPlace {
  final String nome;
  final double lat;
  final double lng;
  const GeoPlace(this.nome, this.lat, this.lng);
}

/// Busca de endereços: ViaCEP (quando o usuário digita um CEP) + Nominatim/OpenStreetMap.
class GeoService {
  // O Nominatim exige um User-Agent que identifique o aplicativo.
  static const _headers = {
    'User-Agent': 'ArqAssistente/1.0 (projeto academico USCS)',
    'Accept-Language': 'pt-BR',
  };

  static Future<List<GeoPlace>> buscar(String texto) async {
    var q = texto.trim();
    if (q.isEmpty) return [];

    // Se for só um CEP (8 dígitos), descobre o endereço pelo ViaCEP primeiro.
    final digitos = q.replaceAll(RegExp(r'\D'), '');
    final ehCep = digitos.length == 8 && RegExp(r'^[\d.\-\s]+$').hasMatch(q);
    if (ehCep) {
      final endereco = await _viaCep(digitos);
      if (endereco == null) throw Exception('CEP não encontrado.');
      q = endereco;
    }

    final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'q': q,
      'format': 'jsonv2',
      'limit': '6',
    });
    final r =
        await http.get(uri, headers: _headers).timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) {
      throw Exception('Falha na busca de endereço (${r.statusCode}).');
    }
    final lista = jsonDecode(utf8.decode(r.bodyBytes)) as List;
    return lista
        .map((e) => GeoPlace(
              e['display_name'] as String,
              double.parse(e['lat'].toString()),
              double.parse(e['lon'].toString()),
            ))
        .toList();
  }

  static Future<String?> _viaCep(String cep) async {
    final r = await http
        .get(Uri.https('viacep.com.br', '/ws/$cep/json/'))
        .timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) return null;
    final j = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    if (j['erro'] != null) return null;
    final partes = [
      j['logradouro'],
      j['bairro'],
      j['localidade'],
      j['uf'],
      'Brasil',
    ].where((e) => e != null && e.toString().trim().isNotEmpty);
    return partes.join(', ');
  }
}
