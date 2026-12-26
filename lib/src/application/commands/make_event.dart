import 'dart:async';
import 'dart:io';

import 'package:commander_ui/commander_ui.dart';
import 'package:mineral/events.dart' as events;
import 'package:mineral_cli/src/application/generators/event_source.dart';
import 'package:mineral_cli/src/application/prompts.dart';
import 'package:mineral_cli/src/domain/contracts/cli_command_contract.dart';
import 'package:mineral_cli/src/domain/entities/cli_command.dart';
import 'package:recase/recase.dart';

final class MakeEvent implements CliCommandContract {
  final _commander = Commander();

  @override
  String get name => 'make:event';

  @override
  String get description => 'Create a new event class';

  @override
  Future<void> handle(List<MineralCommand> _, List<String> arguments) async {
    final event = await _commander.select<events.Event>(
      'Choose your event to make it !',
      options: events.Event.values,
      onDisplay: eventClassName,
      placeholder: 'search…',
    );

    final filename =
        (arguments.firstOrNull ??
                await _commander.ask<String>(
                  'Enter the event name',
                  defaultValue: defaultEventFilename(event),
                  validate: (validator) => validator.notEmpty(),
                ))
            .snakeCase;

    final location = await askDirectory(
      _commander,
      'Where would you like to create the event ?',
    );

    final className = filename.pascalCase;
    final task = await _commander.task();

    try {
      final file = await task.step(
        'Building event class…',
        callback: () => createSourceFile(
          location,
          filename,
          buildEventSource(event: event, className: className),
        ),
      );

      task.success('Event created successfully in ${file.path}');
      stdout
        ..writeln()
        ..writeln('  client.register($className.new);');
    } catch (error) {
      task.error('An error occurred while creating the file: $error');
      exitCode = 1;
    }
  }
}
