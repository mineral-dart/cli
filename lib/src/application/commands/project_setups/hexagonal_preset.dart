import 'package:mineral_cli/src/application/commands/project_setups/preset.dart';

final class HexagonalPreset implements PresetContract {
  @override
  String get name => 'Hexagonal';

  @override
  String get description => 'A hexagonal preset for your project setup';

  @override
  List<String> get directories => const [
    'lib/domain',
    'lib/infrastructure',
    'lib/application',
  ];

  @override
  Map<String, String> files(ProjectOptions options) => const {
    'bin/main.dart': mainWithReadyListener,
  };
}
