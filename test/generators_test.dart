@Timeout(Duration(minutes: 2))
library;

import 'package:mineral/events.dart';
import 'package:mineral_cli/src/application/generators/command_source.dart';
import 'package:mineral_cli/src/application/generators/event_source.dart';
import 'package:mineral_cli/src/application/generators/provider_source.dart';
import 'package:mineral_cli/src/application/generators/state_source.dart';
import 'package:recase/recase.dart';
import 'package:test/test.dart';

import 'generated_project.dart';

void main() {
  test('every event of mineral gives a class that compiles', () async {
    final project = GeneratedProject.create();

    for (final event in Event.values) {
      final filename = defaultEventFilename(event);
      project.write(
        'lib/$filename.dart',
        buildEventSource(event: event, className: filename.pascalCase),
      );
    }

    await project.expectNoIssue();
  });

  test('a provider compiles', () async {
    final project = GeneratedProject.create()
      ..write(
        'lib/ticket_provider.dart',
        buildProviderSource(className: 'TicketProvider'),
      )
      ..write('bin/main.dart', '''
import 'package:demo_bot/ticket_provider.dart';
import 'package:mineral/api.dart';

void main() => ClientBuilder().registerProvider(TicketProvider.new).build();
''');

    await project.expectNoIssue();
  });

  test('a state compiles and is registered under its contract', () async {
    final project = GeneratedProject.create();
    final types = [
      'int',
      'double',
      'bool',
      'String',
      'String?',
      'DateTime',
      'List<int>',
      'Map<String, int>',
      'Set<String>',
    ];

    for (final (index, type) in types.indexed) {
      project.write(
        'lib/s${index}_state.dart',
        buildStateSource(className: 'S${index}State', type: type),
      );
    }

    project.write('bin/main.dart', '''
import 'package:demo_bot/s0_state.dart';
import 'package:mineral/api.dart';

void main() {
  ClientBuilder().build().register<S0StateContract>(S0State.new);
}
''');

    await project.expectNoIssue();
  });

  group('commands', () {
    test('every shape of declaration compiles', () async {
      const add = (label: 'add', description: 'Add');
      const build = (label: 'build', description: r"It's a \ $trap");
      final sources = {
        'Simple': (<SubCommand>[], <Group>[]),
        'WithSubCommands': ([add, build], <Group>[]),
        'WithGroups': (
          <SubCommand>[],
          [
            (label: 'role', description: 'Roles', commands: [add]),
            (label: 'user', description: 'Users', commands: [add, build]),
          ],
        ),
        'WithBoth': (
          [add],
          [
            (label: 'role', description: 'Roles', commands: [add]),
            (label: 'empty', description: 'Empty', commands: <SubCommand>[]),
          ],
        ),
      };
      final project = GeneratedProject.create();

      for (final MapEntry(key: className, value: (subCommands, groups))
          in sources.entries) {
        project.write(
          'lib/${className.snakeCase}.dart',
          buildDeclarationSource(
            className: className,
            name: 'Ban User',
            description: "Ban a member, it's final",
            subCommands: subCommands,
            groups: groups,
          ),
        );
      }

      project.write('bin/main.dart', '''
import 'package:demo_bot/simple.dart';
import 'package:mineral/api.dart';

void main() => ClientBuilder().build().register(Simple.new);
''');

      await project.expectNoIssue();
    });

    test('a definition compiles', () async {
      final project = GeneratedProject.create()
        ..write(
          'lib/role_command.dart',
          buildDefinitionSource(
            className: 'RoleCommand',
            path: 'commands/role.json',
            commands: ['role', 'role.add', 'role.remove'],
          ),
        );

      await project.expectNoIssue();
    });

    test('a group keeps its name, its description and its commands', () {
      final source = buildDeclarationSource(
        className: 'Role',
        name: 'role',
        description: 'Manage roles',
        groups: [
          (
            label: 'color',
            description: 'Colors',
            commands: [(label: 'set', description: 'Set the color')],
          ),
        ],
      );

      expect(source, contains("..setName('color')"));
      expect(source, contains("..setDescription('Colors')"));
      expect(source, contains('..setHandle(handleColorSet)'));
    });

    test('the name follows the rules of Discord', () {
      expect(commandNameOf(' Ban  User '), 'ban-user');
      expect(commandNameOf('ban_user'), 'ban_user');
    });
  });
}
