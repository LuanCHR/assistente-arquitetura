import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:printing/printing.dart';

import '../models.dart';
import '../pdf_terreno.dart';
import '../services/erros.dart';
import '../services/weather_service.dart';
import '../store.dart';
import '../widgets/env_card.dart';
import '../widgets/terreno_map.dart';

/// Detalhe de um terreno salvo: informações, mapa, dados ambientais atuais e PDF.
class TerrenoDetailScreen extends StatefulWidget {
  final Terreno terreno;
  const TerrenoDetailScreen({super.key, required this.terreno});

  @override
  State<TerrenoDetailScreen> createState() => _TerrenoDetailScreenState();
}

class _TerrenoDetailScreenState extends State<TerrenoDetailScreen> {
  DadosAmbientais? _dados;
  String? _erro;
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final d =
          await WeatherService.buscar(widget.terreno.lat, widget.terreno.lng);
      if (!mounted) return;
      setState(() => _dados = d);
    } catch (e) {
      if (!mounted) return;
      setState(() => _erro = mensagemErro(e));
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _excluir() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Excluir terreno?'),
        content: Text(widget.terreno.nome),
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
    if (ok != true) return;
    await AppStore.instance.removeTerreno(widget.terreno.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.terreno;
    final ponto = LatLng(t.lat, t.lng);

    Widget info(String rotulo, String valor) => ListTile(
          dense: true,
          title: Text(rotulo, style: Theme.of(context).textTheme.bodySmall),
          subtitle: Text(valor, style: Theme.of(context).textTheme.bodyLarge),
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(t.nome),
        actions: [
          IconButton(
            tooltip: 'Excluir',
            icon: const Icon(Icons.delete_outline),
            onPressed: _excluir,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 200,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: MapaTerreno(
                centro: ponto,
                zoom: 16,
                marcador: ponto,
                interativo: false,
              ),
            ),
          ),
          info('Endereço', t.endereco),
          info('Coordenadas', '${fmt(t.lat, 5)}, ${fmt(t.lng, 5)}'),
          if (t.areaM2 != null) info('Área', '${fmt(t.areaM2!)} m²'),
          if (t.testadaM != null) info('Testada', '${fmt(t.testadaM!)} m'),
          info('Topografia', t.topografia),
          info('Registrado em', fmtData(t.createdAt)),
          if (t.notas.isNotEmpty) info('Observações', t.notas),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => _PdfScreen(terreno: t, dados: _dados),
              ),
            ),
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text('Gerar relatório em PDF'),
          ),
          const SizedBox(height: 16),
          Text('Dados ambientais atuais',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (_carregando)
            const Center(
                child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator()))
          else if (_erro != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_erro!),
                    TextButton(
                        onPressed: _carregar, child: const Text('Tentar de novo')),
                  ],
                ),
              ),
            )
          else if (_dados != null)
            EnvCard(d: _dados!),
        ],
      ),
    );
  }
}

class _PdfScreen extends StatelessWidget {
  final Terreno terreno;
  final DadosAmbientais? dados;
  const _PdfScreen({required this.terreno, required this.dados});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Relatório do terreno')),
      body: PdfPreview(
        build: (_) => gerarPdfTerreno(terreno, dados),
        pdfFileName: 'terreno_${terreno.nome.replaceAll(' ', '_')}.pdf',
        canChangeOrientation: false,
        canChangePageFormat: false,
      ),
    );
  }
}
