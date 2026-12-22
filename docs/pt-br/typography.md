# Tipografia

🌐 **Idioma:** [English](../en/typography.md) · Português

Valores: [tokens de `typography`](../en/tokens.md#typography).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../img/guide-typography-dark-pt-br.svg">
  <img alt="A escala tipográfica em Inter, de displayLarge a labelSmall, e o código em JetBrains Mono" src="../img/guide-typography-light-pt-br.svg" width="100%">
</picture>

## Fontes

| Fonte | Token | Uso |
|---|---|---|
| **Inter** | `typography.fontFamily.ui` | Todo o texto da interface |
| **JetBrains Mono** | `typography.fontFamily.mono` | Código, identificadores, caminhos e outros dados que precisam se alinhar caractere por caractere |
| Fallback do sistema | `typography.fontFamily.fallback` | Glifos que a Inter não tem, como outros alfabetos: Ubuntu, Cantarell, Roboto, Segoe UI, SF Pro Text, Noto Sans |

Os SDKs incluem a Inter e a JetBrains Mono para que o app tenha a mesma aparência em qualquer lugar. Um app PODE compor seu texto em outra família; os tamanhos, os pesos e o fallback continuam os mesmos. A fonte da marca (Michroma) não faz parte da interface.

## Escala

A escala tem quinze estilos de texto (`typography.scale.*`). Estes são os mais usados em uma interface:

| Papel | Estilo | Tamanho / altura de linha | Peso |
|---|---|---|---|
| Título de página | `titleLarge` | 22 / 28 | 600 |
| Título de seção | `titleMedium` | 15 / 22 | 600 |
| Corpo | `bodyMedium` | 14 / 20 | 400 |
| Corpo pequeno | `bodySmall` | 13 / 18 | 400 |
| Rótulos de botões e campos | `labelLarge` | 14 / 20 | 600 |
| Legenda | `labelSmall` | 12 / 16 | 500 |
| Código | `typography.fontFamily.mono`, `typography.fontSize.mono`, `typography.codeLineHeight` | 12 / 18 | 400 |

Os estilos display e headline são para os poucos lugares que precisam de texto grande, como uma tela de boas-vindas ou uma página vazia.

- Use o peso 600 (`typography.fontWeight.emphasis`) para títulos e ênfase; não use corpo de texto em negrito para estruturar, use um estilo de título.
- O corpo de texto não tem espaçamento extra entre letras.
- Mantenha um título de página por página.
- Os tokens `typography.fontSize.*` são atalhos para os tamanhos da escala: `pageTitle` é o tamanho de `titleLarge`, `sectionTitle` o de `titleMedium`, `bodyLarge`, `bodyMedium` e `bodySmall` os dos estilos de mesmo nome, e `caption` o de `labelSmall`. A escala se refere a eles, então cada tamanho tem um valor só. `mono` é o tamanho do código.

## Números

Números que ficam em colunas ou mudam no lugar usam **algarismos tabulares**, para que todo dígito tenha a mesma largura: células de tabela, contadores, cronômetros, números de página e campos numéricos. Os números de uma coluna de tabela se alinham ao final.

## Escala de texto

O texto segue a escala de texto do sistema. Os layouts DEVEM continuar funcionando quando o texto cresce: deixe as linhas crescerem em altura, quebrem ou sejam truncadas com reticências e uma dica (tooltip), e nunca corte o texto.
