import 'dart:io';

import 'package:commander_ui/prompt.dart';
import 'package:commander_ui/tui.dart' show NotATerminalException;
import 'package:mineral_cli/src/application/commands/create.dart';
import 'package:mineral_cli/src/application/commands/help.dart';
import 'package:mineral_cli/src/application/commands/make_command.dart';
import 'package:mineral_cli/src/application/commands/make_event.dart';
import 'package:mineral_cli/src/application/commands/make_provider.dart';
import 'package:mineral_cli/src/application/commands/make_state.dart';
import 'package:mineral_cli/src/domain/cli.dart';

void main(List<String> arguments) async {
  final commander = InlineCommander();
  final cli = Cli()
    ..registerCommand(CreateProject(commander))
    ..registerCommand(MakeEvent(commander))
    ..registerCommand(MakeCommand(commander))
    ..registerCommand(MakeProvider(commander))
    ..registerCommand(MakeState(commander))
    ..registerCommand(Help());

  try {
    await cli.handle(arguments);
  } on PromptCancelledException {
    exitCode = 130;
  } on NotATerminalException {
    // commander_ui already wrote the reason.
    exitCode = 1;
  } finally {
    await commander.dispose();
  }
}
