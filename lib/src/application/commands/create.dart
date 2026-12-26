import 'dart:async';
import 'dart:io';

import 'package:commander_ui/commander_ui.dart';
import 'package:mineral/contracts.dart';
import 'package:mineral_cli/src/application/commands/project_setups/basic_preset.dart';
import 'package:mineral_cli/src/application/commands/project_setups/hexagonal_preset.dart';
import 'package:mineral_cli/src/application/commands/project_setups/preset.dart';
import 'package:mineral_cli/src/application/commands/project_setups/slim_preset.dart';
import 'package:mineral_cli/src/domain/contracts/cli_command_contract.dart';
import 'package:mineral_cli/src/domain/entities/cli_command.dart';
import 'package:path/path.dart';
import 'package:recase/recase.dart';

final class CreateProject implements CliCommandContract {
  @override
  String get name => 'create';

  @override
  String get description => 'Create a new project';

  @override
  Future<void> handle(List<MineralCommand> _, List<String> arguments) async {
    final commander = Commander(level: Level.verbose);

    final projectName =
        (arguments.firstOrNull ??
                await commander.ask<String>(
                  'Enter the project name :',
                  defaultValue: 'mineral_project',
                  validate: (validator) => validator.notEmpty(
                    message: 'The project name cannot be empty',
                  ),
                ))
            .snakeCase;

    final directory = Directory(projectName);
    if (directory.existsSync() && directory.listSync().isNotEmpty) {
      commander.error('The directory "$projectName" is not empty');
      exitCode = 1;
      return;
    }

    final token = await commander.ask<String?>(
      'Enter your bot token :',
      hidden: true,
    );

    final useHmr = await commander.swap(
      'Would you like to enable HMR ?',
      defaultValue: true,
    );

    final logLevel = await commander.select<LogLevel>(
      'Choose your log level',
      defaultValue: LogLevel.info,
      options: [
        for (final level in LogLevel.values)
          if (level != LogLevel.unknown) level,
      ],
      onDisplay: (level) => level.name,
      placeholder: 'search log level…',
    );

    final preset = await commander.select<PresetContract>(
      'Choose your project preset',
      options: [SlimPreset(), BasicPreset(), HexagonalPreset()],
      onDisplay: (preset) => preset.name,
      placeholder: 'search preset…',
    );

    final task = await commander.task();

    await task.step(
      'Creating project…',
      callback: () => writeProject(directory, preset, (
        name: projectName,
        token: token ?? '',
        useHmr: useHmr,
        logLevel: logLevel,
      )),
    );

    final pubGet = await task.step(
      'Fetching dependencies…',
      callback: () => Process.run(
        'dart',
        ['pub', 'get'],
        workingDirectory: directory.path,
        runInShell: Platform.isWindows,
      ),
    );

    if (pubGet.exitCode != 0) {
      task.error('Project created, but "dart pub get" failed');
      stderr.writeln(pubGet.stderr);
      exitCode = 1;
      return;
    }

    task.success('Project created !');
    stdout
      ..writeln()
      ..writeln('  cd $projectName')
      ..writeln(useHmr ? '  dart run hmr' : '  dart run bin/main.dart');
  }
}

Future<void> writeProject(
  Directory root,
  PresetContract preset,
  ProjectOptions options,
) async {
  for (final directory in preset.directories) {
    await Directory(join(root.path, directory)).create(recursive: true);
  }

  for (final MapEntry(key: path, value: content) in projectFiles(
    preset,
    options,
  ).entries) {
    final file = File(join(root.path, path));
    await file.create(recursive: true);
    await file.writeAsString(content);
  }
}
