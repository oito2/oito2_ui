# Forma

🌐 **Idioma:** [English](../en/shape.md) · Português

Os cantos são generosos por padrão, seguindo a escala de raios do desktop COSMIC. O usuário escolhe um de três níveis de arredondamento; no COSMIC o nível segue a configuração do sistema.

Valores: [tokens de `radius`](../en/tokens.md#radius).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../img/guide-shape-spacing-dark-pt-br.svg">
  <img alt="Raio de canto de cada passo nos três arredondamentos e espaço de cada passo nas três densidades" src="../img/guide-shape-spacing-light-pt-br.svg" width="100%">
</picture>

## Degraus de raio

| Degrau | Usado por | Arredondado (padrão) | Levemente arredondado | Quadrado |
|---|---|---|---|---|
| `xs` | Caixas de seleção; menus e listas suspensas, com seus itens | 4 | 2 | 2 |
| `s` | Campos de texto (inclusive o campo de busca), itens de navegação e da barra lateral, chips, tooltips, ilhas | 8 | 8 | 2 |
| `m` | Cartões, popovers, diálogos, sheets | 16 | 8 | 2 |
| `l` | Grandes superfícies do app | 32 | 8 | 2 |
| `full` | Botões, o botão de busca de comandos, selos | pílula | 8 | 2 |

- Os componentes escolhem um **degrau**, nunca um número: o nível transforma o degrau em um raio. Um componente personalizado DEVE fazer o mesmo, para seguir a escolha do usuário.
- O nível padrão é **arredondado** em toda parte, exceto no COSMIC, onde segue o sistema.
- Formas aninhadas mantêm seu próprio degrau: um item de lista com o raio `s` dentro de um cartão com o raio `m`.
