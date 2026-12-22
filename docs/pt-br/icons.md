# Ícones

🌐 **Idioma:** [English](../en/icons.md) · Português

## Ícones de interface

O OITO2 UI usa o conjunto de ícones [Lucide](https://lucide.dev): ícones de contorno com traços arredondados que combinam com a Inter e com os raios generosos.

| Lugar | Ponteiro | Toque |
|---|---|---|
| Dentro de controles (botões, campos, menus) | 16 px (`size.iconSize`) | 20 px (`size.iconSizeLarge`) |
| Navegação (rails, barras laterais) | 20 px (`size.iconSizeLarge`) | 24 px (`size.iconSizeTouch`) |

- Os ícones assumem a cor do texto ao lado; um ícone sozinho assume `onSurfaceVariant`, ou o tom de texto do acento quando marca o item selecionado.
- Um botão só com ícone DEVE ter uma tooltip e um rótulo acessível com as mesmas palavras.
- Use um ícone para um significado em todo o app. Não use um ícone só como decoração ao lado de cada item de uma lista.
- Ícones de status (sucesso, aviso, erro, informação) sempre vêm com sua cor de status e uma palavra, nunca sozinhos.

## Ícones de arquivo

Os arquivos mostram ícones da Icon Naming Specification do freedesktop, escolhidos a partir do tipo MIME, então uma lista de arquivos mostra o mesmo ícone em todo SDK e, no Linux, o tema de ícones do usuário pode desenhá-lo. O mapeamento está especificado em [MIME type icons](../../spec/files.md#mime-type-icons).

## Ícones do app e da marca

Os ícones de app e as marcas da marca OITO2 não são ícones de interface; pertencem aos ativos da marca.

- O logo ou o wordmark do app PODE aparecer dentro do app só como imagem (um SVG com o texto convertido em contornos, do kit da marca) em telas de marca: Sobre, boas-vindas e tela de abertura. Nunca é texto vivo, e a fonte da marca (Michroma) nunca é uma fonte da interface.
- As faixas diagonais da marca PODEM aparecer só nessas mesmas telas, como imagem pronta. Nunca são usadas em controles, barras de progresso ou superfícies do app.
