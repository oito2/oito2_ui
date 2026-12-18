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

- Tab e Shift+Tab percorrem os controles na ordem de leitura; as setas se movem dentro de um grupo (listas, árvores, abas, controles segmentados, menus, grupos de botões de opção).
- Enter ou Space ativa; Escape fecha um menu, popover, diálogo, sheet ou hover card e devolve o foco ao lugar onde estava.
- O menu de contexto abre com Shift+F10 ou com a tecla de menu, além do clique secundário ou do toque longo.
- Ctrl+K abre a paleta de comandos no [layout moldura e ilhas](layout.md#moldura-e-ilhas); um app DEVERIA listar nela seus atalhos.
- Os atalhos usam o modificador principal da plataforma: Cmd no macOS e no iOS, Ctrl nos demais. Atalhos com símbolos, como Ctrl+?, DEVERIAM funcionar nas disposições de teclado comuns.

## Foco

- O controle em foco mostra um **anel de 2 px** (`size.focusBorderWidth`) no tom de acento seguro para texto do esquema, apenas enquanto o teclado é usado.
- O foco NÃO DEVE ser perdido: abrir uma sobreposição o move para dentro dela; fechá-la o devolve ao controle que a abriu.
- Diálogos e sheets modais mantêm o foco dentro deles enquanto estão abertos.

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
- Os erros dizem o que está errado e como corrigir, ao lado do campo, e são anunciados (veja [Conteúdo](content.md)).
