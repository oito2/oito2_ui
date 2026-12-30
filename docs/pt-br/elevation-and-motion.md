# Elevação e movimento

🌐 **Idioma:** [English](../en/elevation-and-motion.md) · Português

## Elevação

O OITO2 UI é plano e tonal.

- Os **painéis fixos** (barra lateral, conteúdo, painel de contexto, barras) são separados pelo tom da superfície e, quando necessário, por uma linha fina de `outlineVariant`. Eles não projetam sombra.
- As **sobreposições** (menus, popovers, hover cards, diálogos, sheets, toasts) projetam uma sombra curta, para que pareçam flutuar sobre o conteúdo; todas menos os diálogos também têm um contorno fino.
- Um degrau mais alto de contêiner de superfície significa uma camada mais alta: `surfaceContainerLow` sob `surfaceContainer` sob `surfaceContainerHigh`.
- As sobreposições modais escurecem o que está atrás delas com o `scrim` do esquema.

## Movimento

O movimento é curto e tem propósito: mostra de onde algo veio ou para onde foi, e nunca atrasa o usuário.

Valores: [tokens de `motion`](../en/tokens.md#motion).

| Duração | Token | Uso |
|---|---|---|
| 100 ms | `motion.duration.fast` | Feedback de hover e de pressionamento, pequenas mudanças de estado |
| 160 ms | `motion.duration.normal` | O padrão: marcadores deslizando, seções abrindo, fades |
| 240 ms | `motion.duration.slow` | Painéis, sheets e gavetas entrando e saindo |
| 360 ms | `motion.duration.emphasis` | Ênfase rara em uma grande mudança da tela |

- Um tooltip aparece depois que o ponteiro para sobre seu controle por 500 ms (`motion.delay.tooltip`), e um hover card depois do mesmo tempo (`motion.delay.hoverCardOpen`); o hover card fecha 300 ms depois que o ponteiro sai (`motion.delay.hoverCardClose`), para que o ponteiro consiga alcançá-lo.
- Um toast fecha depois de 4 s (`motion.delay.toast`), um botão de copiar mostra a confirmação por 1,5 s (`motion.delay.copied`), e uma pausa de 600 ms (`motion.delay.typeAhead`) começa uma nova busca quando o usuário digita em uma lista. Um dedo parado sobre um elemento por 500 ms (`motion.delay.longPress`) faz um toque longo. Essas esperas não mudam com o movimento reduzido.
- Use a curva padrão, `motion.easing.standard` (`cubic-bezier(0.2, 0, 0, 1)`): rápida no começo, suave no fim.
- **Movimento reduzido:** quando o sistema ou o app pede movimento reduzido, todo componente DEVE mudar de estado de uma vez, sem animação. Animações personalizadas DEVEM seguir a mesma configuração.
- As transições de página seguem a plataforma: no Linux e no Windows a nova página surge em fade enquanto desliza uma curta distância; as outras plataformas mantêm sua transição nativa.
- Nada se move por conta própria, exceto para reportar progresso (spinners, barras de progresso) ou conteúdo que o usuário iniciou (um marquee para texto que não cabe, um carrossel que o usuário rola).
