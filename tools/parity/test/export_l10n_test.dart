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

// Writes every oito2_ui string, in English and Brazilian Portuguese, as a
// JSON fixture: getters by name, and methods by name with the sample
// arguments they were called with.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oito2_ui/oito2_ui.dart';

import 'support.dart';

typedef Getter = String Function(Oito2Localizations l);

/// Every string getter of [Oito2Localizations].
final Map<String, Getter> getters = {
  'minimizeWindow': (l) => l.minimizeWindow,
  'maximizeWindow': (l) => l.maximizeWindow,
  'restoreWindow': (l) => l.restoreWindow,
  'closeWindow': (l) => l.closeWindow,
  'resizePane': (l) => l.resizePane,
  'moreOptions': (l) => l.moreOptions,
  'scrollBack': (l) => l.scrollBack,
  'scrollForward': (l) => l.scrollForward,
  'justNow': (l) => l.justNow,
  'commandPaletteHint': (l) => l.commandPaletteHint,
  'noCommandsFound': (l) => l.noCommandsFound,
  'pressShortcut': (l) => l.pressShortcut,
  'noShortcut': (l) => l.noShortcut,
  'clearShortcut': (l) => l.clearShortcut,
  'keyboardShortcuts': (l) => l.keyboardShortcuts,
  'searchShortcutsHint': (l) => l.searchShortcutsHint,
  'noShortcutsFound': (l) => l.noShortcutsFound,
  'generalShortcuts': (l) => l.generalShortcuts,
  'noResults': (l) => l.noResults,
  'noData': (l) => l.noData,
  'trendRising': (l) => l.trendRising,
  'trendSteady': (l) => l.trendSteady,
  'trendFalling': (l) => l.trendFalling,
  'close': (l) => l.close,
  'dismiss': (l) => l.dismiss,
  'notifications': (l) => l.notifications,
  'resizeSheet': (l) => l.resizeSheet,
  'tourBack': (l) => l.tourBack,
  'tourNext': (l) => l.tourNext,
  'tourDone': (l) => l.tourDone,
  'tourSkip': (l) => l.tourSkip,
  'showPassword': (l) => l.showPassword,
  'hidePassword': (l) => l.hidePassword,
  'capsLockOn': (l) => l.capsLockOn,
  'increase': (l) => l.increase,
  'decrease': (l) => l.decrease,
  'editText': (l) => l.editText,
  'hue': (l) => l.hue,
  'saturation': (l) => l.saturation,
  'brightness': (l) => l.brightness,
  'lightness': (l) => l.lightness,
  'opacity': (l) => l.opacity,
  'red': (l) => l.red,
  'green': (l) => l.green,
  'blue': (l) => l.blue,
  'saturationAndBrightness': (l) => l.saturationAndBrightness,
  'weekNumberHeading': (l) => l.weekNumberHeading,
  'copied': (l) => l.copied,
  'copyFailed': (l) => l.copyFailed,
  'moveWithArrowKeys': (l) => l.moveWithArrowKeys,
  'mainMenu': (l) => l.mainMenu,
  'searchOrRunCommand': (l) => l.searchOrRunCommand,
  'showSidebar': (l) => l.showSidebar,
  'hideSidebar': (l) => l.hideSidebar,
  'appearanceStyle': (l) => l.appearanceStyle,
  'appearanceMode': (l) => l.appearanceMode,
  'appearanceSystem': (l) => l.appearanceSystem,
  'appearanceLight': (l) => l.appearanceLight,
  'appearanceDark': (l) => l.appearanceDark,
  'appearanceHighContrast': (l) => l.appearanceHighContrast,
  'appearanceAccentColor': (l) => l.appearanceAccentColor,
  'appearanceSystemAccent': (l) => l.appearanceSystemAccent,
  'appearanceShapes': (l) => l.appearanceShapes,
  'appearanceCorners': (l) => l.appearanceCorners,
  'appearanceRound': (l) => l.appearanceRound,
  'appearanceSlightlyRound': (l) => l.appearanceSlightlyRound,
  'appearanceSquare': (l) => l.appearanceSquare,
  'appearanceSpacing': (l) => l.appearanceSpacing,
  'appearanceCompact': (l) => l.appearanceCompact,
  'appearanceStandard': (l) => l.appearanceStandard,
  'appearanceSpacious': (l) => l.appearanceSpacious,
  'appearanceWindow': (l) => l.appearanceWindow,
  'appearanceDecoration': (l) => l.appearanceDecoration,
  'appearanceAutomatic': (l) => l.appearanceAutomatic,
  'appearanceDecorationApp': (l) => l.appearanceDecorationApp,
  'appearanceDecorationSystem': (l) => l.appearanceDecorationSystem,
  'moveUp': (l) => l.moveUp,
  'moveDown': (l) => l.moveDown,
  'moveLeft': (l) => l.moveLeft,
  'moveRight': (l) => l.moveRight,
  'activateItem': (l) => l.activateItem,
  'itemsPerPage': (l) => l.itemsPerPage,
  'stepCompleted': (l) => l.stepCompleted,
  'stepCurrent': (l) => l.stepCurrent,
  'stepError': (l) => l.stepError,
  'removeTagHint': (l) => l.removeTagHint,
  'hexColor': (l) => l.hexColor,
  'infoInformation': (l) => l.infoInformation,
  'infoSuccess': (l) => l.infoSuccess,
  'infoWarning': (l) => l.infoWarning,
  'infoDanger': (l) => l.infoDanger,
  'infoImportant': (l) => l.infoImportant,
  'loading': (l) => l.loading,
  'pendingChange': (l) => l.pendingChange,
  'notSorted': (l) => l.notSorted,
  'sortedAscending': (l) => l.sortedAscending,
  'sortedDescending': (l) => l.sortedDescending,
  'loadingMore': (l) => l.loadingMore,
  'loadFailed': (l) => l.loadFailed,
  'retry': (l) => l.retry,
  'noItems': (l) => l.noItems,
  'showFewer': (l) => l.showFewer,
  'statusOnline': (l) => l.statusOnline,
  'statusAway': (l) => l.statusAway,
  'statusBusy': (l) => l.statusBusy,
  'statusOffline': (l) => l.statusOffline,
  'qrCode': (l) => l.qrCode,
  'qrTooLong': (l) => l.qrTooLong,
  'signature': (l) => l.signature,
  'signHere': (l) => l.signHere,
  'signed': (l) => l.signed,
  'empty': (l) => l.empty,
  'undo': (l) => l.undo,
  'clear': (l) => l.clear,
  'imageCropper': (l) => l.imageCropper,
  'rotateLeft': (l) => l.rotateLeft,
  'rotateRight': (l) => l.rotateRight,
  'flipHorizontally': (l) => l.flipHorizontally,
  'zoomIn': (l) => l.zoomIn,
  'zoomOut': (l) => l.zoomOut,
  'reset': (l) => l.reset,
  'dropFilesHere': (l) => l.dropFilesHere,
  'chooseFiles': (l) => l.chooseFiles,
  'chooseFile': (l) => l.chooseFile,
  'download': (l) => l.download,
  'downloadUnavailable': (l) => l.downloadUnavailable,
  'passwordStrength': (l) => l.passwordStrength,
  'passwordVeryWeak': (l) => l.passwordVeryWeak,
  'passwordWeak': (l) => l.passwordWeak,
  'passwordFair': (l) => l.passwordFair,
  'passwordGood': (l) => l.passwordGood,
  'passwordStrong': (l) => l.passwordStrong,
  'passwordAvoidCommon': (l) => l.passwordAvoidCommon,
  'passwordAvoidPersonalInfo': (l) => l.passwordAvoidPersonalInfo,
  'passwordAvoidWords': (l) => l.passwordAvoidWords,
  'passwordAvoidDates': (l) => l.passwordAvoidDates,
  'passwordAvoidSequences': (l) => l.passwordAvoidSequences,
  'passwordAvoidRepeats': (l) => l.passwordAvoidRepeats,
  'passwordAddLength': (l) => l.passwordAddLength,
  'passwordMixCharacters': (l) => l.passwordMixCharacters,
  'weekSchedule': (l) => l.weekSchedule,
  'codeEditor': (l) => l.codeEditor,
  'applyingSyntaxHighlighting': (l) => l.applyingSyntaxHighlighting,
  'dropFilesOrFoldersHere': (l) => l.dropFilesOrFoldersHere,
  'folderItem': (l) => l.folderItem,
  'accounts': (l) => l.accounts,
  'addAccount': (l) => l.addAccount,
  'pathBar': (l) => l.pathBar,
  'showPathSegments': (l) => l.showPathSegments,
  'editPath': (l) => l.editPath,
  'currentLocation': (l) => l.currentLocation,
  'dragToReorder': (l) => l.dragToReorder,
  'cantDropHere': (l) => l.cantDropHere,
  'indentItem': (l) => l.indentItem,
  'outdentItem': (l) => l.outdentItem,
  'moveColumnLeft': (l) => l.moveColumnLeft,
  'moveColumnRight': (l) => l.moveColumnRight,
  'resetColumns': (l) => l.resetColumns,
  'fieldRequired': (l) => l.fieldRequired,
  'invalidValue': (l) => l.invalidValue,
  'goToField': (l) => l.goToField,
  'unsavedChangesTitle': (l) => l.unsavedChangesTitle,
  'unsavedChangesMessage': (l) => l.unsavedChangesMessage,
  'keepEditing': (l) => l.keepEditing,
  'discardChanges': (l) => l.discardChanges,
  'saveChanges': (l) => l.saveChanges,
};

/// One call of a method of [Oito2Localizations]: its name, its arguments
/// (time units by name) and the function that calls it.
typedef MaterialGetter = String Function(MaterialLocalizations m);

/// The Flutter Material strings that oito2_ui widgets use, by the name the
/// fixtures give them.
final Map<String, MaterialGetter> materialGetters = {
  'back': (m) => m.backButtonTooltip,
  'searchField': (m) => m.searchFieldLabel,
  'previousPage': (m) => m.previousPageTooltip,
  'nextPage': (m) => m.nextPageTooltip,
  'clearText': (m) => m.clearButtonTooltip,
  'copy': (m) => m.copyButtonLabel,
  'ok': (m) => m.okButtonLabel,
  'cancel': (m) => m.cancelButtonLabel,
  'dateInput': (m) => m.dateInputLabel,
  'dateHelp': (m) => m.dateHelpText,
  'invalidDateFormat': (m) => m.invalidDateFormatLabel,
  'dateOutOfRange': (m) => m.dateOutOfRangeLabel,
  'timeInput': (m) => m.timePickerInputHelpText,
  'invalidTime': (m) => m.invalidTimeLabel,
  'am': (m) => m.anteMeridiemAbbreviation,
  'pm': (m) => m.postMeridiemAbbreviation,
  'previousMonth': (m) => m.previousMonthTooltip,
  'nextMonth': (m) => m.nextMonthTooltip,
  'today': (m) => m.currentDateLabel,
  'selectDate': (m) => m.datePickerHelpText,
  'selectTime': (m) => m.timePickerDialHelpText,
};

typedef Call = (String, List<Object>, String Function(Oito2Localizations l));

List<Call> calls() => [
  ('pageOf', [2, 5], (l) => l.pageOf(2, 5)),
  ('addTo', ['Folders'], (l) => l.addTo('Folders')),
  for (final accent in Oito2AccentColor.values)
    ('accentName', [accent.name], (l) => l.accentName(accent)),
  ('partOf', [1, 3], (l) => l.partOf(1, 3)),
  for (final unit in Oito2TimeUnit.values)
    for (final count in [1, 3]) ...[
      ('timeAgo', [count, unit.name], (l) => l.timeAgo(count, unit)),
      ('timeFromNow', [count, unit.name], (l) => l.timeFromNow(count, unit)),
    ],
  ('resultCount', [1], (l) => l.resultCount(1)),
  ('resultCount', [3], (l) => l.resultCount(3)),
  ('resultCount', [0], (l) => l.resultCount(0)),
  ('tourProgress', [2, 4], (l) => l.tourProgress(2, 4)),
  ('codeEntry', [6], (l) => l.codeEntry(6)),
  ('ratingValue', ['3.5', 5], (l) => l.ratingValue('3.5', 5)),
  ('removeItem', ['Tag'], (l) => l.removeItem('Tag')),
  ('weekNumber', [12], (l) => l.weekNumber(12)),
  ('pageNumber', [3], (l) => l.pageNumber(3)),
  ('stepOf', [2, 5], (l) => l.stepOf(2, 5)),
  ('dateRange', ['1/2', '3/4'], (l) => l.dateRange('1/2', '3/4')),
  ('resizeColumn', ['Size'], (l) => l.resizeColumn('Size')),
  ('moreCount', [4], (l) => l.moreCount(4)),
  ('showMore', [2], (l) => l.showMore(2)),
  ('acceptedFileTypes', ['PNG, JPG'], (l) => l.acceptedFileTypes('PNG, JPG')),
  ('maxFileSizeHint', ['2 MB'], (l) => l.maxFileSizeHint('2 MB')),
  ('fileTypeNotAccepted', ['a.txt'], (l) => l.fileTypeNotAccepted('a.txt')),
  ('fileTooLarge', ['a.png', '2 MB'], (l) => l.fileTooLarge('a.png', '2 MB')),
  ('tooManyFiles', ['a.png', 1], (l) => l.tooManyFiles('a.png', 1)),
  ('tooManyFiles', ['a.png', 3], (l) => l.tooManyFiles('a.png', 3)),
  ('folderNotAccepted', ['docs'], (l) => l.folderNotAccepted('docs')),
  ('fileUnreadable', ['a.png'], (l) => l.fileUnreadable('a.png')),
  (
    'scheduleSlot',
    ['Monday', '14:00', '15:00', 'Limited'],
    (l) => l.scheduleSlot('Monday', '14:00', '15:00', 'Limited'),
  ),
  ('usageOf', ['1.2 GB', '15 GB'], (l) => l.usageOf('1.2 GB', '15 GB')),
  ('sparklineValue', ['5'], (l) => l.sparklineValue('5')),
  (
    'sparklineSummary',
    ['3', '12', '8', 'rising'],
    (l) => l.sparklineSummary('3', '12', '8', 'rising'),
  ),
  (
    'lineMessage',
    [3, 'Error', 'Unexpected token'],
    (l) => l.lineMessage(3, 'Error', 'Unexpected token'),
  ),
  ('switchAccount', ['Ana'], (l) => l.switchAccount('Ana')),
  (
    'shortcutEntry',
    [
      'Open settings',
      ['Ctrl+,'],
    ],
    (l) => l.shortcutEntry('Open settings', ['Ctrl+,']),
  ),
  (
    'shortcutEntry',
    [
      'Keyboard shortcuts',
      ['F1', 'Ctrl+Shift+/'],
    ],
    (l) => l.shortcutEntry('Keyboard shortcuts', ['F1', 'Ctrl+Shift+/']),
  ),
  ('pendingCount', [1], (l) => l.pendingCount(1)),
  ('pendingCount', [3], (l) => l.pendingCount(3)),
  ('dragItemCount', [1], (l) => l.dragItemCount(1)),
  ('dragItemCount', [3], (l) => l.dragItemCount(3)),
  ('movedToPosition', ['Docs', 2, 5], (l) => l.movedToPosition('Docs', 2, 5)),
  ('movedColumn', ['Size', 2, 4], (l) => l.movedColumn('Size', 2, 4)),
  ('formErrorSummary', [1], (l) => l.formErrorSummary(1)),
  ('formErrorSummary', [3], (l) => l.formErrorSummary(3)),
  ('formErrorCount', [1], (l) => l.formErrorCount(1)),
  ('formErrorCount', [3], (l) => l.formErrorCount(3)),
  (
    'movedInto',
    ['Docs', 'Projects', 3],
    (l) => l.movedInto('Docs', 'Projects', 3),
  ),
  ('movedToTopLevel', ['Docs', 1], (l) => l.movedToTopLevel('Docs', 1)),
];

/// Dates the date formats are sampled with.
final sampleDates = [
  DateTime(2026, 1, 5),
  DateTime(2026, 7, 4),
  DateTime(2026, 11, 17),
  DateTime(1999, 12, 31),
  DateTime(2000, 2, 29),
];

/// Texts the compact date parser is sampled with, in both locales'
/// orders, valid and invalid.
const sampleDateTexts = [
  '11/17/2026',
  '17/11/2026',
  '1/5/2026',
  '05/01/2026',
  '2/29/2000',
  '29/02/2000',
  '2/29/2026',
  '31/04/2026',
  '13/13/2026',
  '2026-11-17',
  '1/5/26',
  ' 17/11/2026 ',
  '17.11.2026',
  '17/11/26',
  '11/17/26',
  '1/1/45',
  '1/1/46',
  '31/12/99',
  '29/02/00',
  '1/5/6',
  '1/5/026',
  '1/5/0026',
  'abc',
  '',
];

/// The day [Oito2DateEntry.parseDate] expands short years around.
final parseDateReference = DateTime(2026, 11, 17);

/// Times the time format is sampled with, as (hour, minute).
const sampleTimes = [(0, 5), (9, 30), (12, 0), (13, 45), (23, 59)];

/// Texts the time entry parser is sampled with.
const sampleTimeTexts = [
  '9:30',
  '09:30',
  '21:45',
  '21h45',
  '9.30',
  '9:30 AM',
  '9:30 pm',
  '9:30p',
  'am 9:30',
  '12:00 AM',
  '12:00 PM',
  '0:00 PM',
  '13:00 PM',
  '24:00',
  '9:60',
  '9:5',
  'am 9:30 pm',
  '9:30 xm',
  '',
];

String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// The calendar data and date and time formats of [m] that the date
/// widgets use, with the date parser of [Oito2DateEntry] and the time
/// parser of [Oito2TimeEntry].
Map<String, Object> exportDates(MaterialLocalizations m) => {
  'firstDayOfWeekIndex': m.firstDayOfWeekIndex,
  'narrowWeekdays': m.narrowWeekdays,
  'monthYear': [
    for (var month = 1; month <= 12; month++)
      {
        'date': isoDate(DateTime(2026, month)),
        'result': m.formatMonthYear(DateTime(2026, month)),
      },
  ],
  'compactDate': [
    for (final date in sampleDates)
      {'date': isoDate(date), 'result': m.formatCompactDate(date)},
  ],
  'parseCompactDate': [
    for (final text in sampleDateTexts)
      {
        'text': text,
        'result': switch (m.parseCompactDate(text)) {
          final date? => isoDate(date),
          null => null,
        },
      },
  ],
  'parseDateReference': isoDate(parseDateReference),
  'parseDate': [
    for (final text in sampleDateTexts)
      {
        'text': text,
        'result': switch (Oito2DateEntry.parseDate(
          text,
          m,
          reference: parseDateReference,
        )) {
          final date? => isoDate(date),
          null => null,
        },
      },
  ],
  'timeOfDay': [
    for (final (hour, minute) in sampleTimes)
      {
        'hour': hour,
        'minute': minute,
        'h12': m.formatTimeOfDay(TimeOfDay(hour: hour, minute: minute)),
        'h24': m.formatTimeOfDay(
          TimeOfDay(hour: hour, minute: minute),
          alwaysUse24HourFormat: true,
        ),
      },
  ],
  'parseTime': [
    for (final text in sampleTimeTexts)
      {
        'text': text,
        'result': switch (Oito2TimeEntry.parseTime(
          text,
          am: m.anteMeridiemAbbreviation,
          pm: m.postMeridiemAbbreviation,
        )) {
          final time? => [time.hour, time.minute],
          null => null,
        },
      },
  ],
};

Map<String, Object> export(Oito2Localizations l, MaterialLocalizations m) => {
  'localeName': l.localeName,
  'material': {
    for (final MapEntry(:key, :value) in materialGetters.entries) key: value(m),
  },
  'dates': exportDates(m),
  'getters': {
    for (final MapEntry(:key, :value) in getters.entries) key: value(l),
  },
  'calls': [
    for (final (name, args, call) in calls())
      {'name': name, 'args': args, 'result': call(l)},
  ],
};

void main() {
  test('exports the localizations', () async {
    final portuguese = await GlobalMaterialLocalizations.delegate.load(
      const Locale('pt', 'BR'),
    );
    final file = writeFixture('l10n.json', {
      'en': export(
        const Oito2LocalizationsEn(),
        const DefaultMaterialLocalizations(),
      ),
      'pt-BR': export(const Oito2LocalizationsPtBr(), portuguese),
    });
    expect(file.existsSync(), isTrue);
  });
}
