import 'dart:async';
import 'dart:io';

import 'package:commander_ui/commander_ui.dart';
import 'package:mineral_cli/src/application/generators/provider_source.dart';
import 'package:mineral_cli/src/application/prompts.dart';
import 'package:mineral_cli/src/domain/contracts/cli_command_contract.dart';
import 'package:mineral_cli/src/domain/entities/cli_command.dart';
import 'package:recase/recase.dart';

final class MakeProvider implements CliCommandContract {
  final _commander = Commander();

  @override
  String get name => 'make:provider';

  @override
  String get description => 'Create a new provider entrypoint';

  @override
  Future<void> handle(List<MineralCommand> _, List<String> arguments) async {
    final filename =
        (arguments.firstOrNull ??
                await _commander.ask<String>(
                  'Enter the provider name',
                  validate: (validator) => validator.notEmpty(),
                ))
            .snakeCase;

    final location = await askDirectory(
      _commander,
      'Where would you like to create the provider ?',
    );

    final className = '${filename.pascalCase}Provider';
    final task = await _commander.task();

    try {
      final file = await task.step(
        'Building provider class…',
        callback: () => createSourceFile(
          location,
          '${filename}_provider',
          buildProviderSource(className: className),
        ),
      );

      task.success('Provider created successfully in ${file.path}');
      stdout
        ..writeln()
        ..writeln('  ClientBuilder().registerProvider($className.new)');
    } catch (error) {
      task.error('An error occurred while creating the file: $error');
      exitCode = 1;
    }
  }
}
