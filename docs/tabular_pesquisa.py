"""Tabula a pesquisa de campo (planilha exportada do Google Forms).

Uso:
    python tabular_pesquisa.py ARQUIVO_DE_RESPOSTAS.xlsx [PASTA_DE_SAIDA]

Gera na pasta de saída (padrão: a pasta deste script):
    resumo_pesquisa.xlsx   tabelas de contagem + gráficos nativos + respostas válidas + texto livre
    resumo_pesquisa.md     texto pronto para colar no README
    graficos/*.png         um gráfico por pergunta

Regra: respostas de quem marcou "Não atuo na área" ficam de fora das contagens.
Requisitos: pip install openpyxl matplotlib
"""
import os
import sys
import textwrap

import matplotlib
import openpyxl
from openpyxl.chart import BarChart, Reference
from openpyxl.styles import Alignment, Font, PatternFill

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402

NAO_ATUA = "Não atuo na área"
MINIMO = 15

# (n da pergunta, índice da coluna, chave, título do gráfico, tipo, opções, ordinal)
FREQ = ["Diariamente", "Semanalmente", "Mensalmente", "Raramente"]
PERGUNTAS = [
    (1, 1, "atuacao", "Atuação dos respondentes", "single", [
        "Arquiteto(a) e urbanista", "Engenheiro(a) civil", "Projetista / desenhista CAD",
        "Estagiário(a) de escritório de arquitetura ou engenharia",
        "Outro profissional da área (construção, design de interiores, etc.)"], False),
    (2, 2, "tempo", "Tempo de atuação na área", "single",
     ["Menos de 1 ano", "1 a 3 anos", "3 a 10 anos", "Mais de 10 anos"], True),
    (3, 3, "softwares", "Softwares mais usados", "multi",
     ["AutoCAD", "Revit", "SketchUp", "ArchiCAD", "Nenhum"], False),
    (4, 4, "freq_consulta", "Frequência de consulta a comandos e atalhos de CAD/BIM", "single", FREQ, True),
    (5, 5, "onde_procura", "Onde procuram respostas sobre CAD/BIM", "multi",
     ["YouTube", "Google", "Fóruns", "Colegas", "Manual do software"], False),
    (7, 7, "util_cad", "Utilidade de um app de comandos e atalhos (1 a 5)", "scale", [], False),
    (8, 8, "freq_calculo", "Frequência de cálculos fora do CAD", "single", FREQ, True),
    (9, 9, "como_calcula", "Como fazem os cálculos hoje", "multi",
     ["Calculadora do celular", "Planilha", "Aplicativo específico", "Dentro do CAD"], False),
    (10, 10, "quais_calculos", "Cálculos mais usados", "multi",
     ["Escala", "Conversão de unidades", "Área e perímetro", "Volume", "Estimativa de materiais"], False),
    (11, 11, "util_calc", "Utilidade de uma calculadora para arquitetura (1 a 5)", "scale", [], False),
    (12, 12, "avalia_terreno", "Como avaliam um terreno antes da primeira visita", "multi",
     ["Google Maps", "Site da prefeitura", "Planilhas e anotações", "Aplicativos", "Não avalio antes"], False),
    (13, 13, "info_local", "Informações do local consideradas mais importantes", "multi",
     ["Localização", "Clima", "Insolação (sol)", "Vento", "Chuva", "Topografia", "Legislação"], False),
    (14, 14, "registra_terreno", "Como registram as informações de um terreno", "multi",
     ["Caderno", "Fotos no celular", "Planilha", "Aplicativo"], False),
    (15, 15, "util_terreno", "Utilidade de um app de análise de terrenos (1 a 5)", "scale", [], False),
    (16, 16, "modulos", "Módulos que mais usariam", "multi",
     ["CAD/BIM (comandos e dicas)", "Calculadora", "Terrenos (mapa e clima)"], False),
]
TEXTOS = [(6, 6, "Maior dificuldade para encontrar informações de CAD/BIM"),
          (17, 17, "Sugestões ou observações")]

# Cores (paleta de referência, modo claro)
AZUL, TEXTO, TEXTO2, GRADE = "#257de0", "#191919", "#666666", "#e6e6e6"


def contar(valid, col, opcoes, tipo):
    cont = {o: 0 for o in opcoes}
    outro = 0
    for r in valid:
        v = r[col]
        if v is None or str(v).strip() == "":
            continue
        itens = {s.strip() for s in str(v).split(", ")} if tipo == "multi" else {str(v).strip()}
        achou_outro = False
        for s in itens:
            if s in cont:
                cont[s] += 1
            elif s:
                achou_outro = True
        outro += achou_outro
    pares = list(cont.items())
    if outro:
        pares.append(("Outro (texto livre)", outro))
    return pares


def escala(valid, col):
    vals = [float(r[col]) for r in valid if r[col] is not None]
    dist = {k: sum(1 for v in vals if round(v) == k) for k in range(1, 6)}
    media = sum(vals) / len(vals) if vals else 0
    return dist, media, len(vals)


def estilo_eixos(ax):
    for lado in ("top", "right", "left"):
        ax.spines[lado].set_visible(False)
    ax.spines["bottom"].set_color(GRADE)
    ax.tick_params(axis="both", length=0, colors=TEXTO2, labelsize=9)
    ax.xaxis.grid(True, color=GRADE, linewidth=0.8)
    ax.set_axisbelow(True)


def grafico_barras(path, titulo, pares, n):
    rotulos = ["\n".join(textwrap.wrap(p[0], 34)) for p in pares]
    valores = [p[1] for p in pares]
    altura = max(1.6, 0.5 * len(pares) + 1.1)
    fig, ax = plt.subplots(figsize=(8, altura), dpi=200)
    pos = list(range(len(pares)))[::-1]
    ax.barh(pos, valores, height=0.45, color=AZUL)
    ax.set_yticks(pos)
    ax.set_yticklabels(rotulos, color=TEXTO)
    ax.set_xlim(0, n * 1.22)
    ax.set_xticks(range(0, n + 1))
    for y, v in zip(pos, valores):
        ax.text(v + n * 0.02, y, f"{v} ({round(v * 100 / n)}%)", va="center", fontsize=9, color=TEXTO)
    estilo_eixos(ax)
    fig.text(0.0, 1.0, titulo, ha="left", va="bottom", fontsize=12, fontweight="bold", color=TEXTO,
             transform=ax.transAxes)
    ax.set_xlabel(f"Respondentes (n = {n})", color=TEXTO2, fontsize=9)
    fig.savefig(path, bbox_inches="tight", facecolor="white")
    plt.close(fig)


def grafico_medias(path, itens, n):
    fig, ax = plt.subplots(figsize=(8, 2.4), dpi=200)
    pos = list(range(len(itens)))[::-1]
    rot = ["\n".join(textwrap.wrap(i[0], 34)) for i in itens]
    vals = [i[1] for i in itens]
    ax.barh(pos, vals, height=0.45, color=AZUL)
    ax.set_yticks(pos)
    ax.set_yticklabels(rot, color=TEXTO)
    ax.set_xlim(0, 5.6)
    ax.set_xticks(range(0, 6))
    for y, v in zip(pos, vals):
        ax.text(v + 0.08, y, f"{v:.1f}".replace(".", ","), va="center", fontsize=9, color=TEXTO)
    estilo_eixos(ax)
    fig.text(0.0, 1.0, "Utilidade percebida de cada módulo (média, de 1 a 5)", ha="left", va="bottom",
             fontsize=12, fontweight="bold", color=TEXTO, transform=ax.transAxes)
    ax.set_xlabel(f"Nota média (n = {n})", color=TEXTO2, fontsize=9)
    fig.savefig(path, bbox_inches="tight", facecolor="white")
    plt.close(fig)


def ordenar(pares, ordinal):
    if ordinal:
        return pares
    fixos = [p for p in pares if p[0].startswith("Outro (texto livre)")]
    resto = [p for p in pares if not p[0].startswith("Outro (texto livre)")]
    return sorted(resto, key=lambda p: -p[1]) + fixos


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    entrada = sys.argv[1]
    saida = sys.argv[2] if len(sys.argv) > 2 else os.path.dirname(os.path.abspath(__file__))
    os.makedirs(os.path.join(saida, "graficos"), exist_ok=True)

    wb = openpyxl.load_workbook(entrada)
    ws = wb.worksheets[0]
    cab = [c for c in next(ws.iter_rows(min_row=1, max_row=1, values_only=True))]
    linhas = [r for r in ws.iter_rows(min_row=2, values_only=True) if r[0] is not None]
    validas = [r for r in linhas if r[1] and r[1] != NAO_ATUA]
    n = len(validas)
    excluidas = len(linhas) - n
    if n == 0:
        sys.exit("Nenhuma resposta válida na planilha.")
    print(f"Respostas na planilha: {len(linhas)} | válidas: {n} | excluídas (não atuam na área): {excluidas}")
    if n < MINIMO:
        print(f"ATENÇÃO: o enunciado exige no mínimo {MINIMO} respostas de pessoas atuantes. Faltam {MINIMO - n}.")

    # ---------- tabelas e gráficos ----------
    out = openpyxl.Workbook()
    rs = out.active
    rs.title = "Resumo"
    negrito = Font(bold=True)
    cabecalho = PatternFill("solid", fgColor="D9E6F7")
    rs["A1"] = "Pesquisa de campo: Assistente de Arquitetura"
    rs["A1"].font = Font(bold=True, size=14)
    rs["A2"] = (f"Respondentes válidos (atuam na área): {n}. Excluídos: {excluidas}. "
                f"Em perguntas de múltipla escolha, a soma passa de 100%.")
    rs.column_dimensions["A"].width = 58
    rs.column_dimensions["B"].width = 14
    rs.column_dimensions["C"].width = 22

    linha = 4
    resumo_md = []
    medias = []
    for num, col, chave, titulo, tipo, opcoes, ordinal in PERGUNTAS:
        rs.cell(linha, 1, f"{num}. {cab[col]}").font = negrito
        linha += 1
        if tipo == "scale":
            dist, media, nn = escala(validas, col)
            for j, h in enumerate(["Nota", "Respondentes", "% dos respondentes"]):
                c = rs.cell(linha, 1 + j, h)
                c.font, c.fill = negrito, cabecalho
            topo = linha
            for k in range(1, 6):
                linha += 1
                rs.cell(linha, 1, str(k))
                rs.cell(linha, 2, dist[k])
                rs.cell(linha, 3, round(dist[k] * 100 / nn / 100, 4) if nn else 0).number_format = "0%"
            linha += 1
            rs.cell(linha, 1, "Média").font = negrito
            rs.cell(linha, 2, round(media, 2)).font = negrito
            pares = [(str(k), dist[k]) for k in range(1, 6)]
            nomes = {"util_cad": "CAD/BIM (comandos e atalhos)", "util_calc": "Calculadora",
                     "util_terreno": "Terrenos (mapa e clima)"}
            medias.append((nomes[chave], media))
            resumo_md.append(("scale", num, titulo, media, nn, None))
        else:
            pares = ordenar(contar(validas, col, opcoes, tipo), ordinal)
            for j, h in enumerate(["Opção", "Respondentes", "% dos respondentes"]):
                c = rs.cell(linha, 1 + j, h)
                c.font, c.fill = negrito, cabecalho
            topo = linha
            for rot, v in pares:
                linha += 1
                rs.cell(linha, 1, rot)
                rs.cell(linha, 2, v)
                rs.cell(linha, 3, round(v / n, 4)).number_format = "0%"
            grafico_barras(os.path.join(saida, "graficos", f"q{num:02d}_{chave}.png"), titulo, pares, n)
            resumo_md.append((tipo, num, titulo, pares, n, chave))

        # gráfico nativo do Excel/Sheets ao lado da tabela
        ch = BarChart()
        ch.type = "bar"
        ch.title = titulo
        ch.legend = None
        ch.height, ch.width = 6.5, 14
        ch.y_axis.scaling.min = 0
        ch.x_axis.delete = False
        ch.y_axis.delete = False
        ch.add_data(Reference(rs, min_col=2, min_row=topo, max_row=topo + len(pares)), titles_from_data=True)
        ch.set_categories(Reference(rs, min_col=1, min_row=topo + 1, max_row=topo + len(pares)))
        rs.add_chart(ch, f"E{topo - 1}")
        linha = max(linha + 3, topo + 15)

    if medias:
        grafico_medias(os.path.join(saida, "graficos", "q_medias_utilidade.png"), medias, n)

    # ---------- abas auxiliares ----------
    ra = out.create_sheet("Respostas válidas")
    ra.append(cab)
    for r in validas:
        ra.append(list(r))
    for c in ra[1]:
        c.font = negrito
        c.alignment = Alignment(wrap_text=True, vertical="top")
    ra.freeze_panes = "A2"
    for i in range(1, len(cab) + 1):
        ra.column_dimensions[openpyxl.utils.get_column_letter(i)].width = 26

    tx = out.create_sheet("Texto livre")
    tx.append(["Pergunta", "Resposta"])
    for c in tx[1]:
        c.font = negrito
    livres = []
    for num, col, titulo in TEXTOS:
        for r in validas:
            if r[col] and str(r[col]).strip():
                tx.append([titulo, str(r[col]).strip()])
                livres.append((num, titulo, str(r[col]).strip()))
    tx.column_dimensions["A"].width = 52
    tx.column_dimensions["B"].width = 110
    out.save(os.path.join(saida, "resumo_pesquisa.xlsx"))

    # ---------- texto para o README ----------
    md = []
    md.append("## Pesquisa de campo\n")
    md.append(f"A pesquisa foi aplicada por Google Forms (anônima, cerca de 3 minutos) a **{n} profissionais "
              "atuantes na área** de arquitetura e construção, e as respostas foram tabuladas em planilha "
              "(`docs/resumo_pesquisa.xlsx`, com as respostas brutas na aba \"Respostas válidas\"). "
              "Perguntas de múltipla escolha somam mais de 100%.\n")
    md.append("### Principais resultados\n")
    for tipo, num, titulo, dado, nn, chave in resumo_md:
        if tipo == "scale":
            md.append(f"- **{titulo.replace(' (1 a 5)', '')}:** nota média "
                      f"**{str(round(dado, 1)).replace('.', ',')}** de 5 ({nn} respostas).")
        else:
            topo_v = max(p[1] for p in dado)
            lideres = [p[0] for p in dado if p[1] == topo_v]
            aspas = [f"\"{x}\"" for x in lideres]
            quem = aspas[0] if len(aspas) == 1 else ", ".join(aspas[:-1]) + " e " + aspas[-1]
            md.append(f"- **{titulo}:** {quem} ({topo_v} de {nn}, {round(topo_v * 100 / nn)}%).")
    md.append("")
    for g in ["q04_freq_consulta", "q08_freq_calculo", "q12_avalia_terreno", "q16_modulos"]:
        for tipo, num, titulo, dado, nn, chave in resumo_md:
            if chave and g == f"q{num:02d}_{chave}":
                md.append(f"![{titulo}](docs/graficos/{g}.png)\n")  # caminho a partir do README, na raiz
    md.append("![Utilidade percebida de cada módulo](docs/graficos/q_medias_utilidade.png)\n")
    dif = [t for num, _, t in livres if num == 6]
    if dif:
        md.append("### Dificuldades relatadas (palavras dos respondentes)\n")
        md.extend(f"- \"{t}\"" for t in dif)
        md.append("")
    sug = [t for num, _, t in livres if num == 17]
    if sug:
        md.append("### Sugestões\n")
        md.extend(f"- \"{t}\"" for t in sug)
        md.append("")
    with open(os.path.join(saida, "resumo_pesquisa.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(md))
    print("Arquivos gerados em:", saida)


if __name__ == "__main__":
    main()
