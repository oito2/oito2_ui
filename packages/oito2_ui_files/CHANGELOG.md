# Changelog

All notable changes to this package are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the
project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.3.0] - 2026-12-08

First published version.

### Added

- `Oito2FileUpload` and `Oito2FileUploadController`: files picked with the system dialog or dropped on a zone, with accepted types, a size limit and a file count limit, the reason for each refused file, image previews and remove buttons; dropped folders can be accepted as items.
- `Oito2FileDropZone`: a dashed zone that opens the file chooser and receives files dragged from the desktop on Linux, Windows and macOS (through `desktop_drop`) and from the browser on the web, with `Oito2FileDropTargetBuilder` for other drop sources.
- `Oito2Downloads` and `Oito2DownloadTrigger`: bytes saved as a file, through a download on the web and the "Save as" dialog on Linux, Windows and macOS; the trigger builds the data on demand.
- Picking files works on every platform, iOS and Android included, where there are no drops and no saving.
