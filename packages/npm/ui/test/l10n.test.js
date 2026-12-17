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

import { forLocale, supportedLocales } from "../index.js";
import { cases, read } from "./support.js";

const template = JSON.parse(read("l10n/en.arb"));

/** The placeholder names of a message, in argument order. */
function placeholders(message) {
  return Object.keys(template[`@${message}`]?.placeholders ?? {});
}

test("messages follow the conformance vectors", () => {
  for (const { input, expected } of cases("l10n/messages")) {
    const strings = forLocale(input.locale);
    assert.equal(strings.localeName, input.locale);
    const member = strings[input.message];
    const names = placeholders(input.message);
    const text = names.length === 0 ? member : member(...names.map((n) => input.args[n]));
    assert.equal(text, expected, `${input.locale} ${input.message}`);
  }
});

test("every message has a vector in every locale", () => {
  const covered = new Set(cases("l10n/messages").map(({ input }) => `${input.locale} ${input.message}`));
  const messages = Object.keys(template).filter((k) => !k.startsWith("@"));
  for (const locale of supportedLocales) {
    for (const message of messages) assert.ok(covered.has(`${locale} ${message}`), `${locale} ${message}`);
  }
});

test("locales fall back as the conformance vectors say", () => {
  for (const { input, expected } of cases("l10n/locale-fallback")) {
    assert.equal(forLocale(input.locale).localeName, expected, JSON.stringify(input.locale));
  }
});

test("an enum value outside the catalog is an error", () => {
  assert.throws(() => forLocale("en").timeAgo(3, "fortnight"), RangeError);
});
