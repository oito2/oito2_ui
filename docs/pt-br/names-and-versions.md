# Nomes e versões

🌐 **Idioma:** [English](../en/names-and-versions.md) · Português

## O produto e seus SDKs

O **OITO2 UI** é o design system: estas diretrizes, os design tokens, o catálogo de textos, a especificação de comportamento e seus vetores de conformidade. Ele vive em [`oito2/oito2_ui`](https://github.com/oito2/oito2_ui). Cada SDK o implementa para uma tecnologia:

| Repositório | O que é |
|---|---|
| [`oito2/oito2_ui`](https://github.com/oito2/oito2_ui) | O produto e os pacotes de tokens gerados a partir dele |
| [`oito2/oito2_ui_flutter`](https://github.com/oito2/oito2_ui_flutter) | OITO2 UI para Flutter |
| [`oito2/oito2_ui_platform`](https://github.com/oito2/oito2_ui_platform) | Rust: o núcleo puro e a integração com o sistema operacional (configurações do sistema, janela) |
| [`oito2/oito2_ui_iced`](https://github.com/oito2/oito2_ui_iced) | OITO2 UI para Iced (Rust) |
| [`oito2/oito2_ui_svelte`](https://github.com/oito2/oito2_ui_svelte) | OITO2 UI para Svelte, com plugins Tauri |

## Nomes de pacotes

Os nomes carregam apenas nomes de tecnologias, nunca codinomes. Cada registro segue uma regra:

- O **pub.dev** tem um framework de UI dominante, então o SDK Flutter mantém os nomes `oito2_ui`, e os tokens usam `oito2_ui_tokens`.
- O **npm** e o **crates.io** atendem vários frameworks, então o nome raiz é o próprio design system (os tokens), e cada pacote de framework leva o nome do framework.

| Registro | Design system (tokens, textos, listas de palavras) | Pacotes do SDK |
|---|---|---|
| pub.dev | [`oito2_ui_tokens`](https://pub.dev/packages/oito2_ui_tokens) | `oito2_ui`, `oito2_ui_window`, `oito2_ui_settings`, `oito2_ui_themes`, `oito2_ui_syntax`, `oito2_ui_code_editor`, `oito2_ui_extras`, `oito2_ui_files`, `oito2_ui_test_utils` (Flutter) |
| crates.io | [`oito2_ui`](https://crates.io/crates/oito2_ui) | `oito2_ui_core`, `oito2_ui_platform`; `oito2_ui_iced` e seus crates complementares `oito2_ui_iced_*` |
| npm | [`@oito2/ui`](https://www.npmjs.com/package/@oito2/ui) | `@oito2/ui-svelte` e seus pacotes complementares `@oito2/ui-svelte-*` |

Os nomes dos plugins Tauri serão definidos com o SDK Svelte. Os pacotes que ainda não foram publicados mantêm os nomes acima quando forem.

## Números de versão

- A **especificação tem sua própria versão**, em [`conformance/index.json`](../../conformance/index.json). A atual é a 0.10.
- Os **pacotes de tokens** (`oito2_ui_tokens`, o crate `oito2_ui`, `@oito2/ui`) sempre levam a versão da especificação: a 0.10.x contém os tokens, textos e listas da especificação 0.10. Uma tag deste repositório publica os três.
- **Até a 1.0.0, a versão minor de um SDK é a versão minor da especificação que ele implementa**: Flutter 0.10.x, Iced 0.10.x e Svelte 0.10.x implementam a especificação 0.10. Cada SDK avança sua versão patch por conta própria, para suas próprias correções. Um SDK lançado antes desta regra pula, na versão seguinte, para a minor da especificação que implementa: o Flutter passou da 0.3.1 para a 0.8.1.
- **A 1.0.0 é uma versão conjunta**: a especificação e os SDKs chegam a ela juntos, quando todo SDK implementa a especificação inteira.

Um SDK declara no seu README a versão da especificação que implementa e executa os vetores de conformidade dessa versão, copiados da tag correspondente deste repositório.

## Política de estabilidade

### Antes da 1.0.0

- Uma versão **minor** (0.4 → 0.5) adiciona tokens, textos, componentes, regras, suítes ou casos de conformidade, e PODE quebrar a compatibilidade: renomear ou remover um token, um texto ou um componente, ou mudar um valor esperado dos vetores de conformidade. Toda mudança que quebra é listada no changelog da versão, sob um título próprio, com o que fazer no lugar.
- Uma versão **patch** (0.4.0 → 0.4.1) nunca quebra a compatibilidade: corrige um valor ou um comportamento para coincidir com o que a especificação já diz, ou corrige a redação de um texto. Também PODE acrescentar uma regra, ou casos de conformidade, que corrigem um defeito da minor atual, e textos que substituem um texto que um SDK monta à mão, com seus casos de conformidade, desde que nenhum valor esperado existente mude.
- **As correções vão apenas para a última minor.** Quando a 0.5 sai, a 0.4 não recebe mais versões; atualize para a última minor para obter correções, inclusive as de segurança.

### A partir da 1.0.0

O produto e todos os pacotes seguem o [Versionamento Semântico](https://semver.org/lang/pt-BR/spec/v2.0.0.html):

| Mudança | Versão |
|---|---|
| Remover ou renomear um token, um texto, um componente ou uma API pública; mudar o tipo de um token; mudar um valor esperado de um vetor de conformidade | Major |
| Adicionar um token, um texto, um componente, uma suíte ou um caso de conformidade; mudar o valor de um token como parte de uma atualização de design | Minor |
| Corrigir um valor ou um comportamento para coincidir com a especificação; corrigir um texto | Patch |

- **Descontinuação primeiro.** Nada é removido em uma versão major sem antes ser marcado como descontinuado, com seu substituto, por pelo menos uma versão minor antes. O changelog lista toda descontinuação.
- **Nomes estáveis.** Nomes de pacotes, nomes de tokens e chaves de texto não mudam dentro de uma versão major.
- **Versões com suporte.** As correções, inclusive as de segurança, vão para a última minor da última major.

## Onde as mudanças são registradas

Todo repositório mantém um `CHANGELOG.md` no formato [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/), e cada pacote o seu. A release do GitHub de cada versão traz as mesmas notas.
