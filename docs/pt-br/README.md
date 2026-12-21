# Diretrizes do OITO2 UI

🌐 **Idioma:** [English](../en/README.md) · Português

O OITO2 UI é um design system para apps desktop, mobile e web. Estas diretrizes descrevem como um app OITO2 se parece, se comporta e se expressa, seja qual for a tecnologia usada. Cada SDK as implementa: [Flutter](https://github.com/oito2/oito2_ui_flutter), Rust com [Iced](https://github.com/oito2/oito2_ui_iced) e [Svelte](https://github.com/oito2/oito2_ui_svelte).

As diretrizes dizem o que fazer e por quê. Os valores exatos são os [design tokens](../en/tokens.md), e o comportamento exato é a [especificação de comportamento](../../spec/README.md), com vetores de conformidade que todo SDK executa como testes.

## Conteúdo

| Página | O que cobre |
|---|---|
| [Princípios](principles.md) | Os quatro traços do sistema e onde cada um aparece |
| **Fundamentos** | |
| [Cor](color.md) | Acentos, neutros, cores de status, claro e escuro, alto contraste |
| [Tipografia](typography.md) | Fontes, a escala tipográfica, algarismos tabulares |
| [Forma](shape.md) | Raios dos cantos e os três níveis de arredondamento |
| [Espaçamento e tamanhos](spacing.md) | A grade de 4 px, as três densidades, tamanhos de controles e barras |
| [Elevação e movimento](elevation-and-motion.md) | Camadas tonais, sombras, durações e curvas de easing |
| [Ícones](icons.md) | Conjunto de ícones, tamanhos e ícones de arquivo |
| **Padrões** | |
| [Fluxo do usuário](user-workflow.md) | Primeira execução, restauração do estado, desfazer, salvar, fechar, trabalho em segundo plano |
| [Layout](layout.md) | O layout moldura e ilhas, painéis, decorações da janela |
| [Adaptação](adaptation.md) | Ponteiro e toque, larguras de janela, integração com o desktop |
| [Acessibilidade](accessibility.md) | Contraste, teclado e atalhos padrão, foco, tecnologias assistivas, movimento |
| [Feedback e diálogos](feedback.md) | Toasts, alertas, diálogos, notificações, selos e progresso |
| [Escolha de controles](controls.md) | Qual controle para qual escolha, rótulos, desativado ou oculto |
| [Conteúdo](content.md) | Como escrever textos de interface, formatos, tipografia, truncamento, títulos, nomes de apps |
| [Componentes](components.md) | O catálogo de componentes, com seu status em cada SDK |
| **Referência** | |
| [Nomes e versões](names-and-versions.md) | Nomes de pacotes, números de versão e a política de estabilidade |
| [Referência de tokens](../en/tokens.md) | Todos os design tokens com seus valores (gerada, só em inglês) |

## Como usar estas diretrizes

- **Projetar um app:** comece pelos [princípios](principles.md) e pelo [layout](layout.md), depois use os componentes do seu SDK; eles já seguem os fundamentos.
- **Construir um componente:** siga os fundamentos e a [acessibilidade](accessibility.md), tire todo valor dos tokens e adicione o componente ao [catálogo](components.md).
- **Escrever um SDK:** implemente a [especificação de comportamento](../../spec/README.md), passe nos seus vetores de conformidade e dependa do pacote de tokens da sua tecnologia (veja [Nomes e versões](names-and-versions.md)).

As palavras-chave DEVE (DEVEM), NÃO DEVE (NÃO DEVEM), DEVERIA (DEVERIAM) e PODE, onde estas páginas as usam, são as palavras MUST, MUST NOT, SHOULD e MAY da RFC 2119.

## Licença

Estas diretrizes são licenciadas sob [CC BY-SA 4.0](../LICENSE). O código do gerador e dos pacotes de tokens é GPL-3.0.
