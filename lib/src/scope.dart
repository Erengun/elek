// Narrows a run to the test paths given on the command line.

import 'dart:io';

import 'package:path/path.dart' as p;

/// A test path the run cannot use: outside `test/`, or not on disk.
final class ScopeError implements Exception {
  ScopeError(this.message);

  final String message;

  @override
  String toString() => message;
}

/// [paths] (relative to [pkgDir], as `dart test` takes them) relative to
/// `test/`, `/`-separated; `''` stands for `test/` itself.
List<String> resolveScope(String pkgDir, List<String> paths) {
  final String testDir = p.join(pkgDir, 'test');
  return <String>[
    for (final String path in paths) _relativeToTestDir(pkgDir, testDir, path),
  ];
}

String _relativeToTestDir(String pkgDir, String testDir, String path) {
  final String joined = p.join(pkgDir, path);
  if (FileSystemEntity.typeSync(joined) == FileSystemEntityType.notFound) {
    throw ScopeError('$path does not exist.');
  }
  // Compare real paths, so a symlink or a differently cased path on a
  // case-insensitive file system still lands inside test/.
  final String full = File(joined).resolveSymbolicLinksSync();
  final String root = Directory(testDir).resolveSymbolicLinksSync();
  if (!p.equals(full, root) && !p.isWithin(root, full)) {
    throw ScopeError('$path is outside test/.');
  }
  return p.equals(full, root)
      ? ''
      : p.split(p.relative(full, from: root)).join('/');
}

/// The entries of [scope] that no file in [tests] falls under.
List<String> emptyScopes(List<String> tests, List<String> scope) => <String>[
  for (final String s in scope)
    if (filterTests(tests, <String>[s]).isEmpty) s,
];

/// [tests] under one of [scope]; all of them when [scope] is empty.
List<String> filterTests(List<String> tests, List<String> scope) =>
    scope.isEmpty || scope.contains('')
    ? tests
    : <String>[
        for (final String t in tests)
          if (scope.any((String s) => t == s || t.startsWith('$s/'))) t,
      ];
