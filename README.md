# Assistente de Arquitetura

Aplicativo mobile (Flutter) para arquitetos e estudantes de arquitetura, com três módulos:

1. **CAD/BIM:** biblioteca de comandos e atalhos de AutoCAD e Revit, tutoriais rápidos, solução de problemas comuns e referência de ferramentas.
2. **Calculadora:** conversor de escalas, conversor de unidades, área e perímetro, volume e estimativa de materiais.
3. **Terrenos:** busca por endereço ou CEP, mapa, clima, chuva, previsão, sol (nascer, pôr e orientação), vento predominante e registro do terreno, com relatório em PDF.

Projeto semestral de Programação para Dispositivos Móveis (USCS).

## Telas

| # | Tela | O que faz | APIs consumidas |
|---|------|-----------|-----------------|
| 1 | Início | Dashboard, atalhos para os módulos, comando do dia e clima do último terreno salvo | Open-Meteo |
| 2 | CAD/BIM | Comandos, tutoriais, problemas e referências (AutoCAD e Revit), com busca e favoritos | (base local em JSON) |
| 3 | Calculadora | 5 calculadoras, com opção de salvar o resultado | (cálculo local) |
| 4 | Terrenos | Busca de endereço, mapa, análise ambiental e salvamento do terreno | Nominatim/OpenStreetMap, ViaCEP, Open-Meteo, tiles do OpenStreetMap |
| 5 | Meus projetos | Histórico de terrenos (com detalhe e PDF) e cálculos salvos | Open-Meteo (detalhe do terreno) |
| 6 | Favoritos | Comandos e ferramentas marcados com estrela | (local) |

Os dados salvos ficam no próprio aparelho (`shared_preferences`).

## Como rodar

Pré-requisito: Flutter SDK instalado (`flutter doctor`).

```bash
cd arq_assistente
flutter create . --platforms=android      # gera as pastas de plataforma (só na primeira vez)
rm test/widget_test.dart                  # o flutter create cria um teste de exemplo que não serve aqui
flutter pub get
flutter run
```

Depois do `flutter create`, abra `android/app/src/main/AndroidManifest.xml` e, dentro de `<manifest>`
(antes de `<application>`), adicione a permissão de internet:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

Para rodar os testes da lógica de cálculo e do cálculo solar:

```bash
flutter test
```

## APIs usadas (todas gratuitas e sem chave)

- **Nominatim (OpenStreetMap):** busca de endereços. Política de uso: até 1 requisição por segundo e identificação do app no `User-Agent` (já configurado). Não use para busca com preenchimento automático.
- **ViaCEP:** converte CEP em endereço.
- **Open-Meteo:** clima atual, previsão de 7 dias, chuva e direção do vento dos últimos 30 dias, nascer e pôr do sol.
- **OpenStreetMap (tiles):** mapa, com a atribuição exigida exibida no próprio mapa.

O azimute do sol e a altura ao meio-dia são calculados no próprio app (`lib/services/solar.dart`), com uma fórmula simplificada de declinação solar, adequada para estudo preliminar.

## Estrutura

```
lib/
  main.dart                    navegação (5 abas) e tema
  models.dart                  Terreno, SavedCalc, CadEntry...
  store.dart                   estado global e armazenamento local
  calc_logic.dart              lógica pura das calculadoras (testável)
  pdf_terreno.dart             relatório em PDF do terreno
  data/cad_repository.dart     leitura de assets/data/comandos.json
  services/                    Nominatim/ViaCEP, Open-Meteo, cálculo solar
  screens/                     as 6 telas + detalhe do terreno
  widgets/                     mapa, cartão ambiental, item de comando
assets/data/comandos.json      biblioteca CAD/BIM (editável)
test/calc_logic_test.dart      testes de fórmulas e cálculo solar
docs/                          pesquisa de campo e resumo do projeto
```

## Como editar a biblioteca CAD/BIM

Basta editar `assets/data/comandos.json`: cada comando tem `software`, `categoria`, `nome`, `atalho`, `descricao` e `dica`.
Os atalhos do Revit são os padrões da versão em inglês; versões em português e atalhos personalizados podem ser diferentes.
Peça a arquitetos que revisem a lista antes da apresentação.

## Limitações conhecidas

- Os dados de clima vêm de modelos meteorológicos: são referência para estudo preliminar, não substituem levantamento local.
- Não há login nem sincronização: os dados ficam só no aparelho.
- Sem internet, o mapa, a busca e o clima não funcionam; CAD/BIM, Calculadora e dados salvos continuam disponíveis.
- O app ainda não tem estimativa de materiais para todos os acabamentos; hoje cobre piso/revestimento, tinta, alvenaria e concreto.
