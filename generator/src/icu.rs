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

//! Flattening of parsed ICU messages, shared by the Dart, Rust and
//! JavaScript outputs: the placeholders a message chooses on, the values
//! each choice takes, every combination of those values, and the text of a
//! message for one combination.

use crate::arb::{ArgType, Catalog, Message, Node};

/// A part of a flattened message arm.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Part<'a> {
    /// Literal text.
    Text(String),
    /// The value of a placeholder.
    Arg(&'a str),
    /// The number a plural reads (`#`), named by its placeholder.
    Count(&'a str),
}

/// The value one selector takes in a combination.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Choice {
    /// An exact value of a plural.
    Exact(i64),
    /// The `other` arm of a plural.
    Other,
    /// A value of the enum a select reads.
    Value(String),
}

/// Appends to `out` the placeholders the plurals and selects of `nodes`
/// read, in order of first appearance, skipping those already in `out`.
pub fn selectors(nodes: &[Node], out: &mut Vec<String>) {
    for node in nodes {
        match node {
            Node::Plural { arg, exact, other } => {
                if !out.contains(arg) {
                    out.push(arg.clone());
                }
                for (_, arm) in exact {
                    selectors(arm, out);
                }
                selectors(other, out);
            }
            Node::Select { arg, arms } => {
                if !out.contains(arg) {
                    out.push(arg.clone());
                }
                for (_, arm) in arms {
                    selectors(arm, out);
                }
            }
            _ => {}
        }
    }
}

/// Appends to `out` the exact values the plurals on `arg` in `nodes`
/// write, in source order, skipping those already in `out`.
fn exact_values(nodes: &[Node], arg: &str, out: &mut Vec<i64>) {
    for node in nodes {
        match node {
            Node::Plural {
                arg: a,
                exact,
                other,
            } => {
                for (v, arm) in exact {
                    if a == arg && !out.contains(v) {
                        out.push(*v);
                    }
                    exact_values(arm, arg, out);
                }
                exact_values(other, arg, out);
            }
            Node::Select { arms, .. } => {
                for (_, arm) in arms {
                    exact_values(arm, arg, out);
                }
            }
            _ => {}
        }
    }
}

/// Returns the values the selector `arg` of `message` takes: the enum
/// values, in declaration order, for a select; otherwise the exact values
/// written in `texts`, in order, then `other`.
pub fn choices<'n>(
    catalog: &Catalog,
    message: &Message,
    arg: &str,
    texts: impl IntoIterator<Item = &'n [Node]>,
) -> Vec<Choice> {
    let p = Catalog::placeholder(message, arg).expect("checked placeholder");
    if let ArgType::Enum(name) = &p.ty {
        let e = catalog
            .enums
            .iter()
            .find(|e| &e.name == name)
            .expect("checked enum");
        return e
            .values
            .iter()
            .map(|(v, _)| Choice::Value(v.clone()))
            .collect();
    }
    let mut exact = Vec::new();
    for text in texts {
        exact_values(text, arg, &mut exact);
    }
    let mut out: Vec<Choice> = exact.into_iter().map(Choice::Exact).collect();
    out.push(Choice::Other);
    out
}

/// Returns every combination of one value per selector, from the lists
/// of values in `all`; the first selector changes slowest. With no
/// selector, the single empty combination.
pub fn combinations(all: &[Vec<Choice>]) -> Vec<Vec<Choice>> {
    let mut out = vec![Vec::new()];
    for values in all {
        out = out
            .into_iter()
            .flat_map(|combo: Vec<Choice>| {
                values.iter().map(move |v| {
                    let mut next = combo.clone();
                    next.push(v.clone());
                    next
                })
            })
            .collect();
    }
    out
}

/// Returns the parts of `nodes` when each selector in `selectors` takes
/// the value at the same position of `combo`; a plural whose value has no
/// exact arm takes its `other` arm.
pub fn flatten<'a>(nodes: &'a [Node], selectors: &[String], combo: &[Choice]) -> Vec<Part<'a>> {
    let pick = |arg: &str| {
        selectors
            .iter()
            .position(|a| a == arg)
            .map_or(Choice::Other, |i| combo[i].clone())
    };
    let mut out = Vec::new();
    walk(nodes, &pick, None, &mut out);
    out
}

fn walk<'a>(
    nodes: &'a [Node],
    pick: &dyn Fn(&str) -> Choice,
    pound: Option<&'a str>,
    out: &mut Vec<Part<'a>>,
) {
    for node in nodes {
        match node {
            Node::Text(t) => out.push(Part::Text(t.clone())),
            Node::Arg(a) => out.push(Part::Arg(a)),
            Node::Pound => out.push(Part::Count(pound.expect("checked #"))),
            Node::Plural { arg, exact, other } => {
                let arm = match pick(arg) {
                    Choice::Exact(n) => exact
                        .iter()
                        .find(|(v, _)| *v == n)
                        .map_or(other, |(_, a)| a),
                    _ => other,
                };
                walk(arm, pick, Some(arg), out);
            }
            Node::Select { arg, arms } => {
                let Choice::Value(v) = pick(arg) else {
                    unreachable!("select choices are enum values")
                };
                let (_, arm) = arms.iter().find(|(k, _)| *k == v).expect("checked arms");
                walk(arm, pick, pound, out);
            }
        }
    }
}
