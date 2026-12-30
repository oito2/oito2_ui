# Espaçamento e tamanhos

🌐 **Idioma:** [English](../en/spacing.md) · Português

Valores: [tokens de `spacing`, `density` e `size`](../en/tokens.md#spacing).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../img/guide-shape-spacing-dark-pt-br.svg">
  <img alt="Raio de canto de cada passo nos três arredondamentos e espaço de cada passo nas três densidades" src="../img/guide-shape-spacing-light-pt-br.svg" width="100%">
</picture>

## Grade

Espaçamentos e posições ficam em uma **grade de 4 px**: são múltiplos de 4, com 2 px como único passo mais fino (vãos mínimos, o anel de foco). A maioria dos tamanhos também é múltipla de 4. As exceções vêm das plataformas e do texto: a barra de status (26 px), a barra de progresso linear (6 px), os botões da janela no Windows (46 px de largura), tamanhos de fonte e alturas de linha (como 13, 15, 18 e 22 px) e divisores e contornos de 1 px.

## Espaçamento e densidade

Há dois tipos de espaçamento:

| Tipo | Tokens | Uso |
|---|---|---|
| **Espaçamento por densidade** | `density.<density>.xs` … `xxxl` | O espaçamento interno de componentes e layouts: preenchimentos, vãos entre itens. Segue a densidade |
| **Espaçamento fixo** | `spacing.xxs` … `xxxl`, `spacing.page` | Espaçamento que não deve mudar com a densidade, como o vão entre um ícone e seu rótulo. `spacing.page` (20 px) é o preenchimento padrão ao redor do conteúdo da página |

O usuário escolhe uma de três densidades, vindas do desktop COSMIC:

| Degrau | Compacta | Padrão (default) | Espaçosa |
|---|---|---|---|
| `xs` | 4 | 4 | 8 |
| `sm` | 4 | 8 | 12 |
| `md` | 8 | 12 | 16 |
| `lg` | 8 | 16 | 24 |
| `xl` | 16 | 24 | 32 |
| `xxl` | 24 | 32 | 48 |
| `xxxl` | 32 | 48 | 64 |

- A densidade muda **apenas o espaçamento**: nunca raios, tamanhos de fonte ou alturas de controles.
- O padrão é **padrão** (standard); no COSMIC a densidade segue o sistema, e em plataformas de toque é sempre padrão.
- Um preenchimento de componente dado explicitamente pelo app continua fixo; caso contrário, segue a densidade.
- Itens em diálogos, sheets e menus recuam com espaçamento fixo, `spacing.md` e `spacing.xs`; veja [Diálogos e sheets](layout.md#diálogos-e-sheets).

## Tamanhos

| Tamanho | Token | Valor |
|---|---|---|
| Altura de controle: botões, campos de uma linha, linhas de listas e tabelas | `size.buttonHeight`, `size.touchButtonHeight` | 40 px, com ponteiro e com toque |
| Itens dentro de uma barra de título (ponteiro) | `size.titleBarItemHeight` | 32 px |
| Barra de título | `size.titleBarHeight` | 40 px |
| Barra de status | `size.statusBarHeight` | 26 px |
| Ícone em um controle | `size.iconSize`, `size.iconSizeLarge` | 16 px com ponteiro, 20 px com toque |
| Ícone de um destino de navegação | `size.iconSizeLarge`, `size.iconSizeTouch` | 20 px com ponteiro, 24 px com toque |
| Barra de progresso linear | `size.progressHeight` | 6 px |
| Anel de foco | `size.focusBorderWidth` | 2 px |
| Botões da janela | `size.windowControlSize`, `size.windowsWindowControlWidth` | 24 px; 46 px de largura no Windows |
| Alvo mínimo | `size.minPointerTarget`, `size.minTouchTarget` | 24 px com ponteiro, 48 × 48 px com toque |
| Rail de navegação | `layout.railWidth`, `layout.railWidthLabelled`, `layout.railWidthExpanded` | 64 px só com ícones, 88 px com rótulos abaixo, 240 px estendido |
| Barra lateral | `layout.sidebarWidth`, `layout.sidebarWidthCollapsed` | 220 px, 56 px recolhida |
| Item da barra lateral | `layout.sidebarItemHeight`, `size.minTouchTarget` | 36 px com ponteiro, 48 px com toque |
| Mestre e detalhe | `layout.masterDetailBreakpoint`, `layout.masterPaneSize`, `layout.minPaneSize`, `layout.minPageSize` | Lado a lado a partir de 620 px; lista com 280 px, no mínimo 180 px, página com no mínimo 320 px |
| Divisor de painel movido pelo teclado | `layout.paneResizeStep` | 16 px por tecla de seta |
| Janela compacta | `layout.compactBreakpoint` | Abaixo de 600 px |
| Barra lateral como gaveta | `layout.drawerBreakpoint`, `layout.drawerWidth` | Abaixo de 620 px e no toque; 280 px de largura |
| Sheets | `layout.sheetWidth`, `layout.sheetMaxWidth`, `layout.sheetMinMargin` | Sheet lateral com 360 px, deixando ao menos 48 px da página; sheet inferior com até 640 px |
| Borda de uma coluna de tabela movida pelo teclado | `layout.columnResizeStep` | 8 px por tecla de seta |

- Todo campo de uma linha tem a altura de controle, inclusive o campo de tags.
- O rótulo de um campo fica **acima do campo, fora da sua borda**, no estilo `labelLarge` com um vão igual ao espaçamento `xs` da densidade (4 px na densidade padrão); ele nunca flutua sobre a borda.
- As linhas de listas, árvores e tabelas têm a altura de controle, a menos que um componente precise de mais, para que uma lista mantenha o ritmo dos botões ao redor. A barra lateral é a exceção: seus itens têm 36 px de altura com ponteiro (`layout.sidebarItemHeight`), para que uma navegação longa caiba sem rolagem.
