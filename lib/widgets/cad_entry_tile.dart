import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';

/// Item expansível da biblioteca CAD/BIM, com estrela de favorito.
class CadEntryTile extends StatelessWidget {
  final CadEntry e;
  const CadEntryTile({super.key, required this.e});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppStore.instance,
      builder: (context, _) {
        final fav = AppStore.instance.isFavorito(e.id);
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: ExpansionTile(
            leading: IconButton(
              tooltip: fav ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
              icon: Icon(fav ? Icons.star : Icons.star_border,
                  color: fav ? Colors.amber : null),
              onPressed: () => AppStore.instance.toggleFavorito(e.id),
            ),
            title: Text(e.nome),
            subtitle: Text('${e.software} • ${e.categoria}'),
            trailing: e.atalho.isEmpty
                ? const Icon(Icons.expand_more)
                : Chip(label: Text(e.atalho)),
            expandedAlignment: Alignment.centerLeft,
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            children: [
              Text(e.descricao),
              if (e.dica.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('Dica: ${e.dica}',
                      style: const TextStyle(fontStyle: FontStyle.italic)),
                ),
            ],
          ),
        );
      },
    );
  }
}
