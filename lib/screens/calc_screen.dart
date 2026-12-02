import 'package:flutter/material.dart';

import '../calc_logic.dart';
import '../models.dart';
import '../store.dart';

/// Tela 3 — Calculadora de arquitetura.
class CalcScreen extends StatelessWidget {
  const CalcScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Calculadora'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Escala'),
              Tab(text: 'Unidades'),
              Tab(text: 'Área e perímetro'),
              Tab(text: 'Volume'),
              Tab(text: 'Materiais'),
            ],
          ),
        ),
        body: TabBarView(children: [
          const _EscalaTab(),
          const _UnidadesTab(),
          SpecCalcTab(tipo: 'Área e perímetro', specs: especificacoesArea),
          SpecCalcTab(tipo: 'Volume', specs: especificacoesVolume),
          SpecCalcTab(tipo: 'Materiais', specs: especificacoesMateriais),
        ]),
      ),
    );
  }
}

// ------------------------------ Widgets comuns ------------------------------

void _salvar(BuildContext context, String tipo, String titulo, String resultado) {
  AppStore.instance.addCalculo(SavedCalc(
    id: DateTime.now().microsecondsSinceEpoch.toString(),
    tipo: tipo,
    titulo: titulo,
    resultado: resultado,
    createdAt: DateTime.now(),
  ));
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Cálculo salvo em Meus projetos.')),
  );
}

class _Campo extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;
  const _Campo(
      {required this.label, required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) => onChanged(),
      ),
    );
  }
}

class _ResultadoCard extends StatelessWidget {
  final List<String> linhas;
  final VoidCallback onSalvar;
  const _ResultadoCard({required this.linhas, required this.onSalvar});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final l in linhas)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(l, style: Theme.of(context).textTheme.titleMedium),
              ),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: onSalvar,
              icon: const Icon(Icons.bookmark_add_outlined),
              label: const Text('Salvar cálculo'),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------- Escala -----------------------------------

class _EscalaTab extends StatefulWidget {
  const _EscalaTab();

  @override
  State<_EscalaTab> createState() => _EscalaTabState();
}

class _EscalaTabState extends State<_EscalaTab>
    with AutomaticKeepAliveClientMixin {
  bool _papelParaReal = true;
  int _escala = 100;
  String _unidade = 'cm';
  final _custom = TextEditingController();
  final _valor = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _custom.dispose();
    _valor.dispose();
    super.dispose();
  }

  double get _escalaAtual {
    final c = parseNum(_custom.text);
    return (c != null && c > 0) ? c : _escala.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final v = parseNum(_valor.text);
    final esc = _escalaAtual;
    List<String>? linhas;
    String titulo = '';
    if (v != null && v >= 0) {
      final m = v * fatorComprimento[_unidade]!;
      if (_papelParaReal) {
        final real = escalaPapelParaReal(m, esc);
        linhas = [
          'Medida real: ${fmtSig(real)} m',
          'Ou ${fmtSig(real * 100)} cm',
        ];
        titulo = '1:${fmtSig(esc)}: ${fmtSig(v)} $_unidade no papel';
      } else {
        final papel = escalaRealParaPapel(m, esc);
        linhas = [
          'No papel: ${fmtSig(papel * 1000)} mm',
          'Ou ${fmtSig(papel * 100)} cm',
        ];
        titulo = '1:${fmtSig(esc)}: ${fmtSig(v)} $_unidade reais';
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: true, label: Text('Papel → real')),
            ButtonSegment(value: false, label: Text('Real → papel')),
          ],
          selected: {_papelParaReal},
          onSelectionChanged: (s) => setState(() => _papelParaReal = s.first),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<int>(
          value: _escala,
          decoration: const InputDecoration(
              labelText: 'Escala', border: OutlineInputBorder()),
          items: [
            for (final e in escalasComuns)
              DropdownMenuItem(value: e, child: Text('1:$e')),
          ],
          onChanged: (e) => setState(() => _escala = e ?? 100),
        ),
        const SizedBox(height: 12),
        _Campo(
          label: 'Outra escala 1: (opcional, substitui a de cima)',
          controller: _custom,
          onChanged: () => setState(() {}),
        ),
        Row(children: [
          Expanded(
            child: _Campo(
              label: _papelParaReal ? 'Medida no papel' : 'Medida real',
              controller: _valor,
              onChanged: () => setState(() {}),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 90,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DropdownButtonFormField<String>(
                value: _unidade,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'mm', child: Text('mm')),
                  DropdownMenuItem(value: 'cm', child: Text('cm')),
                  DropdownMenuItem(value: 'm', child: Text('m')),
                ],
                onChanged: (u) => setState(() => _unidade = u ?? 'cm'),
              ),
            ),
          ),
        ]),
        if (linhas != null)
          _ResultadoCard(
            linhas: linhas,
            onSalvar: () =>
                _salvar(context, 'Escala', titulo, linhas!.join(' • ')),
          )
        else
          const Text('Digite uma medida para ver o resultado.'),
      ],
    );
  }
}

// -------------------------------- Unidades ----------------------------------

class _UnidadesTab extends StatefulWidget {
  const _UnidadesTab();

  @override
  State<_UnidadesTab> createState() => _UnidadesTabState();
}

class _UnidadesTabState extends State<_UnidadesTab>
    with AutomaticKeepAliveClientMixin {
  String _cat = 'Comprimento';
  late String _de;
  late String _para;
  final _valor = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _resetUnidades();
  }

  void _resetUnidades() {
    final chaves = categoriasUnidade[_cat]!.keys.toList();
    _de = chaves[0];
    _para = chaves[1];
  }

  @override
  void dispose() {
    _valor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final fatores = categoriasUnidade[_cat]!;
    final v = parseNum(_valor.text);
    String? resultado;
    if (v != null) {
      final r = converterUnidade(v, fatores[_de]!, fatores[_para]!);
      resultado = '${fmtSig(v)} $_de = ${fmtSig(r)} $_para';
    }

    DropdownButtonFormField<String> seletor(
        String rotulo, String atual, void Function(String) mudou) {
      return DropdownButtonFormField<String>(
        value: atual,
        decoration:
            InputDecoration(labelText: rotulo, border: const OutlineInputBorder()),
        items: [
          for (final k in fatores.keys) DropdownMenuItem(value: k, child: Text(k)),
        ],
        onChanged: (x) => setState(() => mudou(x ?? atual)),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DropdownButtonFormField<String>(
          value: _cat,
          decoration: const InputDecoration(
              labelText: 'Grandeza', border: OutlineInputBorder()),
          items: [
            for (final c in categoriasUnidade.keys)
              DropdownMenuItem(value: c, child: Text(c)),
          ],
          onChanged: (c) => setState(() {
            _cat = c ?? 'Comprimento';
            _resetUnidades();
          }),
        ),
        const SizedBox(height: 12),
        _Campo(
          label: 'Valor',
          controller: _valor,
          onChanged: () => setState(() {}),
        ),
        Row(children: [
          Expanded(child: seletor('De', _de, (x) => _de = x)),
          const SizedBox(width: 12),
          Expanded(child: seletor('Para', _para, (x) => _para = x)),
        ]),
        const SizedBox(height: 16),
        if (resultado != null)
          _ResultadoCard(
            linhas: [resultado],
            onSalvar: () => _salvar(context, 'Unidades', 'Conversão de $_cat',
                resultado!),
          )
        else
          const Text('Digite um valor para converter.'),
      ],
    );
  }
}

// ------------------- Área / Volume / Materiais (genérico) -------------------

class SpecCalcTab extends StatefulWidget {
  final String tipo;
  final List<CalcSpec> specs;
  const SpecCalcTab({super.key, required this.tipo, required this.specs});

  @override
  State<SpecCalcTab> createState() => _SpecCalcTabState();
}

class _SpecCalcTabState extends State<SpecCalcTab>
    with AutomaticKeepAliveClientMixin {
  int _idx = 0;
  final Map<String, TextEditingController> _ctrls = {};

  @override
  bool get wantKeepAlive => true;

  TextEditingController _c(String key, [String? padrao]) =>
      _ctrls.putIfAbsent(key, () => TextEditingController(text: padrao ?? ''));

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final spec = widget.specs[_idx];

    final valores = <String, double>{};
    var completos = true;
    String? erro;
    for (final f in spec.campos) {
      final n = parseNum(_c('$_idx|${f.label}', f.padrao).text);
      if (n == null) {
        completos = false;
      } else if (n < 0) {
        erro = 'Use apenas valores positivos.';
      } else {
        valores[f.label] = n;
      }
    }
    List<String>? linhas;
    if (completos && erro == null) {
      try {
        linhas = spec.calcula(valores);
      } on FormatException catch (e) {
        erro = e.message;
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DropdownButtonFormField<int>(
          value: _idx,
          isExpanded: true,
          decoration: const InputDecoration(
              labelText: 'Tipo', border: OutlineInputBorder()),
          items: [
            for (var i = 0; i < widget.specs.length; i++)
              DropdownMenuItem(value: i, child: Text(widget.specs[i].nome)),
          ],
          onChanged: (i) => setState(() => _idx = i ?? 0),
        ),
        const SizedBox(height: 16),
        for (final f in spec.campos)
          _Campo(
            label: f.label,
            controller: _c('$_idx|${f.label}', f.padrao),
            onChanged: () => setState(() {}),
          ),
        if (erro != null)
          Text(erro, style: TextStyle(color: Theme.of(context).colorScheme.error))
        else if (linhas != null)
          _ResultadoCard(
            linhas: linhas,
            onSalvar: () => _salvar(
              context,
              widget.tipo,
              '${spec.nome}: ${spec.campos.map((f) => '${f.label} ${fmtSig(valores[f.label]!)}').join(', ')}',
              linhas!.join(' • '),
            ),
          )
        else
          const Text('Preencha todos os campos para ver o resultado.'),
      ],
    );
  }
}
