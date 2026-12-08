import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory pkg;

  setUp(() {
    pkg = Directory.systemTemp.createTempSync('cli_exit_test');
    File(p.join(pkg.path, 'pubspec.yaml')).writeAsStringSync('name: probe\n');
    File(p.join(pkg.path, 'test', 'a_test.dart')).createSync(recursive: true);
    Directory(p.join(pkg.path, 'test', 'empty')).createSync();
    Directory(p.join(pkg.path, 'lib')).createSync();
  });
  tearDown(() => pkg.deleteSync(recursive: true));

  Future<int> elek(List<String> args) async =>
      (await Process.run(Platform.resolvedExecutable, <String>[
        '--packages=${Isolate.packageConfigSync}',
        p.absolute('bin', 'elek.dart'),
        '--dry-run',
        ...args,
      ], workingDirectory: pkg.path)).exitCode;

  test('an unknown option before -- exits 64', () async {
    expect(await elek(<String>['--name', 'login']), 64);
  });

  test('a path outside test/ exits 64', () async {
    expect(await elek(<String>['lib']), 64);
  });

  test(
    'a path with no test files exits 79, even beside one that has',
    () async {
      expect(await elek(<String>['test/a_test.dart', 'test/empty']), 79);
    },
  );
}
