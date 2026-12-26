import 'dart:async';
import 'dart:io';

import 'package:commander_ui/commander_ui.dart';
import 'package:mineral/utils.dart';
import 'package:mineral_cli/src/application/generators/command_source.dart';
import 'package:mineral_cli/src/application/prompts.dart';
import 'package:mineral_cli/src/domain/contracts/cli_command_contract.dart';
import 'package:mineral_cli/src/domain/entities/cli_command.dart';
import 'package:path/path.dart';
import 'package:recase/recase.dart';
import 'package:yaml/yaml.dart';

enum CommandType {
  declaration('Declaration'),
  definition('Definition');

  final String label;

  const CommandType(this.label);
}

enum ActionType { addGroup, addSubCommand, build }

typedef Action = ({ActionType action, String label});
const _definitionFormats = ['.json', '.yaml', '.yml'];

final class MakeCommand implements CliCommandContract {
  final _commander = Commander(level: Level.verbose);
  late ScreenManager _screenManager;

  @override
  String get name => 'make:command';

  @override
  String get description => 'Create a new command class';

  late String _filename;
  late Directory _location;
  late String _commandName;
  late String _commandDescription;

  String get _className => _filename.pascalCase;

  final List<Group> _groups = [];
  final List<SubCommand> _subCommands = [];

  @override
  Future<void> handle(List<MineralCommand> _, List<String> arguments) async {
    _screenManager = _commander.screen(title: 'Creating command…');
    _screenManager.enter();

    _filename =
        (arguments.firstOrNull ??
                await _commander.ask<String>(
                  'Enter the command filename',
                  defaultValue: 'foo_command',
                  validate: (validator) => validator.notEmpty(),
                ))
            .snakeCase;

    _location = await askDirectory(
      _commander,
      'Where would you like to create the command ?',
    );

    final commandType = await _commander.select<CommandType>(
      'What type of command would you like to create ?',
      options: CommandType.values,
      onDisplay: (type) => type.label,
      placeholder: 'search…',
    );

    return switch (commandType) {
      CommandType.declaration => _buildDeclaration(),
      CommandType.definition => _buildDefinition(),
    };
  }

  Future<void> _buildDeclaration() async {
    _commandName = await _commander.ask<String>(
      'Enter the command name',
      validate: (validator) => validator.notEmpty(),
    );

    _commandDescription = await _commander.ask<String>(
      'Enter the description',
      validate: (validator) => validator.notEmpty(),
    );

    await _drawMenu();
  }

  Future<void> _drawMenu() async {
    final action = await _commander.select<Action>(
      'What would you like to do ?',
      options: [
        (action: ActionType.addGroup, label: 'Add command group'),
        (action: ActionType.addSubCommand, label: 'Add subcommand'),
        (action: ActionType.build, label: 'Generate command'),
      ],
      onDisplay: (e) => e.label,
      placeholder: 'search…',
    );

    return switch (action.action) {
      ActionType.addGroup => _addGroup(),
      ActionType.addSubCommand => _addSubCommand(),
      ActionType.build => _buildDeclarationClass(),
    };
  }

  Future<void> _addGroup() async {
    final title = await _commander.ask(
      'Enter the group name',
      validate: (validator) => validator.notEmpty(),
    );

    stdout.writeln();

    final description = await _commander.ask(
      'Enter the group description',
      validate: (validator) => validator.notEmpty(),
    );

    _groups.add((label: title!, description: description!, commands: []));
    await _drawMenu();
  }

  Future<void> _addSubCommand() async {
    final name = await _commander.ask(
      'Enter the subcommand name',
      validate: (validator) => validator.notEmpty(),
    );

    final description = await _commander.ask(
      'Enter the subcommand description',
      validate: (validator) => validator.notEmpty(),
    );

    if (_groups.isNotEmpty) {
      final group = await _commander.select<Group>(
        'Select the group (optional)',
        options: [
          (label: 'No group', description: 'No group', commands: []),
          ..._groups,
        ],
        onDisplay: (element) => element.label,
        placeholder: 'search a group…',
      );

      if (group.label != 'No group') {
        group.commands.add((label: name!, description: description!));
      } else {
        _subCommands.add((label: name!, description: description!));
      }
    } else {
      _subCommands.add((label: name!, description: description!));
    }

    await _drawMenu();
  }

  Future<void> _buildDeclarationClass() => _createFileInDisk(
    () => buildDeclarationSource(
      className: _className,
      name: _commandName,
      description: _commandDescription,
      subCommands: _subCommands,
      groups: _groups,
    ),
  );

  Future<void> _buildDefinition() async {
    final sourceFiles = [
      for (final directory in [Directory('commands'), Directory('lib')])
        if (directory.existsSync())
          ...directory
              .listSync(recursive: true)
              .whereType<File>()
              .where(
                (file) => _definitionFormats.contains(extension(file.path)),
              ),
    ];

    if (sourceFiles.isEmpty) {
      _screenManager.leave();
      _commander.error(
        'No JSON or YAML file found in the "commands" and "lib" directories',
      );
      exitCode = 1;
      return;
    }

    final sourceFile = await _commander.select<File>(
      'What is the source file for your command ?',
      options: sourceFiles,
      onDisplay: (file) => file.path,
      placeholder: 'search…',
    );

    // JSON is valid YAML, one parser reads both.
    final content = await sourceFile.readAsYaml<Map<String, dynamic>>();
    final commands = switch (content['commands']) {
      final YamlMap commands => commands.keys.map((key) => '$key').toList(),
      _ => <String>[],
    };

    await _createFileInDisk(
      () => buildDefinitionSource(
        className: _className,
        path: posix.joinAll(split(sourceFile.path)),
        commands: commands,
      ),
    );
  }

  Future<void> _createFileInDisk(String Function() buildSource) async {
    _screenManager.leave();
    final task = await _commander.task();

    try {
      final file = await task.step(
        'Creating file…',
        callback: () => createSourceFile(_location, _filename, buildSource()),
      );

      task.success('Command created successfully in ${file.path}');
      stdout
        ..writeln()
        ..writeln('  client.register($_className.new);');
    } catch (error) {
      task.error('An error occurred while creating the file: $error');
      exitCode = 1;
    }
  }
}
