import 'package:mineral/api.dart';
import 'package:mineral/contracts.dart';

typedef ProjectOptions = ({
  String name,
  String token,
  bool useHmr,
  LogLevel logLevel,
});

abstract interface class PresetContract {
  String get name;

  String get description;

  /// Empty directories created next to the files.
  List<String> get directories;

  /// Content of each file, keyed by its path from the project root.
  Map<String, String> files(ProjectOptions options);
}

/// Every file of a project built from [preset].
Map<String, String> projectFiles(
  PresetContract preset,
  ProjectOptions options,
) => {
  'pubspec.yaml': _pubspec(preset, options),
  '.env': _environment(options, options.token),
  '.env.example': _environment(options, 'your_token_here'),
  '.gitignore': _gitignore,
  ...preset.files(options),
};

/// The `main.dart` of the presets that log a message when the bot is ready.
const mainWithReadyListener = r'''
import 'package:mineral/api.dart';
import 'package:mineral_cache/providers/memory.dart';

void main() async {
  final client = ClientBuilder().setCache(MemoryProvider.new).build();

  client.events.ready((Bot bot) {
    client.logger.info('${bot.username} is ready! 🚀');
  });

  await client.init();
}
''';

String _pubspec(PresetContract preset, ProjectOptions options) =>
    '''
name: ${options.name}
description: A ${preset.name.toLowerCase()} mineral application.
version: 0.0.1
publish_to: none

environment:
  sdk: ">=3.9.0 <4.0.0"
${options.useHmr ? '\nhmr:\n  entrypoint: bin/main.dart\n' : ''}
dependencies:
  mineral: ^5.3.0
  mineral_cache: ^3.0.0

dev_dependencies:
${options.useHmr ? '  hmr: ^2.1.0\n' : ''}  lints: ^6.0.0
  test: ^1.28.0
''';

String _environment(ProjectOptions options, String token) =>
    '''
DART_ENV=development
DISCORD_REST_API_VERSION=10
DISCORD_WS_VERSION=10
INTENT=${Intent.allNonPrivileged}
LOG_LEVEL=${options.logLevel.value}
TOKEN=$token
''';

const _gitignore = '''
*.iml
.dart_tool/
.env
.idea/
build/
pubspec.lock
*.log
''';
