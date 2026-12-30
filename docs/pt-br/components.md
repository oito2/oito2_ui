# Componentes

🌐 **Idioma:** [English](../en/components.md) · Português

Os componentes do OITO2 UI, por família, com seu status em cada SDK. Um componente segue os [fundamentos](README.md#conteúdo) e as regras de [acessibilidade](accessibility.md) em todo SDK; onde seu comportamento pode ser medido, a coluna **Regras** leva à sua especificação e aos seus vetores de conformidade.

Os controles padrão que todo toolkit tem (botões, campos de texto, diálogos, menus, chips, tooltips) não estão listados: os SDKs estilizam os controles do próprio toolkit com o tema OITO2, então eles seguem os mesmos fundamentos.

Status:

| Marca | Significado |
|---|---|
| ✓ | Disponível no SDK; o pacote é indicado quando não é o principal. O changelog do SDK diz a versão que o acrescentou |
| — | Planejado: o SDK o implementa a caminho do OITO2 UI 1.0 |

SDKs do OITO2 UI para Iced e Svelte serão construídos sobre este produto; seus componentes chegam em versões posteriores deles.


## Ações

| Componente | Finalidade | Regras | Flutter | Iced | Svelte |
|---|---|---|---|---|---|
| Botão de ícone (Icon button) | Um botão quadrado só com um ícone, na altura de controle |  | ✓ | — | — |
| Botão de opção (Option button) | Um botão pequeno com contorno para opções secundárias, como os botões ao lado de uma lista |  | ✓ | — | — |
| Botão dividido (Split button) | Uma ação principal com um menu anexado de ações relacionadas |  | ✓ | — | — |
| Botão ocupado (Busy button) | Mostra um estado de ocupado em qualquer botão sem mudar seu tamanho |  | ✓ | — | — |
| Botão de copiar (Copy button) | Copia um texto para a área de transferência |  | ✓ | — | — |
| Grupo de alternância (Toggle group) | Uma fileira unida de botões que ligam e desligam, como a formatação de texto |  | ✓ | — | — |
| Paleta de comandos (Command palette) | Busca e executa os comandos do app, com seus atalhos | [Shortcut dispatch](../../spec/shortcuts.md#shortcut-dispatch), [Command search](../../spec/search.md#command-search), [Panels over the page](../../spec/adaptation.md#panels-over-the-page) | ✓ | — | — |
| Ajuda de atalhos (Shortcuts help) | Lista e busca os atalhos de teclado do app, por grupo | [Shortcut labels](../../spec/shortcuts.md#shortcut-labels), [Component forms](../../spec/adaptation.md#component-forms) | ✓ | — | — |
| Botão de busca de comandos (Command search button) | O campo que imita um campo de busca e abre a paleta de comandos | [Shortcut labels](../../spec/shortcuts.md#shortcut-labels), [Component forms](../../spec/adaptation.md#component-forms) | ✓ | — | — |
| Rótulo de atalho (Shortcut label) | Mostra um atalho como teclas, na notação da plataforma | [Shortcut labels](../../spec/shortcuts.md#shortcut-labels) | ✓ | — | — |
| Gravador de atalho (Shortcut recorder) | Um campo que grava um atalho de um acorde, como nas configurações de teclado |  | ✓ | — | — |
| Gatilho de download (Download trigger) | Salva um arquivo montado sob demanda |  | ✓ `oito2_ui_files` | — | — |

## Seleção e entrada

| Componente | Finalidade | Regras | Flutter | Iced | Svelte |
|---|---|---|---|---|---|
| Caixa de seleção, botão de seleção (Checkbox, check button) | Uma caixa de seleção, sozinha ou com um rótulo clicável |  | ✓ | — | — |
| Botão de opção única, botão de rádio (Radio, radio button) | Um botão de opção única, sozinho ou com um rótulo clicável |  | ✓ | — | — |
| Interruptor, botão interruptor (Switch, switch button) | Um interruptor, sozinho ou com um rótulo clicável |  | ✓ | — | — |
| Botão de alternância (Toggle button) | Uma linha compacta com um controle de alternância, um título e um subtítulo |  | ✓ | — | — |
| Grupo de segmentos (Segment group) | Escolhas mutuamente exclusivas com um marcador deslizante |  | ✓ | — | — |
| Barra de chips de escolha (Choice chip bar) | Filtros escolhidos em segmentos em pílula conectados | [Sideways scrolling](../../spec/layout.md#sideways-scrolling), [Content that does not fit](../../spec/adaptation.md#content-that-does-not-fit) | ✓ | — | — |
| Controle deslizante, controle deslizante de ângulo (Slider, angle slider) | Um valor em uma trilha; um ângulo em um mostrador |  | ✓ | — | — |
| Controle deslizante de intervalo (Range slider) | Um intervalo entre dois valores em uma trilha, com marcas opcionais |  | ✓ | — | — |
| Avaliação (Rating) | Uma fileira de estrelas |  | ✓ | — | — |
| Disco de cor, seletor de cor (Color disk, color picker) | Uma amostra selecionável; um seletor de cor completo | [Writing a color](../../spec/color.md#writing-a-color), [Reading a color](../../spec/color.md#reading-a-color) | ✓ | — | — |
| Calendário (Calendar) | Uma grade de mês que escolhe uma data ou um intervalo | [Date formats](../../spec/dates.md#date-formats), [Week numbers](../../spec/dates.md#week-numbers) | ✓ | — | — |
| Seletor de data (Date picker) | Um botão com aparência de campo que mostra uma data ou um intervalo e abre um calendário | [Date formats](../../spec/dates.md#date-formats) | ✓ | — | — |
| Entrada de data e hora (Date and time entry) | Um campo de data e um de hora que resultam em um único valor | [Reading a date](../../spec/dates.md#reading-a-date), [reading a time](../../spec/dates.md#reading-a-time) | ✓ | — | — |
| Entrada numérica (Number entry) | Um campo numérico com botões de diminuir e aumentar | [Numbers in a field](../../spec/format.md#numbers-in-a-field), [Reading a number](../../spec/format.md#reading-a-number) | ✓ | — | — |
| Entrada de PIN (PIN entry) | Um código em células de um caractere |  | ✓ | — | — |
| Entrada segmentada (Segmented entry) | Campos curtos unidos por um delimitador, como um endereço IP |  | ✓ | — | — |
| Campo de senha (Password field) | Mostra ou oculta o texto e avisa sobre o Caps Lock; com a estimativa de [força da senha](../../spec/password.md) | [Password strength](../../spec/password.md#password-strength) | ✓ | — | — |
| Campo de busca (Search field) | Um campo com um ícone de busca e um botão de limpar |  | ✓ | — | — |
| Campo de cópia (Copy field) | Um campo só de leitura, como um link ou um token, com um botão de copiar |  | ✓ | — | — |
| Campo de tags (Tags field) | Tags como chips com uma entrada de texto depois delas |  | ✓ | — | — |
| Preenchimento automático (Autocomplete) | Um campo que sugere itens enquanto o usuário digita |  | ✓ | — | — |
| Botão de menu suspenso (Popup menu button) | Um botão com aparência de campo que abre um menu de escolhas |  | ✓ | — | — |
| Seleção (Select) | Um botão de menu suspenso que escolhe um valor de uma coleção, com grupos | [Grouped items](../../spec/collections.md#grouped-items) | ✓ | — | — |
| Rótulo editável (Editable label) | Um rótulo que vira um campo para renomeá-lo no lugar |  | ✓ | — | — |
| Formulário (Form) | Agrupa campos, valida-os e reporta os erros | [Validation](../../spec/forms.md#validation) | ✓ | — | — |
| Resumo de erros do formulário (Form error summary) | Os erros que restam em um formulário, cada um com um link para o seu campo | [Error summary](../../spec/forms.md#error-summary) | ✓ | — | — |
| Rótulo de campo (Field label) | O rótulo de um campo, acima dele e fora da sua borda |  | ✓ | — | — |
| Proteção de alterações não salvas (Unsaved changes guard) | Pergunta antes de sair de uma página com alterações não salvas; seu escopo as acompanha para os trocadores de página | [Alterações não salvas](user-workflow.md#alterações-não-salvas), [Leaving with unsaved changes](../../spec/forms.md#leaving-with-unsaved-changes) | ✓ | — | — |
| Envio de arquivos (File upload) | Uma área de soltar e a lista de arquivos aceitos e recusados | [Accepted types](../../spec/files.md#accepted-types), [Byte sizes](../../spec/format.md#byte-sizes) | ✓ `oito2_ui_files` | — | — |
| Quadro de assinatura (Signature pad) | Uma área para assinar com ponteiro, dedo ou caneta |  | ✓ `oito2_ui_extras` | — | — |
| Recortador de imagem (Image cropper) | Amplia, move, gira e recorta uma imagem |  | ✓ `oito2_ui_extras` | — | — |

## Navegação

| Componente | Finalidade | Regras | Flutter | Iced | Svelte |
|---|---|---|---|---|---|
| Página de navegação (Navigation page) | Navegação de nível superior que se adapta à largura e à entrada | [Navigation style](../../spec/layout.md#navigation-style) | ✓ | — | — |
| Botão voltar (Back button) | O botão de ícone que volta para a página anterior |  | ✓ | — | — |
| Rail de navegação (Navigation rail) | Uma barra vertical de destinos: compacta, com rótulos ou estendida | [Navigation style](../../spec/layout.md#navigation-style) | ✓ | — | — |
| Barra lateral (Sidebar) | A barra lateral do layout moldura e ilhas, com seções | [Component forms](../../spec/adaptation.md#component-forms) | ✓ | — | — |
| Botão da barra lateral (Sidebar toggle button) | Oculta e mostra a barra lateral, no início da barra da moldura |  | ✓ | — | — |
| Seletor de conta (Account switcher) | A conta atual com um menu para trocar para outra | [Component forms](../../spec/adaptation.md#component-forms) | ✓ | — | — |
| Barra de menus (Menu bar) | O menu de texto clássico de um app | [Component forms](../../spec/adaptation.md#component-forms) | ✓ | — | — |
| Menu de contexto (Context menu) | Um menu aberto por clique secundário, toque longo, Shift+F10 ou a tecla de menu |  | ✓ | — | — |
| Barra de abas, abas verticais (Tab bar, vertical tabs) | Abas com um marcador arredondado; abas ao lado do seu conteúdo | [Sideways scrolling](../../spec/layout.md#sideways-scrolling), [Content that does not fit](../../spec/adaptation.md#content-that-does-not-fit) | ✓ | — | — |
| Breadcrumb | Um caminho da raiz até a localização atual | [Recolhimento do breadcrumb](../../spec/widgets.md#breadcrumb-collapse) | ✓ | — | — |
| Paginação (Pagination) | Botões de anterior, próximo e número de página | [Pagination items](../../spec/widgets.md#pagination-items), [Component forms](../../spec/adaptation.md#component-forms) | ✓ | — | — |
| Indicador de página (Page indicator) | Pontos para a página atual de um carrossel | [Content that does not fit](../../spec/adaptation.md#content-that-does-not-fit) | ✓ | — | — |
| Etapas (Steps) | Um indicador de etapas com o conteúdo da etapa atual | [Content that does not fit](../../spec/adaptation.md#content-that-does-not-fit) | ✓ | — | — |
| Índice (Table of contents) | As seções de uma página, acompanhando a rolagem |  | ✓ | — | — |
| Menu de navegação (Navigation menu) | Um menu de cabeçalho no estilo de sites, com painéis suspensos |  | ✓ `oito2_ui_extras` | — | — |

## Layout e contêineres

| Componente | Finalidade | Regras | Flutter | Iced | Svelte |
|---|---|---|---|---|---|
| Ilha (Island) | Um cartão de conteúdo sobre a moldura |  | ✓ | — | — |
| Seção (Section) | Um grupo de conteúdo com título em um contêiner com borda |  | ✓ | — | — |
| Cabeçalho de página (Page header) | O título de uma página dentro de uma ilha, com um subtítulo e ações |  | ✓ | — | — |
| Grupo de preferências, linha de preferências (Preferences group, preferences row) | Uma lista com título de linhas de configuração, cada uma com seu controle no fim | [Content that does not fit](../../spec/adaptation.md#content-that-does-not-fit) | ✓ | — | — |
| Contêiner com borda (Border container) | Um contêiner com uma borda fina |  | ✓ | — | — |
| Contêiner selecionável (Selectable container) | Um contêiner que pode ser selecionado, como em uma grade de escolhas |  | ✓ | — | — |
| Expansível, painel de expansão (Expandable, expansion panel) | Um cabeçalho que mostra ou oculta conteúdo; um acordeão com borda |  | ✓ | — | — |
| Tile, tile de lista (Tile, list tile) | Uma linha com widgets à frente e ao final, para listas e configurações |  | ✓ | — | — |
| Lista de propriedades (Property list) | Rótulos e valores em duas colunas alinhadas | [Component forms](../../spec/adaptation.md#component-forms) | ✓ | — | — |
| Vista dividida, divisor (Paned view, splitter) | Um painel e uma página; painéis com divisores arrastáveis | [Pane size](../../spec/layout.md#pane-size), [Dragging a divider](../../spec/layout.md#dragging-a-divider) | ✓ | — | — |
| Página mestre e detalhe (Master and detail page) | Uma lista ao lado da página do item selecionado | [Master-detail](../../spec/layout.md#master-detail) | ✓ | — | — |
| Área de rolagem (Scroll area) | Uma caixa rolável com as barras de rolagem do tema |  | ✓ | — | — |
| Sombra de fim de rolagem (Scroll undershoot) | Uma sombra suave nas bordas enquanto há mais a rolar | [Sideways scrolling](../../spec/layout.md#sideways-scrolling) | ✓ | — | — |
| Painel flutuante (Floating panel) | Uma janela não modal dentro do app, como um inspetor | [Panels over the page](../../spec/adaptation.md#panels-over-the-page) | ✓ | — | — |
| Banner | Um cartão clicável que promove conteúdo |  | ✓ | — | — |
| Carrossel (Carousel) | Páginas mostradas uma de cada vez, com botões de anterior e próximo |  | ✓ | — | — |
| Arrastável (Draggable) | Um widget movido com o ponteiro ou as setas do teclado |  | ✓ | — | — |
| Marca-d'água, corte diagonal (Watermark, diagonal clip) | Auxiliares decorativos: uma marca discreta atrás do conteúdo; um corte diagonal |  | ✓ | — | — |

## Janela

| Componente | Finalidade | Regras | Flutter | Iced | Svelte |
|---|---|---|---|---|---|
| Barra de título, barra de título da janela (Title bar, window title bar) | A barra do app com os botões da janela na disposição do sistema | [Window](../../spec/window.md) | ✓ | — | — |
| Barra de cabeçalho (Header bar) | Uma barra de título que abriga os controles do app, como nos apps GNOME | [Component forms](../../spec/adaptation.md#component-forms) | ✓ | — | — |
| Barra de título do diálogo (Dialog title bar) | O título de um diálogo e seu botão de fechar |  | ✓ | — | — |
| Barra de status (Status bar) | A barra ao longo da base da janela | [Content that does not fit](../../spec/adaptation.md#content-that-does-not-fit) | ✓ | — | — |
| Bordas de redimensionamento (Window resize edges) | Bordas e cantos invisíveis de redimensionamento para uma janela sem decorações do sistema |  | ✓ | — | — |
| Painel de aparência (Appearance panel) | O estilo, o contraste, o acento, o arredondamento, a densidade e a decoração do usuário | [Platform](../../spec/platform.md) | ✓ | — | — |

## Listas e dados

| Componente | Finalidade | Regras | Flutter | Iced | Svelte |
|---|---|---|---|---|---|
| Caixa de lista (List box) | Uma lista da qual o usuário seleciona | [Grouped items](../../spec/collections.md#grouped-items), [Double click](../../spec/collections.md#double-click), [Reordering](../../spec/collections.md#reordering) | ✓ | — | — |
| Lista virtual (Virtual list) | Uma lista de milhares de itens que constrói apenas as linhas visíveis | [Grouped items](../../spec/collections.md#grouped-items), [Moving by pages](../../spec/collections.md#moving-by-pages), [Double click](../../spec/collections.md#double-click), [Reordering](../../spec/collections.md#reordering) | ✓ | — | — |
| Lista assíncrona (Async list) | Carrega os itens de uma lista página por página | [Loading by pages](../../spec/collections.md#loading-by-pages) | ✓ | — | — |
| Tabela de dados (Data table) | Uma tabela ordenável com colunas fixas e flexíveis | [Ciclo de ordenação da tabela](../../spec/widgets.md#table-sort-cycle), [larguras das colunas](../../spec/widgets.md#table-column-widths), [Double click](../../spec/collections.md#double-click), [Table columns](../../spec/widgets.md#table-columns) | ✓ | — | — |
| Vista em árvore (Tree view) | Uma árvore com nós abertos, selecionados e marcados | [Double click](../../spec/collections.md#double-click), [Reordering](../../spec/collections.md#reordering) | ✓ | — | — |
| Vista em árvore de JSON (JSON tree view) | Uma árvore de JSON decodificado nas cores de sintaxe |  | ✓ | — | — |
| Grade de agenda semanal (Week schedule grid) | Uma semana de intervalos de tempo, um valor por intervalo | [Índice da agenda semanal](../../spec/widgets.md#week-schedule-index), [Content that does not fit](../../spec/adaptation.md#content-that-does-not-fit) | ✓ | — | — |
| Sparkline | Um pequeno gráfico estático de uma série | [Estatísticas do sparkline](../../spec/widgets.md#sparkline-statistics) | ✓ | — | — |
| Barra de uso (Usage bar) | Quanto de uma cota está em uso | [Barra de uso](../../spec/widgets.md#usage-bar) | ✓ | — | — |

## Feedback

| Componente | Finalidade | Regras | Flutter | Iced | Svelte |
|---|---|---|---|---|---|
| Alerta (Alert) | Uma mensagem em linha sobre uma página ou tarefa, com o tom do seu tipo | [Pilha de alertas](../../spec/widgets.md#alert-stack) | ✓ | — | — |
| Caixa de informação (Info box) | Uma caixa de mensagem com o tom do seu tipo | [Severidade da informação](../../spec/widgets.md#information-severity) | ✓ | — | — |
| Selo de estado (Status badge) | Um pequeno rótulo tingido pelo seu tipo, para o estado de um item ([selos](feedback.md#selos)) |  | ✓ | — | — |
| Pílula de status (Status pill) | Um rótulo compacto para o estado de um item |  | ✓ | — | — |
| Página de status (Status page) | Uma mensagem centralizada para uma página vazia ou com falha | [Content that does not fit](../../spec/adaptation.md#content-that-does-not-fit) | ✓ | — | — |
| Indicador de progresso (Progress indicator) | Progresso linear ou circular |  | ✓ | — | — |
| Skeleton | Formas provisórias enquanto o conteúdo carrega |  | ✓ | — | — |
| Troca de skeleton (Skeleton switcher) | Mostra um skeleton enquanto carrega e depois esmaece para o conteúdo |  | ✓ | — | — |
| Toasts | Mensagens curtas sobre o app, com ações opcionais | [Panels over the page](../../spec/adaptation.md#panels-over-the-page) | ✓ | — | — |
| Tour | Um tour guiado que destaca partes da janela | [Tour card](../../spec/widgets.md#tour-card) | ✓ | — | — |

## Sobreposições

| Componente | Finalidade | Regras | Flutter | Iced | Svelte |
|---|---|---|---|---|---|
| Popover | Um painel não modal ancorado a um controle | [Panels over the page](../../spec/adaptation.md#panels-over-the-page) | ✓ | — | — |
| Hover card | Detalhe extra sobre um elemento enquanto o ponteiro repousa nele | [Panels over the page](../../spec/adaptation.md#panels-over-the-page) | ✓ | — | — |
| Sheet | Um painel que desliza a partir de uma borda | [Sheet size](../../spec/adaptation.md#sheet-size) | ✓ | — | — |

## Texto, código e mídia

| Componente | Finalidade | Regras | Flutter | Iced | Svelte |
|---|---|---|---|---|---|
| Texto destacado (Highlighted text) | Texto com as ocorrências de uma busca enfatizadas | [Matches in a text](../../spec/search.md#matches-in-a-text) | ✓ | — | — |
| Marquee | Rola um texto que não cabe |  | ✓ | — | — |
| Texto de cronômetro (Timer text) | Uma contagem regressiva ou cronômetro em algarismos tabulares | [Durations](../../spec/format.md#durations) | ✓ | — | — |
| Bloco de código (Code block) | Código destacado somente leitura com um botão de copiar | [Destaque de sintaxe](../../spec/syntax.md) | ✓ `oito2_ui_syntax` | — | — |
| Editor de código (Code editor) | Um campo de código editável com números de linha e marcadores |  | ✓ `oito2_ui_code_editor` | — | — |
| Código QR (QR code) | Um código QR com a zona silenciosa padrão | [Códigos QR](../../spec/qr.md) | ✓ | — | — |
| Avatar | Uma imagem, iniciais ou um ícone para uma pessoa ou coisa | [Avatar fallback](../../spec/widgets.md#avatar-fallback) | ✓ | — | — |
| Grupo de avatares (Avatar group) | Avatares sobrepostos, com uma bolha "+N" para o resto |  | ✓ | — | — |
| Ícone provisório (Placeholder icon) | Um quadrado decorativo para uma imagem ausente |  | ✓ | — | — |
| Ícone animado, alternância (Animated icon, swap) | Um ícone animado desenhado; uma alternância animada entre dois estados |  | ✓ | — | — |
| Borda de foco (Focus border) | Desenha o anel de foco ao redor de um grupo de widgets |  | ✓ | — | — |

## Como propor um componente

Um novo componente começa como uma issue que descreve a necessidade, o componente existente a partir do qual ele não pode ser construído e seu comportamento com ponteiro, toque e teclado. Depois de aceito, ele é adicionado aqui com seu status, e toda regra que possa ser medida vai para a [especificação de comportamento](../../spec/README.md) com vetores de conformidade.
