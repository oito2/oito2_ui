# Conteúdo

🌐 **Idioma:** [English](../en/content.md) · Português

O texto da interface nos apps OITO2 é curto, direto e calmo. Os componentes trazem seus próprios textos, em inglês e em português do Brasil, do [catálogo de textos](../../l10n/) do produto; um app escreve o resto com a mesma voz.

## Voz

- **Curta.** Os rótulos têm de uma a três palavras; as mensagens, uma frase. Corte "por favor", "com sucesso" e "simplesmente".
- **Direta.** Trate o usuário por "você" só quando necessário; diga o que aconteceu e o que fazer em seguida.
- **Calma.** Sem pontos de exclamação, sem culpar ("Entrada inválida" vira "Informe uma data como 31/12/2026"), sem piadas em erros. Um texto genérico, como "Valor inválido" no catálogo de textos, é só a última opção de um campo que não consegue dizer mais.
- **Concreta.** Nomeie a coisa: "Excluir 3 arquivos?", não "Tem certeza?".

## Estilo

| Elemento | Regra | Exemplo |
|---|---|---|
| Botões e itens de menu | Um verbo, só a primeira letra maiúscula | "Salvar", "Escolher um arquivo", "Mover coluna para a direita" |
| Títulos e rótulos | Só a primeira letra maiúscula: apenas a primeira palavra e os nomes próprios em maiúscula | "Agenda semanal", "Alto contraste" |
| Estados | Um adjetivo ou particípio | "Offline", "Concluído", "Fraca" |
| Dicas e placeholders | Um fragmento, sem ponto final | "Buscar ou executar um comando" |
| Mensagens e erros | Uma frase, com ponto final quando tem mais de uma oração | "Este campo é obrigatório" |
| Confirmações | A ação como botão, a consequência no texto | Texto: "Os 3 arquivos serão excluídos permanentemente." Botão: "Excluir" |
| Reticências | Só em um item que pede mais informações antes de agir, ou em um estado em andamento (veja [Caracteres tipográficos](#caracteres-tipográficos)) | "Renomear…" |

- Use a mesma palavra para a mesma coisa em todo lugar (o catálogo define as palavras dos componentes).
- Escreva números como algarismos, com as unidades e os formatos abaixo.

## Formatos

Números, tamanhos e horários são formatados pelos SDKs com regras especificadas, para que sejam lidos da mesma forma em todas as tecnologias:

| O quê | Regra | Exemplo (pt-BR) |
|---|---|---|
| Tamanhos em bytes | [Byte sizes](../../spec/format.md#byte-sizes) | 1,2 GB |
| Números compactos | [Compact numbers](../../spec/format.md#compact-numbers) | 12,3 mil |
| Horários relativos | [Relative times](../../spec/format.md#relative-times) | há 3 minutos |
| Números em um campo | [Numbers in a field](../../spec/format.md#numbers-in-a-field) | 1.234,50 |
| Durações | [Durations](../../spec/format.md#durations) | 1:05 |
| Datas | [Date formats](../../spec/dates.md#date-formats) | 09/11/2026 |
| Horas | [Time format](../../spec/dates.md#time-format), no relógio que o sistema pede | 21:30 |

## Idiomas

- Os componentes falam **inglês** e **português do Brasil**; a localidade do app escolhe o idioma, com recuo para o mesmo idioma em outra região e depois para o inglês ([Locale fallback](../../spec/l10n.md#locale-fallback)).
- Um rótulo que o app passa a um componente sempre prevalece sobre o texto do catálogo.
- Escreva os textos para que possam crescer: o português costuma ser de 20 a 30 % mais longo que o inglês, então não dimensione os controles pelo texto em português nem pelo em inglês; deixe-os se ajustar ao texto.
- Plurais e escolhas fazem parte da mensagem (ICU), nunca montados juntando pedaços: "1 erro no formulário", "3 erros no formulário".

## Caracteres tipográficos

Use os caracteres de verdade, não seus substitutos de teclado:

| Caractere | Uso | Não |
|---|---|---|
| … (reticências, U+2026) | Um comando que precisa de mais informações antes de agir, como "Abrir…", "Exportar…", "Renomear…"; um estado em andamento, como "Carregando mais…"; texto cortado | `...` |
| “ ” e ‘ ’ (aspas curvas) | Citar nomes e palavras em mensagens; ’ como apóstrofo | `"` e `'` |
| – (travessão curto, U+2013) | Intervalos. Sem espaços entre números simples e entre horas: "2020–2026", "páginas 3–8", "9:00–10:30"; com espaços entre dois valores que têm formato próprio, como datas ou as pontas de um controle deslizante: "09/11/2026 – 20/11/2026", "20% – 80%" | `-` |
| — (travessão longo, U+2014) | Uma quebra em uma frase e entre as partes do título de uma janela | `--` |
| × (U+00D7) | Dimensões e multiplicação: "1280 × 800" | `x` |
| − (sinal de menos, U+2212) | Números negativos em tabelas e gráficos | `-` |

- As reticências não vão em um comando que age de imediato, em um item de submenu nem em um placeholder.
- Em português valem as mesmas regras, com as convenções brasileiras para as aspas (“ ”) e a vírgula decimal dos [formatos](#formatos).

## Truncamento

- O texto que não cabe é cortado com reticências, e o texto completo fica disponível em uma tooltip ou ao receber o foco.
- Corte nomes de arquivo e caminhos **no meio**, para que a ponta que os distingue continue visível: "Relatório anual…final.pdf". Corte os outros textos no fim.
- Rótulos, botões e itens de menu NÃO DEVEM ser truncados no tamanho padrão e em nenhum dos dois idiomas; o truncamento é para o conteúdo que o app não controla, como nomes e títulos.

## Títulos de janela

- Uma janela que mostra um documento ou item tem como título o nome dele: "Relatório anual.pdf". Uma janela do app inteiro tem como título o nome do app.
- Quando o título tem mais de uma parte, separe-as com um travessão longo entre espaços, a mais específica primeiro: "Relatório anual.pdf — Editor".
- Nunca mostre o fabricante, a versão ou um caminho no título. Diálogos não têm título de janela; o título deles fica no conteúdo.
- Defina o título mesmo quando a janela desenha a própria barra de título: o sistema o usa no alternador de tarefas e para as tecnologias assistivas.

## Nome e descrição do app

O nome e a descrição aparecem em menus de apps, lançadores e lojas. Escreva-os de modo que se completem: o nome diz qual é o app, o nome genérico diz que tipo de app ele é, e a descrição diz o que ele ajuda a fazer.

| Campo | Regra | Exemplo |
|---|---|---|
| Nome | Só o nome do app, sem palavra descritiva | "Lumen", não "Lumen Editor de fotos" |
| Nome genérico | Que tipo de app é, só a primeira letra maiúscula, sem "app" nem "programa" | "Editor de fotos" |
| Descrição | O que ele ajuda a fazer: começa com um verbo, só a primeira letra maiúscula, sem ponto final, com menos de uns 60 caracteres | "Edite e organize suas fotos" |
| Palavras-chave | Palavras isoladas que as pessoas buscam, em cada idioma que o app suporta | "foto; imagem; fotografia" |

## Como alterar o catálogo

Os textos dos componentes ficam em [`l10n/`](../../l10n/) e são gerados em todo pacote de tokens. Para adicionar ou alterar um, veja [Como alterar um texto](contribuindo.md#como-alterar-um-texto).
