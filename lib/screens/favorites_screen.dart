import 'package:flutter/material.dart';

import '../data/cad_repository.dart';
import '../store.dart';
import '../widgets/cad_entry_tile.dart';

/// Tela 6 — Favoritos: comandos e ferramentas marcados com estrela.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favoritos')),
      body: FutureBuilder<CadData>(
        future: CadRepository.load(),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError || snap.data == null) {
            return const Center(child: Text('Não foi possível carregar a biblioteca.'));
          }
          return ListenableBuilder(
            listenable: AppStore.instance,
            builder: (context, _) {
              final favs = snap.data!.entradas
                  .where((e) => AppStore.instance.isFavorito(e.id))
                  .toList();
              if (favs.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'Nenhum favorito ainda.\nToque na estrela de um comando ou ferramenta na aba CAD/BIM para guardar aqui.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              return ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [for (final e in favs) CadEntryTile(e: e)],
              );
            },
          );
        },
      ),
    );
  }
}
