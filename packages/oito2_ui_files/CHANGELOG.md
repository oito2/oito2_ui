# Changelog

All notable changes to this package are documented in this file.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the
project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Initial package on the official `file_selector` plugin.
- `Oito2FileDropZone`: a dashed zone that opens the file chooser (one or several files, filtered by `XTypeGroup`s) and receives dropped files.
- `Oito2FileDropTargetBuilder`, `oito2PlatformDropTarget` and `oito2CanDropFiles`: files dragged from the desktop are received on the web; other platforms get no drops unless a builder from another source is passed.
- `Oito2FileUploadController`, `Oito2RejectedFile`, `Oito2FileRejection` and `oito2FileMatchesTypes`: accepted types, a size limit and a file count limit, with the refused files and their reasons.
- `Oito2FileUpload`: a drop zone with a hint built from the limits, the refusals of the last addition and the file list with sizes, image previews and remove buttons.
- `Oito2Downloads` and `Oito2DownloadTrigger`: saving bytes as a file through a download on the web and the "Save as" dialog on Linux, Windows and macOS; the trigger builds the data on demand, shows a spinner and is disabled where files can't be saved.
- `Oito2FileUploadController.acceptDirectories` (false by default): dropped folders are accepted as items, without the type and size checks but counted toward `maxFiles`; on Linux, Windows and macOS they carry their file system path, on the web only their name, as the browser gives no path. `Oito2FileUpload` lists them with a folder icon and their path, and its zone reads "Drop files or folders here".
- `Oito2FileDropZone.acceptDirectories`, which invites dropping folders in the zone title.
- `oito2IsDirectory` and `oito2MarkAsDirectory`: tell a dropped folder from a file, and mark folders received by a custom drop target.

### Changed

- The package declares iOS among its platforms: picking files works there, without drops and saving, as on Android.
- The inner spacing of `Oito2FileDropZone` and `Oito2FileUpload` follows the density of the theme (`Oito2SpacingTheme`).
- Files dragged from the desktop can be dropped on `Oito2FileDropZone` and `Oito2FileUpload` on Linux, Windows and macOS, through the `desktop_drop` plugin, as well as on the web; `oito2CanDropFiles` is true on those platforms.
- `Oito2FileUploadController` refuses dropped folders with the new `Oito2FileRejection.directory` reason, on the desktop and on the web.
- `Oito2FileDropZone` shows the click (hand) cursor on every platform while enabled.
- Web drops no longer read every dropped file into memory: the files carry the name, type, size and date the browser reports, an empty `path` (no object URL is created) and read their bytes into memory only when asked, so `Oito2FileUploadController` refuses files by type, size and count before loading them. A file the browser can no longer read throws when its bytes are read, instead of being skipped at the drop.
- `Oito2FileUpload` shows image previews only for files up to 20 MB; larger images show the file icon without being read.

### Fixed

- `Oito2FileUploadController.add` refuses a file whose size can't be read, such as one removed or on an unmounted drive, with the new `Oito2FileRejection.unreadable` reason, and still adds the other files of the batch, instead of failing the whole addition with an unhandled error. `Oito2FileUpload` explains it with `Oito2Localizations.fileUnreadable`. A `switch` over `Oito2FileRejection` must handle the new value.
- `Oito2FileUploadController.add` calls made while an earlier one is still checking files wait for it, so `maxFiles` holds across them.
- `Oito2FileDropZone` reports when it is disabled to assistive technologies.
- On the web, a dropped item the browser can't read, such as a folder, is skipped instead of losing the whole drop.
- On the web, a file dropped where a dialog, a menu or another drop zone is drawn over a drop zone goes to the widget on top, not to the zone beneath.
