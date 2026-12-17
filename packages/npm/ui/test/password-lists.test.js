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

import { commonPasswords, commonWords } from "../index.js";
import { read } from "./support.js";

test("the word lists equal their data files", () => {
  const lines = (file) => read(`data/password/${file}`).trimEnd().split("\n");
  assert.deepEqual([...commonPasswords], lines("common-passwords.txt"));
  assert.deepEqual([...commonWords], lines("common-words.txt"));
  assert.ok(Object.isFrozen(commonWords));
});
