import 'package:mineral_cli/src/application/commands/project_setups/preset.dart';

final class SlimPreset implements PresetContract {
  @override
  String get name => 'Slim';

  @override
  String get description => 'A slim preset for your project setup';

  @override
  List<String> get directories => const ['lib'];

  @override
  Map<String, String> files(ProjectOptions options) => const {
    'bin/main.dart': mainWithReadyListener,
  };
}
