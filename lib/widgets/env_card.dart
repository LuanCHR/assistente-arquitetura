import 'package:flutter/material.dart';

import '../models.dart';
import '../services/solar.dart';
import '../services/weather_service.dart';

IconData iconeClima(int? c) {
  switch (c) {
    case 0:
    case 1:
      return Icons.wb_sunny;
    case 2:
      return Icons.wb_cloudy;
    case 51:
    case 53:
    case 55:
    case 56:
    case 57:
      return Icons.grain;
    case 61:
    case 63:
    case 65:
    case 66:
    case 67:
    case 80:
    case 81:
    case 82:
      return Icons.water_drop;
    case 71:
    case 73:
    case 75:
    case 77:
    case 85:
    case 86:
      return Icons.ac_unit;
    case 95:
    case 96:
    case 99:
      return Icons.thunderstorm;
    default:
      return Icons.cloud;
  }
}

const _diasSemana = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

String _hhmm(DateTime? d) => d == null
    ? '--:--'
    : '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

String dicasProjeto(DadosAmbientais d) {
  final sol = d.lat < 0
      ? 'No hemisfério Sul, a fachada norte recebe mais sol ao longo do ano e a fachada oeste pega o sol forte da tarde.'
      : 'No hemisfério Norte, a fachada sul recebe mais sol ao longo do ano e a fachada oeste pega o sol forte da tarde.';
  final vento = d.ventoPredominante == null
      ? ''
      : ' O vento predominante vem de ${d.ventoPredominante}: avalie aberturas nesse lado e no lado oposto para ventilação cruzada.';
  return '$sol$vento';
}

/// Cartão com a análise ambiental do terreno (clima, chuva, sol e vento).
class EnvCard extends StatelessWidget {
  final DadosAmbientais d;
  const EnvCard({super.key, required this.d});

  Widget _linha(IconData icon, String texto) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(texto)),
        ]),
      );

  Widget _dia(DiaPrevisao p) {
    final faixa = (p.tmin == null || p.tmax == null)
        ? '--'
        : '${fmt(p.tmin!, 0)}° / ${fmt(p.tmax!, 0)}°';
    final chuva = p.chuvaMm == null ? '' : '${fmt(p.chuvaMm!, 1)} mm';
    final prob = p.probChuva == null ? '' : ' (${p.probChuva}%)';
    final data =
        '${_diasSemana[p.data.weekday - 1]} ${p.data.day.toString().padLeft(2, '0')}/${p.data.month.toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(children: [
        SizedBox(width: 78, child: Text(data)),
        Icon(iconeClima(p.codigo), size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(faixa)),
        Text('$chuva$prob'),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final chips = <Widget>[
      if (d.sensacao != null) Chip(label: Text('Sensação ${fmt(d.sensacao!, 0)} °C')),
      if (d.umidade != null) Chip(label: Text('Umidade ${fmt(d.umidade!, 0)}%')),
      if (d.vento != null)
        Chip(
            label: Text(
                'Vento ${fmt(d.vento!, 0)} km/h${d.ventoDir == null ? '' : ' de ${pontoCardeal(d.ventoDir!)}'}')),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Condições agora', style: t.titleMedium),
            const SizedBox(height: 8),
            Row(children: [
              Icon(iconeClima(d.codigo), size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(d.temp == null ? '--' : '${fmt(d.temp!, 1)} °C',
                      style: t.headlineSmall),
                  Text(descricaoClima(d.codigo)),
                ]),
              ),
            ]),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 4, children: chips),
            const Divider(height: 24),
            Text('Chuva', style: t.titleMedium),
            const SizedBox(height: 4),
            Text('Acumulado nos últimos 30 dias: ${fmt(d.chuva30d, 1)} mm'),
            const SizedBox(height: 8),
            Text('Próximos 7 dias', style: t.titleSmall),
            for (final p in d.proximosDias) _dia(p),
            const Divider(height: 24),
            Text('Sol e orientação', style: t.titleMedium),
            const SizedBox(height: 4),
            _linha(Icons.wb_twilight,
                'Nascer do sol: ${_hhmm(d.nascer)} (azimute ${fmt(d.azNascer, 0)}°, direção ${pontoCardeal(d.azNascer)})'),
            _linha(Icons.wb_twilight,
                'Pôr do sol: ${_hhmm(d.por)} (azimute ${fmt(d.azPor, 0)}°, direção ${pontoCardeal(d.azPor)})'),
            _linha(Icons.wb_sunny,
                'Altura do sol ao meio-dia: ${fmt(d.alturaMeioDiaGraus, 0)}° acima do horizonte'),
            if (d.ventoPredominante != null)
              _linha(Icons.air,
                  'Vento predominante (30 dias): vem de ${d.ventoPredominante} (${fmt(d.ventoPredominantePct ?? 0, 0)}% das horas)'),
            const SizedBox(height: 8),
            Text(dicasProjeto(d)),
            const SizedBox(height: 8),
            Text(
              'Dados de modelos meteorológicos (Open-Meteo). Valores de referência para estudo preliminar: confirme com levantamento local.',
              style: t.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
