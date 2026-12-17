# Como contribuir com o OITO2 UI

🌐 **Idioma:** [English](../../CONTRIBUTING.md) · Português

Obrigado por considerar uma contribuição. Este documento explica como compilar e verificar o projeto, como alterar um token e o que um pull request precisa ter.

Ao participar deste projeto, você concorda em seguir o [Código de Conduta](codigo-de-conduta.md).

## Antes de começar

Para qualquer coisa além de uma correção pequena (um novo grupo de tokens, um novo tipo de token, uma mudança na API gerada, uma nova dependência), abra uma issue antes para discutir. Os valores dos tokens são compartilhados por todos os SDKs do OITO2 UI, então mudar um valor afeta todos eles.

## Ambiente de desenvolvimento

Requisitos:

- [rustup](https://rustup.rs/); o gerador fixa sua versão do Rust em [`generator/rust-toolchain.toml`](../../generator/rust-toolchain.toml), e o rustup a instala no primeiro uso.
- [Dart SDK](https://dart.dev/get-dart) 3.13 ou mais recente.

```bash
git clone https://github.com/oito2/oito2_ui
cd oito2_ui
```

Rode as mesmas verificações do CI antes de abrir um pull request:

```bash
# Gerador
cd generator
cargo fmt --check
cargo clippy --locked --all-targets -- -D warnings
cargo test --locked
cargo run --locked -- --check --root ..
cd ..

# Pacote de tokens Dart
cd packages/dart/oito2_ui_tokens
dart pub get
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart test
```

O [`.github/workflows/ci.yml`](../../.github/workflows/ci.yml) as executa a cada push e pull request para `main`.

## Como alterar um token

1. Edite os arquivos DTCG em [`tokens/`](../../tokens/) (formato: [Design Tokens Format Module 2025.10](https://www.designtokens.org/tr/2025.10/format/)). Eles são a única fonte: nunca edite um arquivo gerado à mão.
2. Gere os pacotes de novo a partir da raiz do repositório:

   ```bash
   cargo run --manifest-path generator/Cargo.toml
   ```

3. Faça o commit dos arquivos de tokens junto com os arquivos gerados. O CI falha quando um arquivo gerado está desatualizado.

O que o gerador aceita:

| Tipo | Valor |
|---|---|
| `color` | `colorSpace` `srgb`, três `components` de 0 a 1, `alpha` opcional; `hex` (`#rrggbb`), quando presente, precisa bater com os componentes |
| `dimension` | `{ "value": <número>, "unit": "px" }` |
| `duration` | `{ "value": <número>, "unit": "ms" \| "s" }` |
| `cubicBezier` | `[x1, y1, x2, y2]`, valores de x de 0 a 1 |
| `fontFamily` | um nome, ou uma lista de nomes |
| `fontWeight` | um número de 1 a 1000, ou um peso nomeado como `semi-bold` |
| `number` | qualquer número |
| `typography` | `fontFamily` (um único nome), `fontSize`, `fontWeight`, `letterSpacing`, `lineHeight` (um múltiplo do tamanho da fonte) |

Todo token tem um `$type`, nele mesmo ou em um grupo acima dele. Um valor pode ser uma referência a outro token do mesmo tipo (`"{color.status.light.info}"`). Nomes de tokens e grupos viram identificadores Dart, então usam letras e dígitos e começam com uma letra. Cada grupo de primeiro nível vira uma classe Dart (`color` → `Oito2ColorTokens`), e o resto do caminho vira o nome da constante em lower camel case (`color.accent.blue` → `Oito2ColorTokens.accentBlue`).

## Como alterar um texto

Os textos ficam em [`l10n/`](../../l10n/): `en.arb` é o modelo, com a descrição e os parâmetros (placeholders) de cada mensagem, e `pt-BR.arb` tem as traduções (formato em [`spec/l10n.md`](../../spec/l10n.md)). Para incluir ou alterar um texto:

1. Edite a mensagem nos dois arquivos; uma mensagem nova também precisa da entrada `@nome` em `en.arb`, com `description` e seus `placeholders`.
2. Inclua ou atualize os casos dela em `conformance/l10n/messages.json`, ao menos um por idioma.
3. Regenere os pacotes a partir da raiz do repositório com `cargo run --manifest-path generator/Cargo.toml` e depois rode as verificações acima.

As listas de palavras da senha em [`data/password/`](../../data/password/) seguem o mesmo fluxo: uma entrada por linha, em ordem; o gerador recusa entradas repetidas, fora de ordem ou inválidas.

## Como alterar uma regra

As regras de comportamento ficam em [`spec/`](../../spec/), e seus vetores de conformidade em [`conformance/`](../../conformance/) (formato em [`spec/README.md`](../../spec/README.md)). Uma mudança de regra atualiza os dois no mesmo pull request: o texto da regra e os casos que a mostram. Toda suíte está listada em `conformance/index.json`; o `oito2-ui-gen --check` valida as suítes e os links delas para a spec. Mudar um valor esperado muda o comportamento de todos os SDKs: diga isso no pull request e no `CHANGELOG.md`.

## Arquivos-fonte

Todo arquivo Rust e Dart escrito à mão começa com o aviso da GPL-3.0 usado nos arquivos existentes ("Copyright (C) 2026  OITO2"). Arquivos gerados trazem uma linha "generated, do not edit" no lugar.

## Mensagens de commit

Escreva uma linha de resumo concisa explicando por que a mudança foi feita; o diff já mostra o que mudou. Mantenha mudanças relacionadas em um único commit.

## Documentação

Os documentos da raiz (README, CONTRIBUTING, CODE_OF_CONDUCT) ficam em inglês na raiz, com espelhos em português em [`docs/pt-br/`](.) (`leiame.md`, `contribuindo.md`, `codigo-de-conduta.md`); atualize os dois idiomas no mesmo pull request.

Adicione uma entrada em `[Unreleased]` no [`CHANGELOG.md`](../../CHANGELOG.md) para toda mudança visível ao usuário, e no `CHANGELOG.md` do próprio pacote quando um pacote mudar. Os changelogs seguem o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e ficam só em inglês.

## Pull requests

- Descreva o que mudou e por quê; ligue a issue que ele resolve.
- Mantenha o pull request restrito a uma mudança.
- Um mantenedor revisa e faz o merge quando o CI estiver verde.

## Versões

Nada foi publicado ainda. Os pacotes serão publicados pelo GitHub Actions ao enviar uma tag, por OIDC (sem tokens de registro no repositório); as tags de versão são protegidas por um ruleset que só deixa administradores do repositório criá-las, movê-las ou apagá-las.

## Bugs e problemas de segurança

Abra uma [issue no GitHub](https://github.com/oito2/oito2_ui/issues) para bugs e pedidos de funcionalidade. Relate vulnerabilidades de segurança em particular, nunca em uma issue: use **Security → Report a vulnerability** na página do repositório.

## Licença

Ao contribuir, você concorda que suas contribuições de código sejam licenciadas sob a [GNU General Public License v3.0](../../LICENSE), e suas contribuições às diretrizes em `docs/`, sob a [CC BY-SA 4.0](../LICENSE).
