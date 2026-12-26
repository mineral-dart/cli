import 'package:mineral_cli/src/application/commands/project_setups/preset.dart';

final class BasicPreset implements PresetContract {
  @override
  String get name => 'Basic';

  @override
  String get description => 'A basic preset for your project setup';

  @override
  List<String> get directories => const ['lib/commands', 'lib/services'];

  @override
  Map<String, String> files(ProjectOptions options) => {
    'bin/main.dart':
        '''
import 'package:${options.name}/events/ready.dart';
import 'package:mineral/api.dart';
import 'package:mineral_cache/providers/memory.dart';

void main() async {
  final client = ClientBuilder().setCache(MemoryProvider.new).build();

  client.register(Ready.new);

  await client.init();
}
''',
    'lib/events/ready.dart': r'''
import 'package:mineral/api.dart';
import 'package:mineral/container.dart';
import 'package:mineral/events.dart';

final class Ready extends ReadyEvent with Logger {
  @override
  Future<void> handle(Bot bot) async {
    logger.info('${bot.username} is ready! 🚀');
  }
}
''',
  };
}
