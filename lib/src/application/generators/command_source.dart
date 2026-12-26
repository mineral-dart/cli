import 'package:code_builder/code_builder.dart';
import 'package:mineral_cli/src/application/generators/source.dart';
import 'package:recase/recase.dart';

typedef SubCommand = ({String label, String description});
typedef Group = ({String label, String description, List<SubCommand> commands});

/// Discord refuses spaces and capital letters in a command name.
String commandNameOf(String input) =>
    input.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '-');

String buildDeclarationSource({
  required String className,
  required String name,
  required String description,
  List<SubCommand> subCommands = const [],
  List<Group> groups = const [],
}) {
  final body = StringBuffer('return CommandDeclarationBuilder()')
    ..write(_identity(name, description));
  final handlers = <String>[];

  if (subCommands.isEmpty && groups.isEmpty) {
    handlers.add('handle');
    body.write('..setHandle(handle)');
  }

  for (final subCommand in subCommands) {
    final handler = _handlerName([subCommand.label]);
    handlers.add(handler);
    body.write(_subCommand(subCommand, handler));
  }

  for (final group in groups) {
    body
      ..write('..createGroup((group) { group')
      ..write(_identity(group.label, group.description));

    for (final subCommand in group.commands) {
      final handler = _handlerName([group.label, subCommand.label]);
      handlers.add(handler);
      body.write(_subCommand(subCommand, handler));
    }

    body.write('; })');
  }

  body.write(';');

  return renderSource([
    importOf('package:mineral/api.dart'),
    _commandClass(
      className: className,
      contract: 'CommandDeclaration',
      handlers: handlers,
      buildBody: '$body',
    ),
  ]);
}

/// [commands] are the keys found under `commands` in the file at [path].
String buildDefinitionSource({
  required String className,
  required String path,
  required List<String> commands,
}) {
  final body = StringBuffer('return CommandDefinitionBuilder()')
    ..write('..using(File(${stringLiteral(path)}))');

  for (final command in commands) {
    final handler = _handlerName(command.split('.'));
    body.write('..setHandler(${stringLiteral(command)}, $handler)');
  }

  body.write(';');

  return renderSource([
    importOf('dart:io'),
    importOf('package:mineral/api.dart'),
    _commandClass(
      className: className,
      contract: 'CommandDefinition',
      handlers: [
        for (final command in commands) _handlerName(command.split('.')),
      ],
      buildBody: '$body',
    ),
  ]);
}

String _identity(String name, String description) =>
    '..setName(${stringLiteral(commandNameOf(name))})'
    '..setDescription(${stringLiteral(description)})';

String _subCommand(SubCommand subCommand, String handler) =>
    '..addSubCommand((command) { command'
    '${_identity(subCommand.label, subCommand.description)}'
    '..setHandle($handler); })';

/// `handleRoleAdd` for the subcommand `add` of the group `role`. The prefix
/// keeps a subcommand named `build` or `new` from breaking the class.
String _handlerName(List<String> path) {
  final words = path.join(' ').replaceAll(RegExp('[^A-Za-z0-9]+'), ' ').trim();
  return words.isEmpty ? 'handle' : 'handle${words.pascalCase}';
}

Class _commandClass({
  required String className,
  required String contract,
  required List<String> handlers,
  required String buildBody,
}) => Class(
  (clazz) => clazz
    ..name = className
    ..modifier = ClassModifier.final$
    ..implements.add(refer(contract))
    ..methods.addAll([
      for (final handler in handlers)
        Method(
          (method) => method
            ..name = handler
            ..modifier = MethodModifier.async
            ..returns = refer('Future<void>')
            ..requiredParameters.addAll([
              parameterOf('GuildCommandContext', 'ctx'),
              parameterOf('CommandOptions', 'options'),
            ])
            ..body = const Code('// Your code here\n'),
        ),
      Method(
        (method) => method
          ..name = 'build'
          ..annotations.add(refer('override'))
          ..returns = refer('${contract}Builder')
          ..body = Code(buildBody),
      ),
    ]),
);
