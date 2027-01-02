/// The files of `lib/` that may hold a [ValueNotifier] for a widget's own small
/// state. A new one is added here on purpose, in the change that needs it.
const Set<String> filesWithNotifiers = <String>{
  'lib/src/dialogs/fq_copy_lines_dialog.dart',
  'lib/src/dialogs/fq_sheet.dart',
  'lib/src/dialogs/fq_text_input_dialog.dart',
  'lib/src/fields/fq_combo_box.dart',
  'lib/src/fields/fq_passcode_field.dart',
  'lib/src/pages/fq_page.dart',
};

/// The packages that `lib/` may import.
const Set<String> allowedPackages = <String>{
  'femtoniq_widgets',
  'flutter',
  'material_ui',
};

final RegExp _comment = RegExp(r'//[^\n]*|/\*[\s\S]*?\*/');
final RegExp _import = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);
final RegExp _appName = RegExp(
  r'mowalled|denar|dinar|fateen|مولد|دينار|\bowner\b',
  caseSensitive: false,
);
final RegExp _notifier = RegExp(r'\bValueNotifier\b');
final RegExp _notifierField = RegExp(
  r'^\s*(?:late\s+)?final\s+(?:ValueNotifier<.+>\s+)?(_\w+)\s*=\s*ValueNotifier\b',
  multiLine: true,
);

/// What is wrong in one file of `lib/`, named by its [path] from the package's
/// root with `/` between folders. Empty when nothing is.
List<String> sourceFaults(
  String path,
  String source, {
  Set<String> notifierFiles = filesWithNotifiers,
}) {
  final code = source.replaceAll(_comment, '');
  final faults = <String>[];

  // Comments count here: they are published too.
  for (final match in _appName.allMatches(source)) {
    faults.add('$path: names an app or its owner: "${match[0]}"');
  }

  // Read from the whole source: a `//` inside an address is no comment.
  for (final match in _import.allMatches(source)) {
    final uri = match[1]!;
    if (!uri.contains(':')) continue;
    final package = uri.startsWith('package:')
        ? uri.substring('package:'.length).split('/').first
        : null;
    final isAllowed = package == null
        ? uri != 'dart:io' && uri != 'dart:html' && uri != 'dart:ffi'
        : allowedPackages.contains(package);
    if (!isAllowed) faults.add('$path: may not import $uri');
  }

  if (RegExp(r'\bsetState\s*\(').hasMatch(code)) {
    faults.add('$path: uses setState');
  }

  if (_notifier.hasMatch(code)) {
    if (!notifierFiles.contains(path)) {
      faults.add('$path: holds a ValueNotifier and is not in the list');
    }
    final created = RegExp(r'\bValueNotifier(?:<[^=;(]*>)?\s*\(')
        .allMatches(code)
        .length;
    final fields = _notifierField.allMatches(code).toList();
    if (fields.length != created) {
      faults.add('$path: a ValueNotifier that is not a private final field');
    }
    for (final field in fields) {
      final name = field[1]!;
      final isDisposed = RegExp(
        '(?<!\\w)${RegExp.escape(name)}\\s*\\.\\.?\\s*dispose\\s*\\(',
      ).hasMatch(code);
      if (!isDisposed) faults.add('$path: $name is not disposed');
    }
  }
  return faults;
}
