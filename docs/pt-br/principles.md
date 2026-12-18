# Princípios

🌐 **Idioma:** [English](../en/principles.md) · Português

O OITO2 UI tem quatro traços. Cada um tem seu próprio lugar na interface, então eles não competem entre si.

| Traço | Onde aparece |
|---|---|
| **Sóbrio, profissional** | Uma base neutra fria com tom de ardósia, sem sombras em painéis fixos, uma única cor de ação |
| **Preciso, técnico** | Uma grade de 4 px, contraste medido (WCAG AA, AAA em alto contraste), algarismos tabulares, uma fonte monoespaçada para dados |
| **Caloroso, humano** | Raios de canto generosos, botões em forma de pílula, texto curto e direto, um anel de foco visível e suave |
| **Moderno, expressivo** | Poucos acentos controlados: a cor de acento que o usuário escolhe, movimento curto com uma curva enfática |

## Na prática

1. **Uma cor de ação.** O acento marca o que pode ser feito: o botão primário, a seleção, o anel de foco e os links. Todo o resto fica neutro.
2. **Camadas, não sombras.** Painéis fixos se distinguem pelo tom da superfície e por uma linha fina; só o que flutua sobre o conteúdo (menus, popovers, diálogos, toasts) projeta sombra.
3. **Status é estado, acento é identidade.** As cores de sucesso, aviso, erro e informação só reportam o estado de algo; o acento nunca reporta estado, e uma cor de status nunca é usada como decoração.
4. **O sistema é respeitado.** Estilo claro ou escuro, alto contraste, movimento reduzido, escala de texto, disposição dos botões da janela e, no desktop COSMIC, arredondamento e densidade vêm do sistema, a menos que o usuário escolha outra coisa no app.
5. **Todo valor é um token.** Cores, raios, espaçamentos, tamanhos, tipografia e movimento vêm dos [design tokens](../en/tokens.md), nunca digitados à mão, para que todos os SDKs tenham a mesma aparência.
6. **O comportamento é especificado.** O que pode ser medido (contraste, layouts, formatos, detecção) está escrito na [especificação de comportamento](../../spec/README.md) e é testado com os mesmos vetores em todo SDK.

## Elementos de assinatura

Estes detalhes tornam um app reconhecivelmente OITO2:

1. **Botões em pílula**: o primário preenchido com o acento, o secundário tonal.
2. **Camadas tonais frias** com tom de ardósia, nunca cinza puro.
3. **Seleção** como um fundo suave de acento com texto de acento, em um item com o raio `s`.
4. **Moldura e ilhas**: o conteúdo fica em cartões sobre a moldura da janela (veja [Layout](layout.md)).
5. **Foco** como um anel de 2 px no tom de acento seguro para texto.
