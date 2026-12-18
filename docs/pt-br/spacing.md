# Espaçamento e tamanhos

🌐 **Idioma:** [English](../en/spacing.md) · Português

Valores: [tokens de `spacing`, `density` e `size`](../en/tokens.md#spacing).

## Grade

Tudo fica em uma **grade de 4 px**: espaçamentos, tamanhos e posições são múltiplos de 4, com 2 px como único passo mais fino (vãos mínimos, o anel de foco).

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

## Tamanhos

| Tamanho | Token | Valor |
|---|---|---|
| Altura de controle: botões, campos de uma linha, linhas de listas e tabelas | `size.buttonHeight`, `size.touchButtonHeight` | 40 px, com ponteiro e com toque |
| Itens dentro de uma barra de título (ponteiro) | `size.titleBarItemHeight` | 32 px |
| Barra de título | `size.titleBarHeight` | 40 px |
| Barra de status | `size.statusBarHeight` | 26 px |
| Ícone em um controle | `size.iconSize`, `size.iconSizeLarge` | 16 px com ponteiro, 20 px com toque |
| Barra de progresso linear | `size.progressHeight` | 6 px |
| Anel de foco | `size.focusBorderWidth` | 2 px |
| Botões da janela | `size.windowControlSize`, `size.windowsWindowControlWidth` | 24 px; 46 px de largura no Windows |
| Alvo mínimo | `size.minPointerTarget`, `size.minTouchTarget` | 24 px com ponteiro, 48 × 48 px com toque |

- Todo campo de uma linha tem a altura de controle, inclusive o campo de tags.
- O rótulo de um campo fica **acima do campo, fora da sua borda**, no estilo `labelLarge` com um vão de 4 px; ele nunca flutua sobre a borda.
- As linhas de listas, árvores e tabelas têm a altura de controle, a menos que um componente precise de mais, para que uma lista mantenha o ritmo dos botões ao redor.
