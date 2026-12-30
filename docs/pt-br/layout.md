# Layout

🌐 **Idioma:** [English](../en/layout.md) · Português

## Moldura e ilhas

O layout recomendado de um app OITO2 coloca o conteúdo em **ilhas sobre uma moldura**. Ele não é obrigatório, e os componentes funcionam em qualquer layout, mas os apps que o usam parecem uma só família. Os SDKs fornecem as peças; o app as organiza. Um esqueleto de app pronto é um projeto separado, planejado para depois do OITO2 UI 1.0.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../img/guide-layout-dark-pt-br.svg">
  <img alt="O layout de moldura e ilhas: barra, barra lateral, ilha de conteúdo, painel de contexto e barra de status" src="../img/guide-layout-light-pt-br.svg" width="100%">
</picture>

| Peça | Regras |
|---|---|
| **Moldura** | O fundo da janela atrás de tudo, na cor `frame` do esquema: mais acinzentada que as ilhas em um esquema claro, mais escura que elas em um esquema escuro |
| **Barra** | Largura total, na cor da moldura, com 40 px de altura (`size.titleBarHeight`). A partir do lado do início: o botão que recolhe a barra lateral, o menu de texto clássico (Arquivo, Editar, Exibir…), o campo de busca no meio que abre a paleta de comandos (com a dica Ctrl+K), depois as ações e os botões da janela como ícones. Sem título de janela |
| **Barra lateral** | Sobre a moldura, sem cartão e sem transparência. 220 px de largura (`layout.sidebarWidth`), 56 px recolhida (`layout.sidebarWidthCollapsed`). No topo: a marca ou o espaço de trabalho; ações como itens (busca, novo); seções com um título pequeno, recolhíveis e com um "+" opcional; contadores e badges opcionais; itens de 36 px de altura com ponteiro (`layout.sidebarItemHeight`) e 48 px com toque; o item selecionado sobre `chrome.selection`, com o texto em `chrome.onSelection` (veja [Cor](color.md#superfícies-da-janela)); divisores entre grupos; um rodapé fixo (configurações, lixeira) |
| **Ilha de conteúdo** | Um cartão com a cor `island` e o raio `s`, separado da moldura pelo vão `density.*.sm`. No alto contraste, tem uma borda de 1 px em `chrome.islandOutline` |
| **Cabeçalho da página** | Dentro da ilha: um título grande com um subtítulo (uma data, uma contagem); no lado do fim, controles em pílula (hoje, ‹ ›, filtro, alternância de visão). Os botões de voltar e avançar e o breadcrumb, quando existem, também ficam dentro da ilha |
| **Painel de contexto** | Opcional, no lado do fim, de 260 a 280 px, também uma ilha; recolhível |
| **Barra de status** | Opcional, ao longo da base, com 26 px de altura (`size.statusBarHeight`), na cor da moldura: o estado no lado do início, os detalhes (posição, contagens) no lado do fim |

Tags e estados dentro das ilhas são pílulas coloridas suaves. Os toasts flutuam sobre o conteúdo.

## Painéis

- **Mestre e detalhe:** uma lista ao lado da página do item selecionado. O painel da lista começa com 280 px (`layout.masterPaneSize`), nunca fica mais estreito que 180 px (`layout.minPaneSize`) e sempre deixa pelo menos 320 px para a página (`layout.minPageSize`). Abaixo de 620 px (`layout.masterDetailBreakpoint`) de largura disponível, a lista ocupa a área e abrir um item empilha sua página. As regras exatas são [Master-detail](../../spec/layout.md#master-detail) e [Pane size](../../spec/layout.md#pane-size).
- **Painéis divididos:** dois ou mais painéis com um divisor de 1 px arrastável. Um divisor com foco se move com as setas (16 px por passo); Enter, Space ou um clique duplo recolhe e restaura um painel recolhível. Um painel recolhido mantém seu estado e tamanho.
- **Tabelas:** as colunas são fixas ou flexíveis com uma largura mínima. Quando as colunas não cabem, a tabela rola para os lados em vez de espremer as células. Uma coluna redimensionável nunca fica mais estreita que 32 px, e sua borda com foco se move com as setas (8 px por passo). O usuário pode ocultar e mover colunas onde o app permite, pelo menu do cabeçalho ([Table columns](../../spec/widgets.md#table-columns)).

## Decorações da janela

Uma janela de desktop é decorada pelo app (**do lado do cliente**, CSD) ou pelo sistema (**do lado do servidor**, SSD). Por padrão a escolha é automática, para que o app se pareça com os outros apps do desktop:

| Plataforma ou desktop | Decoração automática |
|---|---|
| Windows, macOS | Do lado do cliente (no macOS os botões nativos permanecem, sobre a barra do app) |
| GNOME, COSMIC, KDE Plasma, Budgie, Pantheon | Do lado do cliente |
| Cinnamon, Xfce, MATE, LXQt, Unity, gerenciadores de janelas em mosaico, desktops desconhecidos | Do lado do servidor |

- O usuário PODE alternar entre automática, do lado do cliente e do lado do servidor nas configurações de aparência do app; a escolha prevalece sobre a detecção.
- Com decorações do lado do cliente, a barra contém os botões da janela, na disposição e no estilo de botões do sistema, e move a janela quando arrastada.
- Com decorações do lado do servidor, **a barra permanece**, sem os botões da janela, como uma barra de ferramentas abaixo da barra de título do sistema.

As regras exatas estão em [Window](../../spec/window.md).

## Diálogos e sheets

- Um diálogo é centralizado, com o raio `m`, e suas ações no canto inferior do fim: a ação primária por último. Ele PODE ter uma barra de título de diálogo com um botão de fechar; uma confirmação, como o diálogo de alterações não salvas, tem só seu título e sua mensagem.
- Uma sheet desliza a partir da borda do início, do fim ou da base para uma tarefa que precisa de mais espaço que um diálogo, ou para um painel que fica ao lado da página.
- Use um popover, não um diálogo, para um formulário curto ou um seletor ancorado a um controle.
- **Recuo dos itens:** itens listados em um diálogo ou em uma sheet, como os resultados da paleta de comandos, recuam `spacing.md` (12 px) dos dois lados e usam o raio `s`, alinhados ao campo de busca acima deles. Itens de menu recuam `spacing.xs` (4 px), com o raio `s`, para que o menu não fique largo demais. Os fundos de hover, foco e seleção nunca tocam a borda da superfície.
