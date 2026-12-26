@Timeout(Duration(minutes: 2))
library;

import 'dart:io';

import 'package:mineral/api.dart';
import 'package:mineral/contracts.dart';
import 'package:mineral_cli/src/application/commands/create.dart';
import 'package:mineral_cli/src/application/commands/project_setups/basic_preset.dart';
import 'package:mineral_cli/src/application/commands/project_setups/hexagonal_preset.dart';
import 'package:mineral_cli/src/application/commands/project_setups/preset.dart';
import 'package:mineral_cli/src/application/commands/project_setups/slim_preset.dart';
import 'package:path/path.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import 'generated_project.dart';

ProjectOptions optionsOf({bool useHmr = true}) => (
  name: GeneratedProject.name,
  token: 'secret',
  useHmr: useHmr,
  logLevel: LogLevel.info,
);

void main() {
  for (final preset in [SlimPreset(), BasicPreset(), HexagonalPreset()]) {
    test('the ${preset.name} preset compiles', () async {
      final project = GeneratedProject.create();

      await writeProject(project.root, preset, optionsOf());

      await project.expectNoIssue();
      for (final directory in preset.directories) {
        expect(
          Directory(join(project.root.path, directory)).existsSync(),
          isTrue,
        );
      }
    });
  }

  test('the environment holds the values mineral accepts', () {
    final lines = projectFiles(SlimPreset(), optionsOf())['.env']!.split('\n');

    expect(lines, contains('LOG_LEVEL=INFO'));
    expect(lines, contains('INTENT=${Intent.allNonPrivileged}'));
    expect(lines, contains('TOKEN=secret'));
  });

  test('the token stays out of the example and out of Git', () {
    final files = projectFiles(SlimPreset(), optionsOf());

    expect(files['.env.example'], isNot(contains('secret')));
    expect(files['.gitignore']!.split('\n'), contains('.env'));
  });

  test('hmr is set up only when asked', () {
    YamlMap pubspec({required bool useHmr}) =>
        loadYaml(
              projectFiles(
                SlimPreset(),
                optionsOf(useHmr: useHmr),
              )['pubspec.yaml']!,
            )
            as YamlMap;

    final enabled = pubspec(useHmr: true);
    expect(enabled['hmr'], {'entrypoint': 'bin/main.dart'});
    expect(enabled['dev_dependencies'], contains('hmr'));

    final disabled = pubspec(useHmr: false);
    expect(disabled.containsKey('hmr'), isFalse);
    expect(disabled['dev_dependencies'], isNot(contains('hmr')));
  });
}
