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
- [Node.js](https://nodejs.org/) 24 (versão em [`packages/npm/ui/.nvmrc`](../../packages/npm/ui/.nvmrc)).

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
dart pub publish --dry-run
cd ../../..

# Crate Rust
cd packages/rust/oito2_ui
cargo fmt --check
cargo clippy --locked --all-targets -- -D warnings
cargo test --locked
cargo package --locked --allow-dirty
cd ../../..

# Pacote npm
cd packages/npm/ui
node --test
npm pack --dry-run
```

O [`.github/workflows/ci.yml`](../../.github/workflows/ci.yml) as executa a cada push e pull request para `main`, e também testa o pacote Dart com o SDK mais antigo que ele aceita (`sdk` no `pubspec.yaml`) e o crate Rust com o seu `rust-version`.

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

Todo token tem um `$type`, nele mesmo ou em um grupo acima dele. Um valor pode ser uma referência a outro token do mesmo tipo (`"{color.status.light.info}"`). Nomes de tokens e grupos viram identificadores, então usam letras e dígitos e começam com uma letra. Cada grupo de primeiro nível vira uma classe Dart, um módulo Rust e um objeto JavaScript, e o resto do caminho vira o nome da constante: `color.accent.blue` é `Oito2ColorTokens.accentBlue` em Dart, `tokens::color::ACCENT_BLUE` em Rust, `color.accentBlue` em JavaScript e `--oito2-color-accent-blue` em CSS. Um nome que é palavra reservada em Dart, Rust ou JavaScript é recusado. Para aposentar um token, marque-o com `$deprecated` (`true` ou um motivo, como `"Use size.iconSizeLarge."`) no token ou no seu grupo: todo pacote o marca como obsoleto, e a referência de tokens diz isso; remova-o numa versão posterior, como permite [Nomes e versões](names-and-versions.md).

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

As diretrizes ficam em [`docs/en/`](../en/), com um espelho em português de cada página, com o mesmo nome de arquivo, em [`docs/pt-br/`](.); atualize as duas no mesmo pull request. Elas trazem regras e citam cada valor com o nome do seu token, como "40 px (`size.titleBarHeight`)". A referência de tokens, [`docs/en/tokens.md`](../en/tokens.md), é gerada pelo `oito2-ui-gen` a partir das descrições dos tokens (só em inglês): altere o `$description` do token e gere de novo, nunca edite à mão. As diretrizes são licenciadas sob CC BY-SA 4.0 ([`docs/LICENSE`](../LICENSE)).

Adicione uma entrada em `[Unreleased]` no [`CHANGELOG.md`](../../CHANGELOG.md) para toda mudança visível ao usuário, e no `CHANGELOG.md` do próprio pacote quando um pacote mudar. Os changelogs seguem o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e ficam só em inglês.

## Pull requests

- Descreva o que mudou e por quê; ligue a issue que ele resolve.
- Mantenha o pull request restrito a uma mudança.
- Um mantenedor revisa e faz o merge quando o CI estiver verde.

## Versões

Os três pacotes de tokens compartilham a versão da spec: uma tag anotada `vX.Y.Z` publica todos. Só administradores do repositório podem criar tags de versão (um ruleset protege `refs/tags/v*`).

Para publicar uma versão:

1. Ponha a versão `X.Y.Z` em `conformance/index.json` (`spec`), `packages/dart/oito2_ui_tokens/pubspec.yaml`, `packages/rust/oito2_ui/Cargo.toml`, `packages/npm/ui/package.json` e `generator/Cargo.toml`, e atualize os dois lockfiles (`cargo update --workspace` em `generator/` e em `packages/rust/oito2_ui/`). O `oito2-ui-gen --check` falha enquanto uma versão diferir da versão da spec.
2. Mova as entradas de `[Unreleased]` do [`CHANGELOG.md`](../../CHANGELOG.md) e dos changelogs dos três pacotes para uma seção `## [X.Y.Z] - AAAA-MM-DD`, e acrescente o link de comparação da versão no fim do changelog da raiz.
3. Faça o commit da versão na `main` (o histórico é linear: sem commits de merge) e envie.
4. Crie a tag nesse commit e envie a tag:

   ```bash
   git tag -a vX.Y.Z -m "OITO2 UI X.Y.Z"
   git push origin vX.Y.Z
   ```

O [`.github/workflows/release.yml`](../../.github/workflows/release.yml) então confere se o commit da tag está na `main` e se o CI passou nele (esperando uma execução ainda em andamento), a tag com as versões, os lockfiles e os changelogs ([`.github/scripts/release-check.sh`](../../.github/scripts/release-check.sh)) e se os arquivos gerados estão atualizados, publica por OIDC (sem tokens de registro no repositório) cada pacote que seu registro ainda não tem, cada job no seu ambiente (`pub.dev`, `crates.io`, `npm`), e cria a release no GitHub com as notas da seção do changelog da raiz.

A primeira versão de cada pacote é publicada à mão, porque nenhum registro aceita OIDC para um pacote que ainda não existe: rode `dart pub publish` em `packages/dart/oito2_ui_tokens`, `cargo publish` em `packages/rust/oito2_ui` e `npm publish --access public` em `packages/npm/ui`, e depois configure o publicador confiável de cada pacote (repositório `oito2/oito2_ui`, workflow `release.yml`, o ambiente do seu job; no pub.dev, o padrão de tag `v{{version}}`). A tag dessa versão ainda cria a release no GitHub; o workflow pula os pacotes já publicados.

## Bugs e problemas de segurança

Abra uma [issue no GitHub](https://github.com/oito2/oito2_ui/issues) para bugs e pedidos de funcionalidade. Relate vulnerabilidades de segurança em particular, nunca em uma issue: use **Security → Report a vulnerability** na página do repositório.

## Licença

Ao contribuir, você concorda que suas contribuições de código sejam licenciadas sob a [GNU General Public License v3.0](../../LICENSE), e suas contribuições às diretrizes em `docs/`, sob a [CC BY-SA 4.0](../LICENSE).
