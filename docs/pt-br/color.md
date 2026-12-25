# Cor

🌐 **Idioma:** [English](../en/color.md) · Português

A cor no OITO2 UI é fria e discreta: neutros com tom de ardósia sustentam a interface, um acento marca o que pode ser feito e as cores de status reportam estado. Toda cor de texto é medida contra as superfícies em que aparece.

Valores: [tokens de `color`](../en/tokens.md#color). Regras para montar um esquema completo: [Esquemas de cores](../../spec/schemes.md) e [Cor e contraste](../../spec/color.md).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../img/guide-color-dark-pt-br.svg">
  <img alt="As cores do tema: os seis acentos, as superfícies e textos neutros e as cores de status" src="../img/guide-color-light-pt-br.svg" width="100%">
</picture>

## Acentos

O acento é a única cor de interação: o botão primário, a seleção, o anel de foco, os links e os estados ativos.

| Acento | Token | Uso |
|---|---|---|
| Azul | `color.accent.blue` | A cor de ação da marca e o acento **padrão** |
| Ciano | `color.accent.cyan` | O azul secundário da marca |
| Verde, laranja, roxo, rosa | `color.accent.green`, `.orange`, `.purple`, `.pink` | As cores das áreas da marca, oferecidas como acentos |

- O usuário PODE escolher qualquer um dos seis acentos; um app DEVERIA oferecê-los nas configurações de aparência.
- Um app PODE seguir a cor de acento do sistema (portal, KDE, GNOME, Windows, macOS, Android). Isso vem desativado: o azul da marca é o padrão.
- Um acento nunca reporta estado: um acento verde não significa sucesso.
- Com o acento verde, rosa ou laranja, o acento fica perto da cor de sucesso, de erro ou de aviso (verde e sucesso são quase a mesma cor). Um status DEVE então ser reconhecido pelo ícone e pela palavra, nunca pela cor, como [Acessibilidade](accessibility.md) já exige.

O acento bruto não é usado como está. Preenchido com texto branco, o azul da marca `#008CFF` dá apenas 3,39:1, então o preenchimento (`primary`) é escurecido até que o texto branco atinja a meta de texto, e o texto na cor de acento (`primaryText`) é ajustado contra cada superfície. Os dois ajustes só mudam a luminosidade e mantêm o matiz, então o acento continua reconhecível.

## Neutros

As superfícies neutras têm tom de ardósia, nunca cinza puro. Cada estilo tem seu próprio conjunto, de `surface` a `surfaceContainerHighest`, além da barra de título, do texto (`onSurface`, `onSurfaceVariant`) e dos contornos (`outline`, `outlineVariant`).

| Estilo | Base | Texto |
|---|---|---|
| Claro | Superfícies brancas, com contêineres ficando um pouco mais escuros conforme a ênfase | `onSurface` azul-noite, `onSurfaceVariant` ardósia |
| Escuro | Superfícies grafite, com contêineres ficando mais claros conforme a ênfase | `onSurface` quase branco, `onSurfaceVariant` ardósia clara |

Os neutros são as cores da marca: Noite `#0B1520` (`onSurface` claro), Ardósia `#3B5466` (`onSurfaceVariant` claro), Off `#F5F7F8` (`surfaceContainer` e barra de título claros, `onSurface` escuro), Grafite `#202428` (`surface` escuro) e as neutras da marca `#8796A4` e `#B9C4CE` (`outline` e `onSurfaceVariant` escuros). As descrições dos tokens dizem o nome de cada uma.

Use os degraus de contêiner para criar camadas: um contêiner um degrau acima fica visualmente sobre o que está abaixo dele. Use `outlineVariant` para divisores finos e `outline` para bordas que precisam ser vistas, como a borda de um campo.

## Superfícies da janela

Além dos degraus neutros, um esquema tem as superfícies da janela, as cores `chrome`: `background`, `sidebar`, `mainbar`, `titleBar`, `dialog` e as duas cores do [layout moldura e ilhas](layout.md#moldura-e-ilhas), `frame` e `island`. A moldura é sempre a mais escura das duas em um esquema escuro e a mais acinzentada em um esquema claro, para que as ilhas se destaquem nos dois.

- **Seleção:** o item selecionado de uma barra lateral, de uma barra de navegação ou de um trilho fica sobre `chrome.selection`, a cor de texto do acento a `opacity.selected` sobre a moldura, e seu texto e seu ícone usam `chrome.onSelection`, que atinge a meta de texto sobre ela (7:1 no alto contraste). Listas, árvores, tabelas, opções de select e resultados da paleta de comandos selecionam do mesmo jeito sobre o próprio fundo (uma ilha, uma superfície, um diálogo ou um menu), com o rótulo no peso de ênfase. Um item de menu não tem cor de seleção: um check ou uma marca de rádio mostra que ele está marcado.
- **Foco sobre a seleção:** a camada de foco é a mesma cor de texto do acento a `opacity.focus`, então um item selecionado com o foco do teclado fica sobre as duas camadas, cerca de 23% do acento, e seu texto ganha uma cor própria, que atinge a meta de texto ali.
- **Contorno da ilha:** no alto contraste, as ilhas ganham uma borda de 1 px em `chrome.islandOutline`, o `outline` do esquema, porque a moldura e as ilhas são próximas demais em luminosidade para serem distinguidas (cerca de 1,1:1). No nível normal, `chrome.islandOutline` é a própria cor da ilha e nenhuma borda aparece.

As regras exatas: [Esquemas de cores](../../spec/schemes.md#assembly-selection-and-island-outline) e [Selection](../../spec/schemes.md#selection) (em inglês).

## Estados e opacidade

Os controles mostram seu estado com uma camada da cor do conteúdo sobre o fundo, e esmaecem quando desabilitados. Valores: [tokens `opacity`](../en/tokens.md#opacity).

| Estado | Token | Valor |
|---|---|---|
| Sob o ponteiro | `opacity.hover` | 0,08 |
| Foco do teclado | `opacity.focus` | 0,12, mais o anel de foco nos controles; itens de coleção mostram só a camada, e também o anel no alto contraste ([Focus](../../spec/focus.md), em inglês) |
| Pressionado | `opacity.pressed` | 0,12 |
| Selecionado | `opacity.selected` | 0,12 |
| Texto e ícones desabilitados | `opacity.disabledContent` | 0,38 da cor do conteúdo |
| Widget desabilitado, esmaecido como uma peça só | `opacity.disabled` | 0,5 |
| Conteúdo atrás de um modal, de um passo do tour ou fora de uma área de recorte | `opacity.scrim` | 0,5 de preto |
| Barra de título de uma janela sem foco | `opacity.inactiveWindow` | 0,7 |

- Um controle esmaece seu texto e seus ícones com `opacity.disabledContent`; um widget composto (um grupo de botões, um grupo de segmentos, uma área de soltar) esmaece como uma peça só com `opacity.disabled`.

## Cores de status

| Status | Token (claro / escuro) | Uso |
|---|---|---|
| Sucesso | `color.status.<style>.success` | Uma tarefa concluída com êxito, um valor válido |
| Aviso | `color.status.<style>.warning` | Algo precisa de atenção, mas nada falhou |
| Erro | `color.status.<style>.error` | Algo falhou ou um valor é inválido |
| Informação | `color.status.<style>.info` | Informação neutra |
| Link | `color.status.<style>.link` | Links onde não há acento |

- Os links seguem o acento: num esquema, usam `semantic.link`, a cor de texto do acento. O token `link` é a cor do link só onde não há acento, e é igual à informação.
- Com o acento azul padrão, informação, links e acento têm o mesmo matiz; uma mensagem de informação se distingue pelo ícone e pela palavra.

- As cores de status são seguras para texto nas superfícies do seu estilo. Use-as em texto e ícones, e como um tom suave atrás de uma mensagem em linha (alerta, caixa de informação, pílula de status).
- Nunca use uma cor de status só como decoração, e nunca dependa só da cor: combine-a com um ícone ou uma palavra (veja [Acessibilidade](accessibility.md)).

## Claro, escuro e alto contraste

Todo esquema existe em quatro variantes: claro e escuro, cada um no nível normal e no de alto contraste.

| Meta | Normal | Alto contraste |
|---|---|---|
| Texto sobre qualquer superfície | 4,5:1 (WCAG AA) | 7:1 (WCAG AAA) |
| Não textual (contornos, ícones que carregam significado) | 3:1 | 4,5:1 |

- O estilo (claro, escuro ou do sistema) e o nível de contraste DEVERIAM seguir o sistema, a menos que o usuário escolha outra coisa.
- As cores são ajustadas, não substituídas: quando uma cor não atinge sua meta, sua luminosidade se move até atingi-la, escurecendo primeiro.

## Cores de sintaxe

O código é destacado com onze papéis (`foreground`, `comment`, `keyword`, `string`, `number`, `function`, `type`, `tag`, `attribute`, `constant`, `invalid`), a partir dos tokens `color.syntax.<style>.*` e verificados quanto ao contraste como texto. Palavras-chave, strings, números, funções, tipos e constantes usam as cores da marca (roxo, verde, laranja, azul, ciano e rosa); comentários, tags, atributos e código inválido mantêm seus próprios matizes. Veja [Destaque de sintaxe](../../spec/syntax.md).

## Predefinições de tema

Um app PODE oferecer predefinições de tema: esquemas de cores construídos a partir de famílias de temas publicadas (Everforest, Rosé Pine, Nord, Dracula e Catppuccin). Elas são derivadas com as mesmas regras do esquema base, então mantêm as mesmas garantias de contraste. O esquema base do OITO2 continua sendo o padrão.

## O que não fazer

- Não digite uma cor à mão: tire-a dos tokens ou do esquema.
- Não use superfícies de cinza puro nem o acento de outra plataforma.
- Não coloque texto na cor de acento bruta ou na cor de status bruta sobre uma superfície; use os tons seguros para texto do esquema.
