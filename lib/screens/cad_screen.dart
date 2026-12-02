import 'package:flutter/material.dart';

import '../data/cad_repository.dart';
import '../models.dart';
import '../widgets/cad_entry_tile.dart';

/// Tela 2 — Assistente CAD/BIM: comandos, tutoriais, problemas e referências.
class CadScreen extends StatefulWidget {
  final VoidCallback onFavoritos;
  const CadScreen({super.key, required this.onFavoritos});

  @override
  State<CadScreen> createState() => _CadScreenState();
}

class _CadScreenState extends State<CadScreen> {
  String _software = 'AutoCAD';
  String _busca = '';
  late Future<CadData> _future = CadRepository.load();

  bool _bate(String texto) =>
      _busca.isEmpty || texto.toLowerCase().contains(_busca.toLowerCase());

  Widget _vazio() => const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('Nada encontrado.', textAlign: TextAlign.center),
        ),
      );

  Widget _comandos(CadData data) {
    final lista = data.comandos
        .where((e) =>
            e.software == _software &&
            _bate('${e.nome} ${e.atalho} ${e.categoria} ${e.descricao}'))
        .toList();
    if (lista.isEmpty) return _vazio();

    final itens = <Widget>[];
    if (_software == 'Revit') {
      itens.add(Container(
        margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.amber.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'Atalhos da versão em inglês com configuração padrão. Versões em português ou atalhos personalizados podem ser diferentes.',
          style: TextStyle(fontSize: 12),
        ),
      ));
    }
    String? ultima;
    for (final e in lista) {
      if (e.categoria != ultima) {
        ultima = e.categoria;
        itens.add(Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(e.categoria,
              style: Theme.of(context).textTheme.titleSmall),
        ));
      }
      itens.add(CadEntryTile(e: e));
    }
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: itens);
  }

  Widget _tutoriais(CadData data) {
    final lista = data.tutoriais
        .where((t) => t.software == _software && _bate(t.titulo))
        .toList();
    if (lista.isEmpty) return _vazio();
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        for (final t in lista)
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: ExpansionTile(
              leading: const Icon(Icons.school_outlined),
              title: Text(t.titulo),
              subtitle: Text('${t.passos.length} passos'),
              expandedAlignment: Alignment.centerLeft,
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              children: [
                for (var i = 0; i < t.passos.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Text('${i + 1}. ${t.passos[i]}'),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _problemas(CadData data) {
    final lista = data.problemas
        .where((p) => p.software == _software && _bate('${p.problema} ${p.solucao}'))
        .toList();
    if (lista.isEmpty) return _vazio();
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        for (final p in lista)
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: ExpansionTile(
              leading: const Icon(Icons.build_outlined),
              title: Text(p.problema),
              expandedAlignment: Alignment.centerLeft,
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              children: [Text(p.solucao)],
            ),
          ),
      ],
    );
  }

  Widget _referencias(CadData data) {
    final lista = data.referencias
        .where((e) => e.software == _software && _bate('${e.nome} ${e.descricao}'))
        .toList();
    if (lista.isEmpty) return _vazio();
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [for (final e in lista) CadEntryTile(e: e)],
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('CAD / BIM'),
          actions: [
            IconButton(
              tooltip: 'Favoritos',
              icon: const Icon(Icons.star),
              onPressed: widget.onFavoritos,
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Comandos'),
              Tab(text: 'Tutoriais'),
              Tab(text: 'Problemas'),
              Tab(text: 'Referências'),
            ],
          ),
        ),
        body: FutureBuilder<CadData>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError || snap.data == null) {
              return Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text('Não foi possível carregar a biblioteca.'),
                  TextButton(
                    onPressed: () => setState(() => _future = CadRepository.load()),
                    child: const Text('Tentar de novo'),
                  ),
                ]),
              );
            }
            final data = snap.data!;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                  child: SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'AutoCAD', label: Text('AutoCAD')),
                        ButtonSegment(value: 'Revit', label: Text('Revit')),
                      ],
                      selected: {_software},
                      onSelectionChanged: (s) => setState(() => _software = s.first),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                  child: TextField(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Buscar comando, atalho ou problema',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onChanged: (v) => setState(() => _busca = v.trim()),
                  ),
                ),
                Expanded(
                  child: TabBarView(children: [
                    _comandos(data),
                    _tutoriais(data),
                    _problemas(data),
                    _referencias(data),
                  ]),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
