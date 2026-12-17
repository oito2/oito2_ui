// Copyright (C) 2026  OITO2
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program.  If not, see <https://www.gnu.org/licenses/>.

// Readers of the repository files the tests compare the package with.

import { readFileSync, readdirSync } from "node:fs";

/** The repository root, relative to this file. */
export const root = new URL("../../../../", import.meta.url);

/** Returns a repository file as text. */
export function read(relative) {
  return readFileSync(new URL(relative, root), "utf8");
}

/** Returns the cases of a conformance suite. */
export function cases(suite) {
  return JSON.parse(read(`conformance/${suite}.json`)).cases;
}

/** Splits a camelCase name into lowercase words. */
export function words(name) {
  return name
    .replace(/([A-Z])/g, " $1")
    .toLowerCase()
    .split(/[\s_-]+/)
    .filter(Boolean);
}

/** Returns the lowerCamelCase name of a list of names. */
export function camel(names) {
  return names
    .flatMap(words)
    .map((w, i) => (i === 0 ? w : w[0].toUpperCase() + w.slice(1)))
    .join("");
}

/**
 * Reads every token of tokens/, in file order, as a map from path to its
 * type (given or inherited) and raw value.
 */
export function sourceTokens() {
  const out = new Map();
  const walk = (node, path, type) => {
    const own = node.$type ?? type;
    if ("$value" in node) {
      out.set(path.join("."), { type: own, value: node.$value });
      return;
    }
    for (const [key, child] of Object.entries(node)) {
      if (!key.startsWith("$") && typeof child === "object") {
        walk(child, [...path, key], own);
      }
    }
  };
  const files = readdirSync(new URL("tokens/", root))
    .filter((f) => f.endsWith(".tokens.json"))
    .sort();
  for (const file of files) walk(JSON.parse(read(`tokens/${file}`)), [], undefined);
  return out;
}

/** Follows references; returns the final type and raw value. */
export function resolve(tokens, value, type) {
  while (typeof value === "string" && /^\{.*\}$/.test(value)) {
    const target = tokens.get(value.slice(1, -1));
    type = target.type;
    value = target.value;
  }
  return { type, value };
}
