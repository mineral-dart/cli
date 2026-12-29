import 'dart:io';

import 'package:commander_ui/prompt.dart';
import 'package:mineral_cli/src/application/generators/state_source.dart';
import 'package:mineral_cli/src/application/prompts.dart';
import 'package:mineral_cli/src/domain/contracts/cli_command_contract.dart';
import 'package:mineral_cli/src/domain/entities/cli_command.dart';
import 'package:recase/recase.dart';

final class MakeState implements CliCommandContract {
  final InlineCommander _commander;

  MakeState(this._commander);

  @override
  String get name => 'make:state';

  @override
  String get description => 'Create a new global state';

  @override
  Future<void> handle(List<MineralCommand> _, List<String> arguments) async {
    final filename =
        (arguments.firstOrNull ??
                await _commander.ask(
                  'Enter the state name',
                  validate: notEmpty,
                ))
            .snakeCase;

    final type = await _commander.ask(
      'Enter the state type',
      validate: notEmpty,
    );

    final location = await askDirectory(
      _commander,
      'Where would you like to create the state ?',
    );

    final className = '${filename.pascalCase}State';
    try {
      final file = await runTask(
        _commander,
        'Building state class…',
        () => createSourceFile(
          location,
          '${filename}_state',
          buildStateSource(className: className, type: type.trim()),
        ),
      );

      _commander.success('State created successfully in ${file.path}');
      stdout
        ..writeln()
        ..writeln('  client.register<${className}Contract>($className.new);');
    } on Exception {
      exitCode = 1;
    }
  }
}
