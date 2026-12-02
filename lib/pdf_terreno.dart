import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'models.dart';
import 'services/solar.dart';
import 'services/weather_service.dart';

/// Gera a ficha do terreno em PDF (com dados ambientais, se disponíveis).
Future<Uint8List> gerarPdfTerreno(Terreno t, DadosAmbientais? d) async {
  final doc = pw.Document();
  final titulo = pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold);

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (ctx) => [
        pw.Text('Ficha do terreno',
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        pw.Text(t.nome, style: const pw.TextStyle(fontSize: 14)),
        pw.Text('Gerada em ${fmtData(DateTime.now())}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
        pw.SizedBox(height: 14),
        pw.Text('Informações', style: titulo),
        pw.SizedBox(height: 4),
        pw.Bullet(text: 'Endereço: ${t.endereco}'),
        pw.Bullet(
            text:
                'Coordenadas: ${fmt(t.lat, 5)}, ${fmt(t.lng, 5)}'),
        if (t.areaM2 != null) pw.Bullet(text: 'Área: ${fmt(t.areaM2!)} m²'),
        if (t.testadaM != null) pw.Bullet(text: 'Testada: ${fmt(t.testadaM!)} m'),
        pw.Bullet(text: 'Topografia: ${t.topografia}'),
        pw.Bullet(text: 'Registrado em: ${fmtData(t.createdAt)}'),
        if (t.notas.isNotEmpty) ...[
          pw.SizedBox(height: 8),
          pw.Text('Observações', style: titulo),
          pw.SizedBox(height: 4),
          pw.Text(t.notas),
        ],
        if (d != null) ...[
          pw.SizedBox(height: 14),
          pw.Text('Dados ambientais', style: titulo),
          pw.SizedBox(height: 4),
          if (d.temp != null)
            pw.Bullet(
                text:
                    'Agora: ${fmt(d.temp!, 1)} °C, ${descricaoClima(d.codigo)}'),
          pw.Bullet(text: 'Chuva acumulada nos últimos 30 dias: ${fmt(d.chuva30d, 1)} mm'),
          pw.Bullet(
              text:
                  'Nascer do sol: azimute ${fmt(d.azNascer, 0)} graus (${pontoCardeal(d.azNascer)}); pôr do sol: azimute ${fmt(d.azPor, 0)} graus (${pontoCardeal(d.azPor)})'),
          pw.Bullet(
              text:
                  'Altura do sol ao meio-dia: ${fmt(d.alturaMeioDiaGraus, 0)} graus'),
          if (d.ventoPredominante != null)
            pw.Bullet(
                text:
                    'Vento predominante (30 dias): vem de ${d.ventoPredominante}'),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headers: ['Dia', 'Mín (°C)', 'Máx (°C)', 'Chuva (mm)'],
            data: [
              for (final p in d.proximosDias)
                [
                  fmtData(p.data),
                  p.tmin == null ? '-' : fmt(p.tmin!, 0),
                  p.tmax == null ? '-' : fmt(p.tmax!, 0),
                  p.chuvaMm == null ? '-' : fmt(p.chuvaMm!, 1),
                ],
            ],
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
          ),
        ],
        pw.SizedBox(height: 16),
        pw.Text(
          'Dados ambientais obtidos de modelos meteorológicos (Open-Meteo) e cálculo solar simplificado. Confirme em levantamento local antes de decisões de projeto.',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
        ),
      ],
    ),
  );
  return doc.save();
}
