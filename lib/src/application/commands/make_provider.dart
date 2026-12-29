import 'dart:io';

import 'package:commander_ui/prompt.dart';
import 'package:mineral_cli/src/application/generators/provider_source.dart';
import 'package:mineral_cli/src/application/prompts.dart';
import 'package:mineral_cli/src/domain/contracts/cli_command_contract.dart';
import 'package:mineral_cli/src/domain/entities/cli_command.dart';
import 'package:recase/recase.dart';

final class MakeProvider implements CliCommandContract {
  final InlineCommander _commander;

  MakeProvider(this._commander);

  @override
  String get name => 'make:provider';

  @override
  String get description => 'Create a new provider entrypoint';

  @override
  Future<void> handle(List<MineralCommand> _, List<String> arguments) async {
    final filename =
        (arguments.firstOrNull ??
                await _commander.ask(
                  'Enter the provider name',
                  validate: notEmpty,
                ))
            .snakeCase;

    final location = await askDirectory(
      _commander,
      'Where would you like to create the provider ?',
    );

    final className = '${filename.pascalCase}Provider';
    try {
      final file = await runTask(
        _commander,
        'Building provider class…',
        () => createSourceFile(
          location,
          '${filename}_provider',
          buildProviderSource(className: className),
        ),
      );

      _commander.success('Provider created successfully in ${file.path}');
      stdout
        ..writeln()
        ..writeln('  ClientBuilder().registerProvider($className.new)');
    } on Exception {
      exitCode = 1;
    }
  }
}
