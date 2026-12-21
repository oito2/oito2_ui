#!/usr/bin/env bash
# Checks that a release tag matches the repository and tells which packages
# still need publishing.
#
# Usage: release-check.sh vX.Y.Z
#
# Fails unless the tag version equals the spec version in
# conformance/index.json, the versions of the Dart, Rust and npm packages and
# of the generator, and the versions their Cargo.lock files record,
# and unless the root changelog and the three package changelogs have a
# "## [X.Y.Z]" section. Writes the section of the root changelog to
# release-notes.md. When GITHUB_OUTPUT is set, writes "pub", "crates" and
# "npm" outputs: "true" when that registry does not hold the version yet.
set -euo pipefail

tag="${1:?usage: release-check.sh vX.Y.Z}"
version="${tag#v}"
if ! [[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "error: tag $tag is not vX.Y.Z" >&2
  exit 1
fi

dart_dir=packages/dart/oito2_ui_tokens
rust_dir=packages/rust/oito2_ui
npm_dir=packages/npm/ui

fail=0
check() {
  local what="$1" found="$2"
  if [[ "$found" != "$version" ]]; then
    echo "error: $what is ${found:-missing}, the tag is $version" >&2
    fail=1
  fi
}
check "spec version (conformance/index.json)" \
  "$(jq -r .spec conformance/index.json)"
check "$dart_dir/pubspec.yaml version" \
  "$(sed -n 's/^version: *//p' "$dart_dir/pubspec.yaml")"
check "$rust_dir/Cargo.toml version" \
  "$(sed -n 's/^version = "\(.*\)"$/\1/p' "$rust_dir/Cargo.toml" | head -n 1)"
check "generator/Cargo.toml version" \
  "$(sed -n 's/^version = "\(.*\)"$/\1/p' generator/Cargo.toml | head -n 1)"
# The version a Cargo.lock records for a package: the line after its name.
locked() {
  sed -n "/^name = \"$2\"\$/{n;s/^version = \"\(.*\)\"\$/\1/p;}" "$1"
}
check "$rust_dir/Cargo.lock version of oito2_ui" "$(locked "$rust_dir/Cargo.lock" oito2_ui)"
check "generator/Cargo.lock version of oito2-ui-gen" "$(locked generator/Cargo.lock oito2-ui-gen)"
check "$npm_dir/package.json version" \
  "$(jq -r .version "$npm_dir/package.json")"

for changelog in CHANGELOG.md "$dart_dir/CHANGELOG.md" "$rust_dir/CHANGELOG.md" "$npm_dir/CHANGELOG.md"; do
  if ! grep -q "^## \[$version\]" "$changelog"; then
    echo "error: $changelog has no \"## [$version]\" section" >&2
    fail=1
  fi
done
if [[ "$fail" != 0 ]]; then
  exit 1
fi

# The root changelog section, without its heading, up to the next section.
awk -v heading="## [$version]" '
  index($0, heading) == 1 { found = 1; next }
  found && /^## \[/ { exit }
  found { print }
' CHANGELOG.md | sed -e '/./,$!d' > release-notes.md

# Prints "true" when the URL answers 404 (version not published), "false"
# when it answers 200; fails on any other answer.
missing() {
  local status
  status="$(curl --silent --output /dev/null --write-out '%{http_code}' \
    --user-agent "oito2-ui-release-check" "$1")"
  case "$status" in
    200) echo false ;;
    404) echo true ;;
    *)
      echo "error: $1 answered $status" >&2
      exit 1
      ;;
  esac
}
pub="$(missing "https://pub.dev/api/packages/oito2_ui_tokens/versions/$version")"
crates="$(missing "https://crates.io/api/v1/crates/oito2_ui/$version")"
npm="$(missing "https://registry.npmjs.org/@oito2%2Fui/$version")"
echo "to publish: pub.dev=$pub crates.io=$crates npm=$npm"
if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
  {
    echo "pub=$pub"
    echo "crates=$crates"
    echo "npm=$npm"
  } >> "$GITHUB_OUTPUT"
fi
