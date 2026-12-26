import 'dart:async';
import 'dart:io';

import 'package:commander_ui/commander_ui.dart';
import 'package:mineral_cli/src/application/generators/state_source.dart';
import 'package:mineral_cli/src/application/prompts.dart';
import 'package:mineral_cli/src/domain/contracts/cli_command_contract.dart';
import 'package:mineral_cli/src/domain/entities/cli_command.dart';
import 'package:recase/recase.dart';

final class MakeState implements CliCommandContract {
  final _commander = Commander(level: Level.verbose);

  @override
  String get name => 'make:state';

  @override
  String get description => 'Create a new global state';

  @override
  Future<void> handle(List<MineralCommand> _, List<String> arguments) async {
    final screenManager = _commander.screen(title: 'Creating state…');
    screenManager.enter();

    final filename =
        (arguments.firstOrNull ??
                await _commander.ask<String>(
                  'Enter the state name',
                  validate: (validator) => validator.notEmpty(),
                ))
            .snakeCase;

    final type = await _commander.ask<String>(
      'Enter the state type',
      validate: (validator) => validator.notEmpty(),
    );

    final location = await askDirectory(
      _commander,
      'Where would you like to create the state ?',
    );

    screenManager.leave();

    final className = '${filename.pascalCase}State';
    final task = await _commander.task();

    try {
      final file = await task.step(
        'Building state class…',
        callback: () => createSourceFile(
          location,
          '${filename}_state',
          buildStateSource(className: className, type: type.trim()),
        ),
      );

      task.success('State created successfully in ${file.path}');
      stdout
        ..writeln()
        ..writeln('  client.register<${className}Contract>($className.new);');
    } catch (error) {
      task.error('An error occurred while creating the file: $error');
      exitCode = 1;
    }
  }
}
