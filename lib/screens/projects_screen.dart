import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import 'terreno_detail_screen.dart';

/// Tela 5 — Meus projetos: histórico de terrenos e cálculos salvos.
class ProjectsScreen extends StatelessWidget {
  const ProjectsScreen({super.key});

  Future<bool> _confirmar(BuildContext context, String titulo) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(titulo),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Excluir')),
        ],
      ),
    );
    return ok == true;
  }

  Widget _vazio(String texto) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(texto, textAlign: TextAlign.center),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppStore.instance,
      builder: (context, _) {
        final s = AppStore.instance;
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Meus projetos'),
              bottom: TabBar(tabs: [
                Tab(text: 'Terrenos (${s.terrenos.length})'),
                Tab(text: 'Cálculos (${s.calculos.length})'),
              ]),
            ),
            body: TabBarView(children: [
              s.terrenos.isEmpty
                  ? _vazio(
                      'Nenhum terreno salvo.\nBusque um endereço na aba Terrenos e toque em "Salvar terreno".')
                  : ListView.separated(
                      itemCount: s.terrenos.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final t = s.terrenos[i];
                        return ListTile(
                          leading: const CircleAvatar(child: Icon(Icons.terrain)),
                          title: Text(t.nome),
                          subtitle: Text(
                            '${t.endereco}\n${fmtData(t.createdAt)}',
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          isThreeLine: true,
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              if (await _confirmar(context, 'Excluir "${t.nome}"?')) {
                                AppStore.instance.removeTerreno(t.id);
                              }
                            },
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => TerrenoDetailScreen(terreno: t)),
                          ),
                        );
                      },
                    ),
              s.calculos.isEmpty
                  ? _vazio(
                      'Nenhum cálculo salvo.\nFaça um cálculo na aba Calculadora e toque em "Salvar cálculo".')
                  : ListView.separated(
                      itemCount: s.calculos.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final c = s.calculos[i];
                        return ListTile(
                          leading: const CircleAvatar(child: Icon(Icons.calculate)),
                          title: Text(c.titulo),
                          subtitle: Text(
                              '${c.tipo} • ${fmtData(c.createdAt)}\n${c.resultado}'),
                          isThreeLine: true,
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              if (await _confirmar(context, 'Excluir este cálculo?')) {
                                AppStore.instance.removeCalculo(c.id);
                              }
                            },
                          ),
                        );
                      },
                    ),
            ]),
          ),
        );
      },
    );
  }
}
