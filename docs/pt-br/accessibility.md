# Acessibilidade

🌐 **Idioma:** [English](../en/accessibility.md) · Português

A acessibilidade faz parte de cada componente, não é opcional. As regras abaixo valem para os componentes de todo SDK e para os componentes personalizados de um app.

## Contraste

| Elemento | Normal | Alto contraste |
|---|---|---|
| Texto, incluindo placeholder e texto com aparência de desativado que precisa ser lido | 4,5:1 | 7:1 |
| Não textual com significado: bordas de campos, ícones, anel de foco, as partes de um controle | 3:1 | 4,5:1 |

- Os esquemas dos SDKs atingem essas metas em todas as superfícies; cores do esquema as mantêm. Uma cor personalizada DEVE ser verificada com as [regras de contraste](../../spec/color.md).
- **Nunca dependa só da cor.** Um status tem um ícone ou uma palavra; um item selecionado tem uma mudança de forma ou de peso além da cor; um gráfico tem rótulos ou padrões.

## Teclado

Tudo o que funciona com um ponteiro DEVE funcionar com o teclado.

- Tab e Shift+Tab percorrem os controles na ordem de leitura; as setas se movem dentro de um grupo (listas, árvores, abas, grupos de segmentos, menus, grupos de botões de opção).
- Enter ou Space ativa; Escape fecha um menu, popover, diálogo, sheet ou hover card e devolve o foco ao lugar onde estava.
- O menu de contexto abre com Shift+F10 ou com a tecla de menu, além do clique secundário ou do toque longo.
- Mod+K abre a paleta de comandos no [layout moldura e ilhas](layout.md#moldura-e-ilhas); um app DEVERIA listar nela seus atalhos.
- Os atalhos usam o modificador principal da plataforma: Cmd no macOS e no iOS, Ctrl nos demais. Como um atalho é escrito, reconhecido e exibido está nas [regras de atalhos](../../spec/shortcuts.md).
- Enquanto um campo de texto tem o foco, digitar nunca aciona um atalho: só executam atalhos com Mod, Ctrl ou Meta, e as teclas de função (F1 a F12). Alt e AltGr digitam caracteres em muitos teclados, então atalhos só com Alt, ou com Ctrl e Alt, também não executam ali ([Shortcut dispatch](../../spec/shortcuts.md#shortcut-dispatch)). Esc num campo de texto pertence ao campo e à sobreposição em volta dele, nunca a um atalho do app.

## Atalhos padrão

Estes atalhos são reservados: um app NÃO DEVE dar a eles outro significado. `Mod` é Cmd no macOS e no iOS e Ctrl nos demais. Os controles do SDK tratam Tab, Enter, Space e Esc sozinhos; as outras ações executam quando o app as tem, por exemplo registrando a paleta de comandos e a ajuda de atalhos como comandos.

| Atalho | Ação |
|---|---|
| Tab, Shift+Tab | Próximo e anterior controle |
| Enter, Space | Ativar o controle em foco |
| Esc | Fechar o menu, popover, diálogo ou sheet; cancelar uma edição |
| Shift+F10, tecla de menu | Abrir o menu de contexto |
| F2 | Renomear o item selecionado, onde os itens podem ser renomeados |
| Mod+K | Abrir a paleta de comandos |
| F1, Mod+Shift+/ | Mostrar os atalhos de teclado (em teclados inglês dos EUA e ABNT2, Mod+Shift+/ é Mod com a tecla `?`) |

Quando um app tem estas ações, DEVERIA usar estes atalhos:

| Atalho | Ação |
|---|---|
| Mod+Z, Mod+Shift+Z | Desfazer, refazer |
| Mod+X, Mod+C, Mod+V | Recortar, copiar, colar |
| Mod+A | Selecionar tudo |
| Mod+F | Buscar na visão atual |
| Mod+N, Mod+O, Mod+S | Novo, abrir, salvar |
| Mod+P | Imprimir |
| Mod+W | Fechar a aba, ou a janela quando não há abas |
| Mod+Q | Sair (não no Windows, onde Alt+F4 fecha a janela) |
| Mod+, | Configurações |
| Mod+=, Mod+-, Mod+0 | Aumentar o zoom, diminuir o zoom, tamanho real |
| Alt+Left, Alt+Right | Voltar e avançar (Mod+[ e Mod+] no macOS); com o foco em uma lista, uma árvore ou um cabeçalho de tabela que pode ser reordenado, Alt com as setas move o item ou a coluna |
| Delete | Excluir a seleção (para a lixeira, com [Desfazer](user-workflow.md#desfazer-em-vez-de-perguntar)) |

- Quando um atalho muda conforme a plataforma, o app declara um atalho para cada plataforma e registra o da plataforma atual; a sintaxe de atalhos não tem forma por plataforma.
- Todo atalho é listado na paleta de comandos e na ajuda de atalhos, ao lado do seu comando.
- Atalhos de uma tecla e sequências, como `G H`, são para apps usados principalmente com o teclado; nunca substituem um atalho com modificador.

## Foco

- O controle em foco mostra um **anel de 2 px** (`size.focusBorderWidth`) no tom de acento seguro para texto do esquema, apenas enquanto o teclado é usado: uma tecla de navegação (Tab, as setas, Home, End, Page Up, Page Down) liga o anel, e um clique ou um toque o desliga; mover o mouse não.
- Um campo de texto mostra sua borda de foco também quando foi focado por um clique, porque é onde está o cursor.
- **Itens de coleção** (itens de menu, opções de um select, resultados da paleta de comandos, itens de listas e árvores, linhas de tabela) mostram o foco só pela camada de foco, sem o anel. Controles e navegação (botões, grupos de alternância e de segmentos, abas, barra lateral, rail, chips, dias do calendário) mantêm o anel. No alto contraste, os itens de coleção também desenham o anel.
- O foco NÃO DEVE ser perdido: abrir uma sobreposição o move para dentro dela; fechá-la o devolve ao controle que a abriu.
- Diálogos e sheets modais mantêm o foco dentro deles enquanto estão abertos.

As regras exatas: [Focus](../../spec/focus.md) (em inglês).

## Tecnologias assistivas

- Todo controle expõe seu **papel, nome, valor e estado** (marcado, selecionado, expandido, desativado) aos leitores de tela. Um controle só com ícone recebe um rótulo com as palavras da sua tooltip.
- Um controle desativado parece desativado e é anunciado como desativado.
- Mudanças que o usuário não causou diretamente, como um toast, uma ordenação ou um item movido, são anunciadas. O [catálogo de textos](../../spec/l10n.md) tem os textos dos anúncios (por exemplo, “Coluna "Nome" movida para a posição 2 de 4”).
- Imagens e ícones decorativos ficam ocultos das tecnologias assistivas.

## Alvos

- Com ponteiro, todo alvo tem pelo menos 24 × 24 px (`size.minPointerTarget`); com toque, pelo menos 48 × 48 px (`size.minTouchTarget`), com preenchimento na área de toque do controle quando ele é menor.
- Alvos de toque adjacentes não se sobrepõem.

## Movimento e tempo

- Quando o sistema pede **movimento reduzido**, os componentes mudam de estado de uma vez, sem animação (veja [Elevação e movimento](elevation-and-motion.md)).
- Nada que carregue informação desaparece em um temporizador que o usuário não possa pausar: o temporizador de um toast para enquanto o ponteiro ou o foco está sobre ele, e um toast que ainda está carregando permanece.
- Nada pisca mais de três vezes por segundo.

## Texto

- O texto segue a **escala de texto** do sistema; os layouts crescem em vez de cortar (veja [Tipografia](typography.md#escala-de-texto)).
- Todo campo tem um rótulo visível acima dele; um placeholder é uma dica, nunca o rótulo.
- Os erros dizem o que está errado e como corrigir, ao lado do campo, e são anunciados (veja [Conteúdo](content.md)). Eles aparecem quando o usuário sai do campo ou envia o formulário, nunca enquanto ele digita pela primeira vez; enviar com erros leva o foco ao primeiro deles ([Validation](../../spec/forms.md#validation)).
