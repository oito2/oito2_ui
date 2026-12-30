# Adaptação

🌐 **Idioma:** [English](../en/adaptation.md) · Português

Um único layout serve a um celular, a um tablet e a uma janela de desktop. Os componentes se adaptam ao **espaço que recebem** e à **entrada primária** da plataforma, não ao tamanho da tela.

## Ponteiro e toque

A entrada primária vem da plataforma: toque no Android e no iOS (nativo ou em um navegador), ponteiro no Linux, Windows e macOS (nativo ou em um navegador).

| | Ponteiro | Toque |
|---|---|---|
| Altura de controle | 40 px; 32 px dentro de uma barra de título | 40 px |
| Ícones em controles | 16 px | 20 px |
| Ícones de navegação | 20 px (`size.iconSizeLarge`) | 24 px (`size.iconSizeTouch`) |
| Espaçamento interno | A densidade que o usuário ou o sistema escolhe | Sempre padrão |
| Alvo | O próprio controle, com pelo menos 24 px | Pelo menos 48 × 48 px ao redor do controle ([Tap target](../../spec/layout.md#tap-target)) |
| Hover | Estados de hover e hover cards | Sem hover; os hover cards abrem com um toque longo |

## Larguras

Cada componente mede a própria largura, então também se adapta dentro de um painel dividido ou de um diálogo. A navegação segue a regra [Navigation style](../../spec/layout.md#navigation-style).

| Largura disponível | Navegação (ponteiro) | Navegação (toque) |
|---|---|---|
| Abaixo de 600 px | Rail compacto, 64 px (`layout.railWidth`): ícones, rótulos como tooltips | Barra de navegação inferior (com um destino só, o rail compacto) |
| A partir de 600 px | Rail com rótulos, 88 px (`layout.railWidthLabelled`): rótulos pequenos abaixo dos ícones | Rail com rótulos |
| A partir de uma largura escolhida pelo app (nenhuma por padrão) | Rail estendido, 240 px (`layout.railWidthExpanded`): rótulos ao lado dos ícones | Rail estendido |

No [layout moldura e ilhas](layout.md#moldura-e-ilhas), janelas estreitas e o toque mudam as peças:

| Peça | Janela estreita ou toque |
|---|---|
| Barra lateral | Uma gaveta sobre o conteúdo, com 280 px (`layout.drawerWidth`), aberta pelo botão da barra lateral (abaixo de 620 px, `layout.drawerBreakpoint`, e no toque) |
| Menu de texto | Um botão de menu (abaixo de 600 px, `layout.compactBreakpoint`, e no toque) |
| Busca de comandos | Um botão de ícone de busca (no toque, ou quando há pouco espaço) |
| Ilha de conteúdo | Ocupa toda a largura |
| Painel de contexto | Uma sheet, ou oculto |
| Barra de status | Oculta |
| Mestre e detalhe | Empilhados abaixo de 620 px (`layout.masterDetailBreakpoint`): a lista, depois a página do item |

Uma janela estreita, aqui, é a que tem menos de 620 px, a largura em que a barra lateral e a página mestre e detalhe mudam juntas.

Os outros componentes mudam por conta própria:

| Componente | Com pouco espaço |
|---|---|
| Barra de cabeçalho | No toque, abaixo de 600 px (`layout.compactBreakpoint`), as ações do final vão para uma barra inferior, ao alcance do polegar |
| Paginação | Abaixo de 420 px (`layout.paginationCompactWidth`), ou quando os botões de página não cabem, "Página 3 de 10" entre os botões de anterior e próxima |
| Lista de propriedades | Abaixo de 360 px (`layout.propertyListStackedWidth`), cada rótulo acima do seu valor |
| Troca de conta | Abaixo de 160 px (`layout.accountSwitcherCompactWidth`), só o avatar |
| Ajuda de atalhos | Abaixo de 600 px (`layout.compactBreakpoint`), uma coluna |
| Paleta de comandos, ajuda de atalhos | Abaixo de 600 px, a largura da janela menos 12 px de cada lado |
| Sheet lateral | 360 px (`layout.sheetWidth`), sempre com pelo menos 48 px da página à vista (`layout.sheetMinMargin`) |
| Sheet inferior | A largura da janela, até 640 px (`layout.sheetMaxWidth`), e até 90% da altura dela |
| Abas, chips, tabelas | Rolam para os lados; nada é espremido nem cortado |

- Mudar de forma mantém o estado: a página, a seleção e os valores continuam, e o que uma forma deixa de fora continua ao alcance em um menu, uma tooltip ou uma gaveta.
- Teste cada página com 360, 600, 620 e 1200 px, e na maior escala de texto.

As regras exatas, com os outros componentes: [Adaptive components](../../spec/adaptation.md) (em inglês).

## Integração com o desktop

Um app OITO2 lê as configurações do sistema e as mantém sincronizadas enquanto executa:

| Configuração | Fonte |
|---|---|
| Estilo claro ou escuro, alto contraste | A preferência do sistema |
| Cor de acento | O acento do sistema, só quando o app ou o usuário o ativa (desativado por padrão) |
| Arredondamento e densidade | COSMIC; nos demais, os padrões (arredondado, padrão) |
| Disposição e estilo dos botões da janela | As configurações do desktop (GNOME, KDE, Xfce, Cinnamon, MATE…); convenções do Windows e do macOS |
| Movimento reduzido, escala de texto | As preferências de acessibilidade do sistema |

- As **escolhas do usuário no app prevalecem** sobre o sistema: um app DEVERIA oferecer um painel de aparência com estilo, contraste, acento, arredondamento, densidade e decoração da janela, em que cada item também pode seguir o sistema.
- A detecção e as fontes estão especificadas em [Platform and system settings](../../spec/platform.md).

## Direção de leitura

Os layouts se espelham em idiomas da direita para a esquerda: "início" e "fim" substituem esquerda e direita, a navegação fica no lado do início, e os ícones direcionais (chevrons, voltar, avançar) apontam na direção da leitura.
