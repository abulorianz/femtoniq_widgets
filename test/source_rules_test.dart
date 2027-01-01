import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/source_rules.dart';

const String _path = 'lib/src/a.dart';

List<String> _faults(String source, {bool isListed = false}) => sourceFaults(
  _path,
  source,
  notifierFiles: isListed ? const <String>{_path} : const <String>{},
);

void main() {
  test('every file of lib/ keeps the rules', () {
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .toList();
    expect(files, isNotEmpty);
    expect(<String>[
      for (final file in files)
        ...sourceFaults(
          file.path.replaceAll(r'\', '/'),
          file.readAsStringSync(),
        ),
    ], isEmpty);
  });

  test('every file in the list is there and still needs it', () {
    for (final path in filesWithNotifiers) {
      expect(File(path).existsSync(), isTrue, reason: path);
      expect(
        File(path).readAsStringSync(),
        contains('ValueNotifier'),
        reason: path,
      );
    }
  });

  group('the names of apps', () {
    for (final text in <String>[
      'class MowalledButton {}',
      '// Taken from DENAR.',
      '/// (owner decision 2026-12-23)',
      "const a = 'مولد';",
    ]) {
      test('"$text" is refused', () => expect(_faults(text), hasLength(1)));
    }

    test('a longer word is not', () {
      expect(_faults('final a = pipelineOwner;'), isEmpty);
    });
  });

  group('imports', () {
    for (final uri in <String>[
      'package:flutter_bloc/flutter_bloc.dart',
      'package:http/http.dart',
      'dart:io',
    ]) {
      test('$uri is refused', () {
        expect(_faults("import '$uri';"), <String>[
          '$_path: may not import $uri',
        ]);
      });
    }

    test('Flutter, material_ui, dart:math and the package itself pass', () {
      expect(
        _faults('''
import 'dart:math' as math;

import 'package:femtoniq_widgets/femtoniq_widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'b.dart';
'''),
        isEmpty,
      );
    });
  });

  group("a widget's own state", () {
    const good = '''
final ValueNotifier<bool> _hidden = ValueNotifier<bool>(true);
void dispose() {
  _hidden.dispose();
}
''';

    test('setState is refused, and a word about it is not', () {
      expect(_faults('setState(() {});'), hasLength(1));
      expect(_faults('// no setState() here'), isEmpty);
    });

    test('a notifier passes only in a listed file', () {
      expect(_faults(good, isListed: true), isEmpty);
      expect(_faults(good), hasLength(1));
    });

    test('a nested type and a late field pass', () {
      expect(
        _faults(
          'late final ValueNotifier<Set<int>> _a = ValueNotifier<Set<int>>(\n'
          '  <int>{},\n);\nvoid dispose() {\n  _a.dispose();\n}',
          isListed: true,
        ),
        isEmpty,
      );
    });

    test('one that is not disposed is refused', () {
      expect(
        _faults(
          'final ValueNotifier<bool> _a = ValueNotifier<bool>(true);',
          isListed: true,
        ),
        <String>['$_path: _a is not disposed'],
      );
    });

    test("another field's dispose does not count", () {
      expect(
        _faults(
          'final ValueNotifier<bool> _a = ValueNotifier<bool>(true);\n'
          'void dispose() {\n  _b_a.dispose();\n}',
          isListed: true,
        ),
        hasLength(1),
      );
    });

    test('a public one is refused', () {
      expect(
        _faults(
          'final ValueNotifier<bool> a = ValueNotifier<bool>(true);',
          isListed: true,
        ),
        hasLength(1),
      );
    });
  });
}
