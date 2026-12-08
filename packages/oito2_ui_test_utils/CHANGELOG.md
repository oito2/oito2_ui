# Changelog

All notable changes to this package are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the
project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.3.0] - 2026-12-08

First published version.

### Added

- `loadGoldenFonts`, `installGoldenComparator` and `runGoldenTests`: the real fonts and the tolerant comparator for golden tests.
- `TolerantGoldenComparator`, `measureGoldenDiff`, `isWithinGoldenTolerance` and `GoldenDiff`, with the limits `goldenTolerance`, `goldenStrongDelta` and `goldenStrongTolerance`, and `OITO2_UPDATE_FAILED_GOLDENS` (`updateFailedGoldensVariable`) to rewrite only the goldens that are missing or differ beyond the tolerance.
