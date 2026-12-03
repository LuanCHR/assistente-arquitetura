# Assistente de Arquitetura

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Plataforma](https://img.shields.io/badge/plataforma-Android-3DDC84?logo=android&logoColor=white)

Aplicativo mobile para arquitetos e estudantes de arquitetura que reúne, em um só lugar, **comandos de AutoCAD e Revit**, **calculadoras técnicas** e **análise de terrenos** com mapa, clima, sol e vento.

Projeto semestral da disciplina **Programação para Dispositivos Móveis**, USCS (Universidade Municipal de São Caetano do Sul), sob orientação do Prof. Me. Raphael Lopes de Souza.
Autor: Luan Christian Silva de Jesus.

<!-- GALERIA DE PRINTS: salve os prints em docs/prints/ e depois apague a marca de abertura de comentário (primeira linha desta seção) e a de fechamento (última linha) para a galeria aparecer.
## Telas

<p align="center">
  <img src="docs/prints/01_inicio.png" width="19%">
  <img src="docs/prints/02_cad_bim.png" width="19%">
  <img src="docs/prints/03_calculadora.png" width="19%">
  <img src="docs/prints/04_terrenos.png" width="19%">
  <img src="docs/prints/05_projetos.png" width="19%">
</p>
-->

## O problema

Na rotina de um escritório de arquitetura, informações simples estão espalhadas: o atalho de um comando fica em vídeos e fóruns, o cálculo de escala ou de materiais vai para a calculadora do celular ou para uma planilha, e os dados de um terreno ficam em prints e anotações soltas. Na pesquisa de campo feita para este projeto, **5 de 6** profissionais disseram consultar comandos ou atalhos de CAD/BIM pelo menos uma vez por semana, e os relatos de dificuldade apontam informação desatualizada, em inglês ou misturada com português, e difícil de encontrar.

## Funcionalidades

### CAD/BIM
- Biblioteca com **85 comandos e atalhos** de AutoCAD e Revit, organizados por categoria, com descrição e dica de uso
- Busca instantânea e **favoritos** (estrela)
- Tutoriais rápidos, soluções para problemas comuns e referência de ferramentas

### Calculadora
- Conversor de **escalas** (1:50, 1:100, 1:200 e outras), nos dois sentidos
- Conversor de **unidades** (comprimento, área e volume)
- **Área e perímetro** (retângulo, triângulo, círculo e trapézio) e **volume** (paralelepípedo, cilindro e prisma)
- **Estimativa de materiais**: piso e revestimento, tinta, alvenaria e concreto, com margem de perda
- Cada cálculo pode ser salvo no histórico

### Terrenos
- Busca por **endereço ou CEP** e marcação do ponto no mapa
- Clima atual, previsão de 7 dias e chuva acumulada nos últimos 30 dias
- Nascer e pôr do sol com orientação, altura do sol ao meio-dia e vento predominante, com uma dica de implantação
- **Registro do terreno** (área, testada, topografia e observações) e **relatório em PDF**

## Telas do aplicativo

| # | Tela | O que faz | APIs |
|---|---|---|---|
| 1 | Início | Painel com os módulos, comando do dia e clima do último terreno salvo | Open-Meteo |
| 2 | CAD/BIM | Comandos, tutoriais, problemas e referências, com busca e favoritos | base local (JSON) |
| 3 | Calculadora | Escala, unidades, área, volume e materiais | cálculo local |
| 4 | Terrenos | Busca, mapa e análise ambiental do terreno | Nominatim, ViaCEP, Open-Meteo, OpenStreetMap |
| 5 | Meus projetos | Terrenos e cálculos salvos, com detalhe e PDF | Open-Meteo |
| 6 | Favoritos | Comandos e ferramentas marcados com estrela | local |

## APIs utilizadas

Todas gratuitas e sem chave de acesso.

| API | Para que serve |
|---|---|
| [Nominatim (OpenStreetMap)](https://nominatim.org/) | Busca de endereços e coordenadas |
| [ViaCEP](https://viacep.com.br/) | Conversão de CEP em endereço |
| [Open-Meteo](https://open-meteo.com/) | Clima, previsão, chuva, vento e horário do sol |
| [OpenStreetMap](https://www.openstreetmap.org/) | Mapa (tiles) |

O azimute do sol e a altura ao meio-dia são calculados no próprio aplicativo (`lib/services/solar.dart`), com uma fórmula simplificada de declinação solar, adequada para estudo preliminar.

## Pesquisa de campo

Para fundamentar o tema, foi aplicado um questionário anônimo (Google Forms, cerca de 3 minutos) a **6 profissionais atuantes na área** de arquitetura e construção: 1 arquiteto(a), 3 estagiários de escritório e 2 de outras funções da área, com tempos de atuação entre menos de 1 ano e mais de 10 anos. As respostas foram tabuladas em planilha: [`docs/resumo_pesquisa.xlsx`](docs/resumo_pesquisa.xlsx) (resumo com gráficos) e [`docs/respostas_brutas_google_forms.xlsx`](docs/respostas_brutas_google_forms.xlsx) (respostas originais).

### Resumo dos resultados

| Tema | Resultado |
|---|---|
| Frequência de consulta a comandos e atalhos de CAD/BIM | **5 de 6** consultam diariamente ou semanalmente |
| Onde procuram essas respostas | "Google" (4 de 6, 67%) |
| Cálculos fora do CAD (escala, área, volume, materiais) | **5 de 6** fazem diariamente ou semanalmente |
| Cálculo mais usado | "Escala" e "Estimativa de materiais" (4 de 6, 67%) |
| Como avaliam um terreno antes da visita | "Google Maps" e "Planilhas e anotações" (4 de 6, 67%) |
| Informação do local mais importante | "Localização" e "Topografia" (5 de 6, 83%) |
| Utilidade de um app de comandos e atalhos | nota média **3,7** de 5 |
| Utilidade de uma calculadora para arquitetura | nota média **4,0** de 5 |
| Utilidade de um app de análise de terrenos | nota média **4,2** de 5 |
| Módulos que mais usariam | "CAD/BIM (comandos e dicas)" e "Calculadora" (5 de 6, 83%) |

Perguntas de múltipla escolha somam mais de 100%.

### Gráficos

**Perfil dos respondentes**

<p align="center"><img src="docs/graficos/q01_atuacao.png" width="49%"> <img src="docs/graficos/q02_tempo.png" width="49%"></p>
<p align="center"><img src="docs/graficos/q03_softwares.png" width="70%"></p>

**Módulo CAD/BIM**

<p align="center"><img src="docs/graficos/q04_freq_consulta.png" width="49%"> <img src="docs/graficos/q05_onde_procura.png" width="49%"></p>

**Módulo Calculadora**

<p align="center"><img src="docs/graficos/q08_freq_calculo.png" width="49%"> <img src="docs/graficos/q09_como_calcula.png" width="49%"></p>
<p align="center"><img src="docs/graficos/q10_quais_calculos.png" width="70%"></p>

**Módulo Terrenos**

<p align="center"><img src="docs/graficos/q12_avalia_terreno.png" width="49%"> <img src="docs/graficos/q13_info_local.png" width="49%"></p>
<p align="center"><img src="docs/graficos/q14_registra_terreno.png" width="70%"></p>

**Interesse nos módulos**

<p align="center"><img src="docs/graficos/q16_modulos.png" width="49%"> <img src="docs/graficos/q_medias_utilidade.png" width="49%"></p>

### O que os profissionais disseram

**Maior dificuldade para encontrar informações de CAD/BIM:**

> "Sites desatualizados"
>
> "Respostas desatualizadas e barreira linguística"
>
> "Os comandos aparecem em listas enormes, muitas vezes misturando termos em inglês e português o que dificulta encontrar o atalho certo rapidamente"
>
> "Falta de fontes confiáveis de fácil acesso"
>
> "Falta informação especifica em áreas do Autocad que não são utilizadas com frequencia"

<details>
<summary><b>Ver os dados completos, pergunta por pergunta</b></summary>

<br>

**1. Qual é a sua atuação?**

| Opção | Respondentes | % |
|---|:--:|:--:|
| Estagiário(a) de escritório de arquitetura ou engenharia | 3 | 50% |
| Outro profissional da área (construção, design de interiores, etc.) | 2 | 33% |
| Arquiteto(a) e urbanista | 1 | 17% |
| Engenheiro(a) civil | 0 | 0% |
| Projetista / desenhista CAD | 0 | 0% |

**2. Há quanto tempo você atua na área?**

| Opção | Respondentes | % |
|---|:--:|:--:|
| Menos de 1 ano | 2 | 33% |
| 1 a 3 anos | 2 | 33% |
| 3 a 10 anos | 0 | 0% |
| Mais de 10 anos | 2 | 33% |

**3. Quais softwares você mais usa?**

| Opção | Respondentes | % |
|---|:--:|:--:|
| AutoCAD | 6 | 100% |
| Revit | 5 | 83% |
| SketchUp | 2 | 33% |
| ArchiCAD | 1 | 17% |
| Nenhum | 1 | 17% |

**4. Com que frequência você precisa consultar um comando, atalho ou como fazer algo no AutoCAD/Revit?**

| Opção | Respondentes | % |
|---|:--:|:--:|
| Diariamente | 3 | 50% |
| Semanalmente | 2 | 33% |
| Mensalmente | 0 | 0% |
| Raramente | 1 | 17% |

**5. Onde você procura essas respostas hoje?**

| Opção | Respondentes | % |
|---|:--:|:--:|
| Google | 4 | 67% |
| YouTube | 3 | 50% |
| Fóruns | 3 | 50% |
| Colegas | 2 | 33% |
| Manual do software | 0 | 0% |
| Outro (texto livre) | 1 | 17% |

**7. Um app com comandos, atalhos e soluções de problemas comuns, com busca e favoritos, seria útil para você?**

| Nota | Respondentes |
|:--:|:--:|
| 1 | 1 |
| 2 | 0 |
| 3 | 1 |
| 4 | 2 |
| 5 | 2 |
| **Média** | **3,7** |

**8. Com que frequência você faz cálculos como conversão de escala, área, volume ou estimativa de materiais fora do CAD?**

| Opção | Respondentes | % |
|---|:--:|:--:|
| Diariamente | 3 | 50% |
| Semanalmente | 2 | 33% |
| Mensalmente | 1 | 17% |
| Raramente | 0 | 0% |

**9. Como você faz esses cálculos hoje?**

| Opção | Respondentes | % |
|---|:--:|:--:|
| Dentro do CAD | 4 | 67% |
| Calculadora do celular | 3 | 50% |
| Planilha | 3 | 50% |
| Aplicativo específico | 0 | 0% |

**10. Quais destes cálculos você mais usa?**

| Opção | Respondentes | % |
|---|:--:|:--:|
| Escala | 4 | 67% |
| Estimativa de materiais | 4 | 67% |
| Conversão de unidades | 3 | 50% |
| Área e perímetro | 3 | 50% |
| Volume | 2 | 33% |

**11. Uma calculadora feita para arquitetura no celular seria útil para você?**

| Nota | Respondentes |
|:--:|:--:|
| 1 | 0 |
| 2 | 0 |
| 3 | 2 |
| 4 | 2 |
| 5 | 2 |
| **Média** | **4,0** |

**12. Como você avalia um terreno antes da primeira visita?**

| Opção | Respondentes | % |
|---|:--:|:--:|
| Google Maps | 4 | 67% |
| Planilhas e anotações | 4 | 67% |
| Site da prefeitura | 3 | 50% |
| Aplicativos | 2 | 33% |
| Não avalio antes | 0 | 0% |

**13. Quais informações do local você considera mais importantes?**

| Opção | Respondentes | % |
|---|:--:|:--:|
| Localização | 5 | 83% |
| Topografia | 5 | 83% |
| Clima | 4 | 67% |
| Insolação (sol) | 1 | 17% |
| Chuva | 1 | 17% |
| Vento | 0 | 0% |
| Legislação | 0 | 0% |

**14. Como você registra as informações de um terreno?**

| Opção | Respondentes | % |
|---|:--:|:--:|
| Fotos no celular | 3 | 50% |
| Caderno | 2 | 33% |
| Planilha | 2 | 33% |
| Aplicativo | 2 | 33% |

**15. Um app que mostra o terreno no mapa, com clima, chuva, sol e vento, e permite registrar informações, seria útil para você?**

| Nota | Respondentes |
|:--:|:--:|
| 1 | 0 |
| 2 | 1 |
| 3 | 0 |
| 4 | 2 |
| 5 | 3 |
| **Média** | **4,2** |

**16. Quais módulos você mais usaria?**

| Opção | Respondentes | % |
|---|:--:|:--:|
| CAD/BIM (comandos e dicas) | 5 | 83% |
| Calculadora | 5 | 83% |
| Terrenos (mapa e clima) | 4 | 67% |

</details>

## Tecnologias

- **Flutter** e **Dart**
- `http` (consumo das APIs), `flutter_map` e `latlong2` (mapa), `shared_preferences` (dados salvos no aparelho), `pdf` e `printing` (relatório em PDF)

## Como executar

Pré-requisitos: [Flutter SDK](https://docs.flutter.dev/install), Android Studio com um emulador (ou um celular com depuração USB) e conexão com a internet.

Clone ou baixe o repositório, abra a pasta do projeto no terminal e execute:

```bash
flutter pub get
flutter run
```

Para rodar os testes da lógica de cálculo e do cálculo solar:

```bash
flutter test
```

Se o build falhar pedindo o NDK, instale pelo Android Studio (*SDK Manager > SDK Tools > NDK (Side by side)*) a versão indicada na mensagem de erro.

## Estrutura do projeto

```
lib/
  main.dart                    navegação e tema
  models.dart                  modelos (terreno, cálculo salvo, comando)
  store.dart                   estado global e armazenamento local
  calc_logic.dart              lógica pura das calculadoras (testável)
  pdf_terreno.dart             relatório em PDF do terreno
  data/                        leitura da biblioteca CAD/BIM
  services/                    Nominatim e ViaCEP, Open-Meteo, cálculo solar
  screens/                     telas do aplicativo
  widgets/                     mapa, cartão ambiental, item de comando
assets/data/comandos.json      biblioteca CAD/BIM (editável)
test/                          testes das fórmulas e do cálculo solar
docs/                          pesquisa de campo (planilhas e gráficos)
```

## Limitações e próximos passos

- Os dados de clima vêm de modelos meteorológicos: servem como referência para estudo preliminar e não substituem o levantamento no local.
- Os atalhos do Revit são os da versão em inglês com configuração padrão; versões em português ou atalhos personalizados podem diferir.
- Os dados ficam salvos só no aparelho (sem login nem sincronização). Sem internet, mapa, busca e clima não funcionam, mas CAD/BIM, calculadora e dados salvos continuam disponíveis.
- Próximos passos: ampliar a biblioteca de comandos com revisão de profissionais, mais tipos de materiais na estimativa e sincronização em nuvem.
