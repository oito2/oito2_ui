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

import assert from "node:assert/strict";
import test from "node:test";

import * as ui from "../index.js";
import { camel, read, resolve, sourceTokens, words } from "./support.js";

const tokens = sourceTokens();

/** Returns the value the package should hold for a raw source value. */
function expected(type, value) {
  switch (type) {
    case "color": {
      const alpha = Math.round((value.alpha ?? 1) * 255);
      return alpha === 255 ? value.hex.toLowerCase() : value.hex.toLowerCase() + alpha.toString(16).padStart(2, "0");
    }
    case "dimension":
      return value.value;
    case "duration":
      return value.unit === "s" ? value.value * 1000 : value.value;
    case "typography": {
      const part = (name, partType) => {
        const r = resolve(tokens, value[name], partType);
        return expected(r.type, r.value);
      };
      return {
        fontFamily: part("fontFamily", "fontFamily"),
        fontSize: part("fontSize", "dimension"),
        fontWeight: part("fontWeight", "fontWeight"),
        letterSpacing: part("letterSpacing", "dimension"),
        lineHeight: part("lineHeight", "number"),
      };
    }
    default:
      return value;
  }
}

test("every token has its value in the module", () => {
  for (const [path, token] of tokens) {
    const [group, ...rest] = path.split(".");
    const { type, value } = resolve(tokens, token.value, token.type);
    assert.deepEqual(ui[camel([group])][camel(rest)], expected(type, value), path);
  }
});

test("the module holds no other token", () => {
  const groups = new Set([...tokens.keys()].map((p) => p.split(".")[0]));
  let count = 0;
  for (const group of groups) count += Object.keys(ui[camel([group])]).length;
  assert.equal(count, tokens.size);
});

test("every token has a custom property; references use var()", () => {
  const css = read("packages/npm/ui/tokens.css");
  const properties = new Map([...css.matchAll(/^\s*(--[\w-]+): (.*);$/gm)].map((m) => [m[1], m[2]]));
  const name = (path) => `--oito2-${path.split(".").flatMap(words).join("-")}`;
  for (const [path, token] of tokens) {
    const value = properties.get(name(path));
    assert.ok(value !== undefined, path);
    if (typeof token.value === "string" && token.value.startsWith("{")) {
      assert.equal(value, `var(${name(token.value.slice(1, -1))})`, path);
    } else if (token.type === "color") {
      assert.equal(value, expected("color", token.value), path);
    } else if (token.type === "dimension") {
      assert.equal(value, `${token.value.value}px`, path);
    }
  }
});

test("values are frozen", () => {
  assert.ok(Object.isFrozen(ui.color));
  assert.ok(Object.isFrozen(ui.motion.easingStandard));
});
