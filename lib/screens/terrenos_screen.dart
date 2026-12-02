import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models.dart';
import '../services/erros.dart';
import '../services/geo_service.dart';
import '../services/weather_service.dart';
import '../store.dart';
import '../widgets/env_card.dart';
import '../widgets/terreno_map.dart';

/// Tela 4 — Terrenos: busca de endereço, mapa, clima/sol/vento e registro do terreno.
class TerrenosScreen extends StatefulWidget {
  const TerrenosScreen({super.key});

  @override
  State<TerrenosScreen> createState() => _TerrenosScreenState();
}

class _TerrenosScreenState extends State<TerrenosScreen> {
  final _busca = TextEditingController();
  final _map = MapController();

  List<GeoPlace> _resultados = [];
  bool _buscando = false;
  String? _erroBusca;

  LatLng? _ponto;
  String _endereco = '';

  bool _carregandoAmb = false;
  String? _erroAmb;
  DadosAmbientais? _dados;
  int _req = 0; // evita que uma resposta antiga sobrescreva a mais recente

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  Future<void> _buscar() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _buscando = true;
      _erroBusca = null;
      _resultados = [];
    });
    try {
      final r = await GeoService.buscar(_busca.text);
      if (!mounted) return;
      setState(() {
        _resultados = r;
        if (r.isEmpty) {
          _erroBusca = 'Nenhum resultado. Tente incluir cidade e estado.';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _erroBusca = mensagemErro(e));
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  void _selecionar(GeoPlace p) {
    setState(() {
      _ponto = LatLng(p.lat, p.lng);
      _endereco = p.nome;
      _resultados = [];
      _dados = null;
    });
    _map.move(_ponto!, 16);
    _carregarAmbiente();
  }

  void _aoTocarNoMapa(LatLng p) {
    setState(() {
      _ponto = p;
      if (_endereco.isEmpty) _endereco = 'Ponto marcado no mapa';
      _dados = null;
    });
    _carregarAmbiente();
  }

  Future<void> _carregarAmbiente() async {
    final p = _ponto;
    if (p == null) return;
    final id = ++_req;
    setState(() {
      _carregandoAmb = true;
      _erroAmb = null;
    });
    try {
      final d = await WeatherService.buscar(p.latitude, p.longitude);
      if (!mounted || id != _req) return;
      setState(() => _dados = d);
    } catch (e) {
      if (!mounted || id != _req) return;
      setState(() => _erroAmb = mensagemErro(e));
    } finally {
      if (mounted && id == _req) setState(() => _carregandoAmb = false);
    }
  }

  Future<void> _salvar() async {
    final p = _ponto;
    if (p == null) return;
    final t = await showModalBottomSheet<Terreno>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _SalvarTerrenoSheet(endereco: _endereco, ponto: p),
    );
    if (t == null) return;
    await AppStore.instance.addTerreno(t);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Terreno salvo em Meus projetos.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ponto = _ponto;
    return Scaffold(
      appBar: AppBar(title: const Text('Terrenos')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(children: [
            Expanded(
              child: TextField(
                controller: _busca,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _buscar(),
                decoration: const InputDecoration(
                  labelText: 'Endereço ou CEP',
                  hintText: 'Ex.: Av. Goiás, São Caetano do Sul',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _buscando ? null : _buscar,
              child: _buscando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.search),
            ),
          ]),
          if (_erroBusca != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_erroBusca!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          for (final r in _resultados)
            ListTile(
              leading: const Icon(Icons.place_outlined),
              title: Text(r.nome, maxLines: 2, overflow: TextOverflow.ellipsis),
              onTap: () => _selecionar(r),
            ),
          const SizedBox(height: 12),
          SizedBox(
            height: 280,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: MapaTerreno(
                controller: _map,
                centro: ponto ?? LatLng(-14.2, -51.9),
                zoom: ponto == null ? 3.5 : 16,
                marcador: ponto,
                onTap: _aoTocarNoMapa,
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (ponto == null)
            const Text(
                'Busque um endereço ou toque no mapa para marcar o terreno.')
          else ...[
            Text(_endereco, style: Theme.of(context).textTheme.titleSmall),
            Text(
                'Coordenadas: ${fmt(ponto.latitude, 5)}, ${fmt(ponto.longitude, 5)}'),
            const Text(
              'Toque em outro ponto do mapa para ajustar a posição do terreno.',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 12),
            if (_carregandoAmb)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_erroAmb != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_erroAmb!),
                      TextButton(
                        onPressed: _carregarAmbiente,
                        child: const Text('Tentar de novo'),
                      ),
                    ],
                  ),
                ),
              )
            else if (_dados != null)
              EnvCard(d: _dados!),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _salvar,
              icon: const Icon(Icons.bookmark_add_outlined),
              label: const Text('Salvar terreno'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Formulário de registro das informações do terreno.
class _SalvarTerrenoSheet extends StatefulWidget {
  final String endereco;
  final LatLng ponto;
  const _SalvarTerrenoSheet({required this.endereco, required this.ponto});

  @override
  State<_SalvarTerrenoSheet> createState() => _SalvarTerrenoSheetState();
}

class _SalvarTerrenoSheetState extends State<_SalvarTerrenoSheet> {
  late final TextEditingController _nome =
      TextEditingController(text: widget.endereco.split(',').first.trim());
  final _area = TextEditingController();
  final _testada = TextEditingController();
  final _notas = TextEditingController();
  String _topo = 'Plano';
  String? _erro;

  @override
  void dispose() {
    _nome.dispose();
    _area.dispose();
    _testada.dispose();
    _notas.dispose();
    super.dispose();
  }

  double? _num(TextEditingController c) {
    final v = double.tryParse(c.text.trim().replaceAll(',', '.'));
    return (v != null && v > 0) ? v : null;
  }

  void _confirmar() {
    if (_nome.text.trim().isEmpty) {
      setState(() => _erro = 'Dê um nome ao terreno.');
      return;
    }
    Navigator.pop(
      context,
      Terreno(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        nome: _nome.text.trim(),
        endereco: widget.endereco,
        lat: widget.ponto.latitude,
        lng: widget.ponto.longitude,
        areaM2: _num(_area),
        testadaM: _num(_testada),
        topografia: _topo,
        notas: _notas.text.trim(),
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Salvar terreno', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextField(
              controller: _nome,
              decoration: const InputDecoration(
                  labelText: 'Nome do terreno', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _area,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                      labelText: 'Área (m²)', border: OutlineInputBorder()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _testada,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                      labelText: 'Testada (m)', border: OutlineInputBorder()),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _topo,
              decoration: const InputDecoration(
                  labelText: 'Topografia', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'Plano', child: Text('Plano')),
                DropdownMenuItem(value: 'Aclive', child: Text('Aclive (sobe)')),
                DropdownMenuItem(value: 'Declive', child: Text('Declive (desce)')),
                DropdownMenuItem(value: 'Irregular', child: Text('Irregular')),
              ],
              onChanged: (v) => setState(() => _topo = v ?? 'Plano'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notas,
              maxLines: 3,
              decoration: const InputDecoration(
                  labelText: 'Observações', border: OutlineInputBorder()),
            ),
            if (_erro != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_erro!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _confirmar,
                child: const Text('Salvar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
