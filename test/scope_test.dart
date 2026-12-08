import 'dart:io';

import 'package:elek/src/scope.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory pkg;

  setUp(() {
    pkg = Directory.systemTemp.createTempSync('scope_test');
    for (final String rel in <String>[
      'test/l01/a_test.dart',
      'test/l01/sub/b_test.dart',
      'test/l02/c_test.dart',
      'lib/x.dart',
    ]) {
      File(p.join(pkg.path, rel)).createSync(recursive: true);
    }
    Directory(p.join(pkg.path, 'test', 'empty')).createSync();
  });
  tearDown(() => pkg.deleteSync(recursive: true));

  const List<String> tests = <String>[
    'l01/a_test.dart',
    'l01/sub/b_test.dart',
    'l02/c_test.dart',
  ];

  test('resolveScope makes paths relative to test/', () {
    expect(resolveScope(pkg.path, <String>['test/l01']), <String>['l01']);
    expect(
      resolveScope(pkg.path, <String>['test/l01/', './test/l01']),
      <String>['l01', 'l01'],
    );
    expect(resolveScope(pkg.path, <String>['test']), <String>['']);
    expect(resolveScope(pkg.path, <String>['test/l01/a_test.dart']), <String>[
      'l01/a_test.dart',
    ]);
  });

  test('resolveScope follows symlinks into test/', () {
    Link(p.join(pkg.path, 'alias')).createSync(p.join(pkg.path, 'test'));
    expect(resolveScope(pkg.path, <String>['alias/l01']), <String>['l01']);
    final String real = pkg.resolveSymbolicLinksSync();
    expect(
      resolveScope(pkg.path, <String>[p.join(real, 'test', 'l01')]),
      <String>['l01'],
    );
  });

  test('resolveScope rejects paths outside test/ and missing paths', () {
    expect(
      () => resolveScope(pkg.path, <String>['lib']),
      throwsA(isA<ScopeError>()),
    );
    expect(
      () => resolveScope(pkg.path, <String>['test/missing']),
      throwsA(isA<ScopeError>()),
    );
  });

  test('filterTests keeps files under a directory scope', () {
    expect(filterTests(tests, <String>['l01']), <String>[
      'l01/a_test.dart',
      'l01/sub/b_test.dart',
    ]);
  });

  test('filterTests does not match a sibling prefix', () {
    expect(filterTests(tests, <String>['l0']), isEmpty);
  });

  test('filterTests keeps a single file scope', () {
    expect(filterTests(tests, <String>['l01/a_test.dart']), <String>[
      'l01/a_test.dart',
    ]);
  });

  test('emptyScopes names each scope that matches no test file', () {
    expect(emptyScopes(tests, <String>['l01', 'empty']), <String>['empty']);
    expect(emptyScopes(tests, <String>['l01', '']), isEmpty);
  });

  test('filterTests keeps everything for no scope or the test/ root', () {
    expect(filterTests(tests, const <String>[]), tests);
    expect(filterTests(tests, <String>['']), tests);
  });
}
