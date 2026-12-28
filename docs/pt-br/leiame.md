<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../img/github-header-dark.svg">
  <img alt="OITO2 UI by OITO2 Labs — design system para aplicativos de desktop, celular e web" src="../img/github-header-light.svg" width="100%">
</picture>

[![CI](https://github.com/oito2/oito2_ui/actions/workflows/ci.yml/badge.svg)](https://github.com/oito2/oito2_ui/actions/workflows/ci.yml)
[![Código: GPL-3.0](https://img.shields.io/badge/c%C3%B3digo-GPL--3.0-blue.svg)](../../LICENSE)
[![Docs: CC BY-SA 4.0](https://img.shields.io/badge/docs-CC%20BY--SA%204.0-lightgrey.svg)](../LICENSE)
[![Rust 1.88+](https://img.shields.io/badge/rust-1.88%2B-orange.svg)](../../generator/Cargo.toml)
[![Dart 3.13+](https://img.shields.io/badge/dart-3.13%2B-0175C2.svg)](../../packages/dart/oito2_ui_tokens/pubspec.yaml)
[![Node 24](https://img.shields.io/badge/node-24-5FA04E.svg)](../../packages/npm/ui/.nvmrc)

🌐 **Idioma:** [English](../../README.md) · Português

## Sumário

- [Visão geral](#visão-geral)
- [Pré-requisitos e instalação rápida](#pré-requisitos-e-instalação-rápida)
- [Documentação](#documentação)
- [Licença](#licença)

## Visão geral

O OITO2 UI é um design system para aplicativos de desktop, celular e web. Este repositório guarda o produto; cada SDK o implementa para uma tecnologia. O [SDK Flutter](https://github.com/oito2/oito2_ui_flutter) o implementa hoje; SDKs para Rust (Iced) e Svelte virão depois, sobre os leitores de configurações do sistema do [oito2_ui_platform](https://github.com/oito2/oito2_ui_platform), que já tem a primeira versão alfa publicada.

O que existe hoje:

- **Diretrizes** (`docs/en/`, com espelho em português em `docs/pt-br/`): princípios, fundamentos (cor, tipografia, forma, espaçamento, elevação e movimento, ícones), fluxo do usuário, layout, adaptação, acessibilidade e atalhos de teclado, feedback e diálogos, escolha de controles, conteúdo, o catálogo de componentes com o status em cada SDK, nomes e versões com a política de estabilidade, e a referência de tokens gerada a partir dos tokens. Comece por [`docs/pt-br/README.md`](README.md).
- **Tokens de design** (`tokens/`): cores (acentos da marca, paletas neutras, cores de status e cores de sintaxe base para claro e escuro), raios de canto por arredondamento, espaçamento por densidade, tamanhos de componentes, medidas do layout, opacidades, tipografia e movimento, escritos no [Design Tokens Format Module 2025.10](https://www.designtokens.org/tr/2025.10/format/) (DTCG).
- **Catálogo de textos** (`l10n/`): os textos que os widgets mostram por conta própria, em inglês e português do Brasil, em arquivos ARB com mensagens ICU; e as **listas de palavras da senha** (`data/password/`), usadas na estimativa de força de senha.
- **Especificação de comportamento** (`spec/`) e **vetores de conformidade** (`conformance/`): as regras que todo SDK segue — contraste, esquemas de cor e presets de tema, detecção de desktop e plataforma, botões da janela, formatação, força de senha, códigos QR, regras de gitignore, ícones MIME, papéis de sintaxe, layout, atalhos de teclado, busca, datas e horas, regras de widgets e textos —, cada uma com casos de entrada e saída esperada que o SDK roda como testes. Veja [`spec/README.md`](../../spec/README.md) (em inglês).
- **Gerador** (`generator/`): a ferramenta de linha de comando `oito2-ui-gen`, em Rust. Ela valida os arquivos de tokens (tipos, unidades, valores de cor, referências), o catálogo de textos, as listas de palavras e os vetores de conformidade, e escreve os pacotes de tokens; `--check` falha quando um arquivo gerado está desatualizado ou sobrando, ou quando a versão de um pacote difere da versão da spec.
- **Pacotes de tokens**, gerados pelo `oito2-ui-gen`, cada um com os tokens, os textos e as listas de palavras:
  - [`oito2_ui_tokens`](https://pub.dev/packages/oito2_ui_tokens) no pub.dev (`packages/dart/oito2_ui_tokens`): Dart puro, sem Flutter;
  - [`oito2_ui`](https://crates.io/crates/oito2_ui) no crates.io (`packages/rust/oito2_ui`): constantes Rust, sem dependências;
  - [`@oito2/ui`](https://www.npmjs.com/package/@oito2/ui) no npm (`packages/npm/ui`): propriedades customizadas CSS e um módulo ES com declarações TypeScript, sem etapa de build.

## Pré-requisitos e instalação rápida

Requisitos:

- [Rust](https://rustup.rs/) pelo rustup: o gerador fixa o Rust 1.100.1 em `generator/rust-toolchain.toml`, e o rustup o instala no primeiro uso.
- [Dart SDK](https://dart.dev/get-dart) 3.13 ou mais recente, para o pacote de tokens Dart.
- [Node.js](https://nodejs.org/) 24, para o pacote npm (versão em `packages/npm/ui/.nvmrc`).

Clone o repositório, gere os pacotes a partir dos tokens e rode as verificações:

```bash
git clone https://github.com/oito2/oito2_ui
cd oito2_ui

# Escreve os arquivos gerados (ou os confere com --check)
cargo run --manifest-path generator/Cargo.toml

# Testes do gerador
cargo test --manifest-path generator/Cargo.toml

# Pacote de tokens Dart
(cd packages/dart/oito2_ui_tokens && dart pub get && dart test)

# Crate Rust e pacote npm
(cd packages/rust/oito2_ui && cargo test)
(cd packages/npm/ui && node --test)
```

## Documentação

- [Diretrizes](README.md): como um app OITO2 se parece, se comporta e se comunica; [referência de tokens](../en/tokens.md) (em inglês); [nomes e versões](names-and-versions.md).
- [Spec de comportamento](../../spec/README.md) (em inglês): as regras e o formato dos vetores de conformidade.
- [Como contribuir](contribuindo.md): ambiente de desenvolvimento, verificações e como alterar um token ou uma regra.
- [Código de Conduta](codigo-de-conduta.md)
- [Changelog](../../CHANGELOG.md) (em inglês)
- Pacotes de tokens (em inglês): [Dart](../../packages/dart/oito2_ui_tokens/README.md), [Rust](../../packages/rust/oito2_ui/README.md), [npm](../../packages/npm/ui/README.md)

## Licença

Código (gerador e pacotes de tokens) e os dados de que eles são feitos (`tokens/`, `data/`, `conformance/`): GPL-3.0-or-later — veja [LICENSE](../../LICENSE).
Diretrizes (`docs/`, incluindo as ilustrações das diretrizes em `docs/img/`), especificação (`spec/`) e catálogo de textos (`l10n/`): CC BY-SA 4.0 — veja [docs/LICENSE](../LICENSE).
Os nomes e logos OITO2, OITO2 LABS e OITO2 UI (o header do README, a prévia social e os ícones em `docs/img/`) são marcas da OITO2 e não são licenciados por nenhuma das duas licenças.
