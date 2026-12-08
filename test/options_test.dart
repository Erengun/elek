import 'package:elek/src/options.dart';
import 'package:test/test.dart';

void main() {
  test('cache is on locally and off under CI', () {
    expect(RunnerOptions.parse(const <String>[]).noCache, isFalse);
    expect(
      RunnerOptions.parse(
        const <String>[],
        environment: const <String, String>{'CI': 'true'},
      ).noCache,
      isTrue,
    );
  });

  test('--cache opts back in under CI', () {
    expect(
      RunnerOptions.parse(
        const <String>['--cache'],
        environment: const <String, String>{'CI': 'true'},
      ).noCache,
      isFalse,
    );
  });

  test('arguments after -- go to the test command', () {
    final RunnerOptions o = RunnerOptions.parse(const <String>[
      '--shards',
      '3',
      '--',
      '--name',
      'x',
    ]);

    expect(o.shards, 3);
    expect(o.testArgs, <String>['--name', 'x']);
  });

  test('test arguments turn the cache off so a filtered file still runs', () {
    expect(
      RunnerOptions.parse(const <String>[
        '--cache',
        '--',
        '--name',
        'x',
      ]).noCache,
      isTrue,
    );
  });

  test('positional arguments before -- are test paths', () {
    final RunnerOptions o = RunnerOptions.parse(const <String>[
      'test/a',
      'test/b_test.dart',
    ]);

    expect(o.paths, <String>['test/a', 'test/b_test.dart']);
    expect(o.noCache, isFalse);
  });

  test('flag values are not paths', () {
    final RunnerOptions o = RunnerOptions.parse(const <String>[
      '--shards',
      '3',
      'test/a',
      '--store',
      'dir',
    ]);

    expect(o.paths, <String>['test/a']);
    expect(o.shards, 3);
    expect(
      RunnerOptions.parse(const <String>['test/a', '--shards', '3']).paths,
      <String>['test/a'],
    );
  });

  test('paths after -- stay test arguments', () {
    final RunnerOptions o = RunnerOptions.parse(const <String>['--', 'test/a']);

    expect(o.paths, isEmpty);
    expect(o.testArgs, <String>['test/a']);
    expect(o.noCache, isTrue);
  });

  test('unknown options before -- are reported, never taken as paths', () {
    final RunnerOptions o = RunnerOptions.parse(const <String>[
      '--name',
      'login',
      '-j',
      '4',
      '--cache',
    ]);

    expect(o.unknownOptions, <String>['--name', '-j']);
    expect(
      RunnerOptions.parse(const <String>['--cache']).unknownOptions,
      isEmpty,
    );
  });

  test('no paths by default', () {
    expect(RunnerOptions.parse(const <String>[]).paths, isEmpty);
  });
}
