import 'dart:convert';

import 'package:http/http.dart' as http;

import 'solar.dart';

class DiaPrevisao {
  final DateTime data;
  final double? tmax;
  final double? tmin;
  final double? chuvaMm;
  final int? probChuva;
  final int? codigo;
  const DiaPrevisao(this.data, this.tmax, this.tmin, this.chuvaMm,
      this.probChuva, this.codigo);
}

class DadosAmbientais {
  final double lat;
  final double? temp;
  final double? sensacao;
  final double? umidade;
  final double? vento; // km/h
  final double? ventoDir; // graus (de onde vem)
  final int? codigo;
  final List<DiaPrevisao> proximosDias; // hoje + 6 dias
  final double chuva30d; // mm acumulados nos últimos 30 dias
  final String? ventoPredominante; // ex.: "NE"
  final double? ventoPredominantePct;
  final DateTime? nascer;
  final DateTime? por;
  final double azNascer;
  final double azPor;
  final double alturaMeioDiaGraus;

  const DadosAmbientais({
    required this.lat,
    this.temp,
    this.sensacao,
    this.umidade,
    this.vento,
    this.ventoDir,
    this.codigo,
    required this.proximosDias,
    required this.chuva30d,
    this.ventoPredominante,
    this.ventoPredominantePct,
    this.nascer,
    this.por,
    required this.azNascer,
    required this.azPor,
    required this.alturaMeioDiaGraus,
  });
}

String descricaoClima(int? c) {
  switch (c) {
    case 0:
      return 'Céu limpo';
    case 1:
      return 'Predomínio de sol';
    case 2:
      return 'Parcialmente nublado';
    case 3:
      return 'Nublado';
    case 45:
    case 48:
      return 'Neblina';
    case 51:
    case 53:
    case 55:
    case 56:
    case 57:
      return 'Garoa';
    case 61:
      return 'Chuva fraca';
    case 63:
      return 'Chuva moderada';
    case 65:
    case 66:
    case 67:
      return 'Chuva forte';
    case 71:
    case 73:
    case 75:
    case 77:
    case 85:
    case 86:
      return 'Neve';
    case 80:
    case 81:
    case 82:
      return 'Pancadas de chuva';
    case 95:
    case 96:
    case 99:
      return 'Trovoadas';
    default:
      return 'Sem dados';
  }
}

/// Clima e dados ambientais pela Open-Meteo (gratuita, sem chave de API).
class WeatherService {
  static Future<DadosAmbientais> buscar(double lat, double lng) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': lat.toStringAsFixed(5),
      'longitude': lng.toStringAsFixed(5),
      'current':
          'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m,wind_direction_10m',
      'daily':
          'weather_code,temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max,sunrise,sunset',
      'hourly': 'wind_direction_10m',
      'past_days': '30',
      'forecast_days': '7',
      'timezone': 'auto',
    });
    final r = await http.get(uri).timeout(const Duration(seconds: 20));
    if (r.statusCode != 200) {
      throw Exception('Falha ao buscar o clima (${r.statusCode}).');
    }
    final j = jsonDecode(r.body) as Map<String, dynamic>;

    final cur = (j['current'] as Map<String, dynamic>?) ?? {};
    final daily = j['daily'] as Map<String, dynamic>;
    final times = List<String>.from(daily['time'] as List);

    double? num_(dynamic v) => (v as num?)?.toDouble();
    List<dynamic> col(String k) => (daily[k] as List?) ?? const [];

    // past_days=30 e forecast_days=7: índice de "hoje" = total - 7
    final hoje = times.length - 7;

    final chuvas = col('precipitation_sum');
    var chuva30 = 0.0;
    for (var i = 0; i < hoje && i < chuvas.length; i++) {
      chuva30 += num_(chuvas[i]) ?? 0;
    }

    final dias = <DiaPrevisao>[];
    for (var i = hoje; i < times.length; i++) {
      dias.add(DiaPrevisao(
        DateTime.parse(times[i]),
        num_(col('temperature_2m_max')[i]),
        num_(col('temperature_2m_min')[i]),
        num_(chuvas[i]),
        num_(col('precipitation_probability_max').length > i
                ? col('precipitation_probability_max')[i]
                : null)
            ?.round(),
        num_(col('weather_code')[i])?.round(),
      ));
    }

    // Vento predominante nos últimos 30 dias (primeiras 720 horas)
    String? predominante;
    double? pct;
    final hourly = j['hourly'] as Map<String, dynamic>?;
    if (hourly != null) {
      final dirs = (hourly['wind_direction_10m'] as List?) ?? const [];
      final limite = dirs.length < 720 ? dirs.length : 720;
      final cont = <String, int>{};
      var total = 0;
      for (var i = 0; i < limite; i++) {
        final v = num_(dirs[i]);
        if (v == null) continue;
        final p = pontoCardeal(v);
        cont[p] = (cont[p] ?? 0) + 1;
        total++;
      }
      if (total > 0) {
        final e = cont.entries.reduce((a, b) => a.value >= b.value ? a : b);
        predominante = e.key;
        pct = e.value * 100 / total;
      }
    }

    final dataHoje = DateTime.parse(times[hoje]);
    final nascerStr = col('sunrise')[hoje] as String?;
    final porStr = col('sunset')[hoje] as String?;

    return DadosAmbientais(
      lat: lat,
      temp: num_(cur['temperature_2m']),
      sensacao: num_(cur['apparent_temperature']),
      umidade: num_(cur['relative_humidity_2m']),
      vento: num_(cur['wind_speed_10m']),
      ventoDir: num_(cur['wind_direction_10m']),
      codigo: num_(cur['weather_code'])?.round(),
      proximosDias: dias,
      chuva30d: chuva30,
      ventoPredominante: predominante,
      ventoPredominantePct: pct,
      nascer: nascerStr == null ? null : DateTime.parse(nascerStr),
      por: porStr == null ? null : DateTime.parse(porStr),
      azNascer: azimuteNascer(lat, dataHoje),
      azPor: azimutePor(lat, dataHoje),
      alturaMeioDiaGraus: alturaMeioDia(lat, dataHoje),
    );
  }
}
