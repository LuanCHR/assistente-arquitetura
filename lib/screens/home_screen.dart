import 'package:flutter/material.dart';

import '../data/cad_repository.dart';
import '../models.dart';
import '../services/solar.dart';
import '../services/weather_service.dart';
import '../store.dart';
import '../widgets/env_card.dart' show iconeClima;

/// Tela 1 — Início: dashboard com acesso aos módulos.
class HomeScreen extends StatefulWidget {
  final void Function(int) onNavigate;
  final VoidCallback onFavoritos;
  const HomeScreen({super.key, required this.onNavigate, required this.onFavoritos});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Future<CadData> _cad = CadRepository.load();
  String? _idUltimo;
  Future<DadosAmbientais>? _futuroClima;

  /// Busca o clima só quando o "último terreno" muda.
  Future<DadosAmbientais>? _climaPara(Terreno? t) {
    if (t == null) return null;
    if (_idUltimo != t.id) {
      _idUltimo = t.id;
      _futuroClima = WeatherService.buscar(t.lat, t.lng);
    }
    return _futuroClima;
  }

  Widget _stat(BuildContext context, String rotulo, int valor, IconData icon) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(children: [
            Icon(icon),
            const SizedBox(height: 4),
            Text('$valor',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            Text(rotulo, style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      ),
    );
  }

  Widget _modulo(IconData icon, String titulo, String sub, VoidCallback onTap) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32),
              const SizedBox(height: 8),
              Text(titulo,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(sub,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppStore.instance,
      builder: (context, _) {
        final s = AppStore.instance;
        final ultimo = s.terrenos.isEmpty ? null : s.terrenos.first;
        final futuroClima = _climaPara(ultimo);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Assistente de Arquitetura'),
            actions: [
              IconButton(
                tooltip: 'Favoritos',
                icon: const Icon(Icons.star),
                onPressed: widget.onFavoritos,
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(children: [
                _stat(context, 'Terrenos', s.terrenos.length, Icons.terrain),
                _stat(context, 'Cálculos', s.calculos.length, Icons.calculate),
                _stat(context, 'Favoritos', s.favoritos.length, Icons.star),
              ]),
              const SizedBox(height: 8),
              Text('Módulos', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.35,
                children: [
                  _modulo(Icons.architecture, 'CAD / BIM',
                      'Comandos e dicas de AutoCAD e Revit', () => widget.onNavigate(1)),
                  _modulo(Icons.calculate, 'Calculadora',
                      'Escalas, áreas, volumes e materiais', () => widget.onNavigate(2)),
                  _modulo(Icons.terrain, 'Terrenos',
                      'Mapa, clima, sol e vento', () => widget.onNavigate(3)),
                  _modulo(Icons.folder, 'Meus projetos',
                      'Terrenos e cálculos salvos', () => widget.onNavigate(4)),
                  _modulo(Icons.star, 'Favoritos',
                      'Comandos e ferramentas', widget.onFavoritos),
                ],
              ),
              const SizedBox(height: 16),
              FutureBuilder<CadData>(
                future: _cad,
                builder: (context, snap) {
                  final cmds = snap.data?.comandos ?? const <CadEntry>[];
                  if (cmds.isEmpty) return const SizedBox.shrink();
                  final c = cmds[diaDoAno(DateTime.now()) % cmds.length];
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.lightbulb_outline),
                      title: Text('Comando do dia: ${c.nome} (${c.atalho})'),
                      subtitle: Text('${c.software}: ${c.descricao}'),
                      onTap: () => widget.onNavigate(1),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              if (ultimo == null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.landscape_outlined),
                    title: const Text('Nenhum terreno salvo ainda'),
                    subtitle: const Text(
                        'Salve um terreno para ver o clima dele aqui.'),
                    onTap: () => widget.onNavigate(3),
                  ),
                )
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Último terreno',
                            style: Theme.of(context).textTheme.bodySmall),
                        Text(ultimo.nome,
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        FutureBuilder<DadosAmbientais>(
                          future: futuroClima,
                          builder: (context, snap) {
                            if (snap.connectionState != ConnectionState.done) {
                              return const LinearProgressIndicator();
                            }
                            final d = snap.data;
                            if (snap.hasError || d == null) {
                              return const Text('Clima indisponível (sem conexão).');
                            }
                            return Row(children: [
                              Icon(iconeClima(d.codigo)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${d.temp == null ? '--' : fmt(d.temp!, 0)} °C • ${descricaoClima(d.codigo)} • chuva em 30 dias: ${fmt(d.chuva30d, 0)} mm',
                                ),
                              ),
                            ]);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
