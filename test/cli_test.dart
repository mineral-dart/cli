import 'dart:io';

import 'package:path/path.dart';
import 'package:test/test.dart';

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('mineral_cli_');
    addTearDown(() => root.deleteSync(recursive: true));
  });

  Future<ProcessResult> mineral(List<String> arguments) => Process.run(
    Platform.resolvedExecutable,
    [absolute('bin/cli.dart'), ...arguments],
    workingDirectory: root.path,
  );

  test('a make command with its answers runs without a terminal', () async {
    final created = await mineral(['make:provider', 'ticket']);

    expect(created.exitCode, 0, reason: '${created.stderr}');
    expect(created.stdout, contains('registerProvider(TicketProvider.new)'));
    final file = File(join(root.path, 'lib', 'ticket_provider.dart'));
    expect(file.readAsStringSync(), contains('class TicketProvider'));

    final again = await mineral(['make:provider', 'ticket']);

    expect(again.exitCode, 1);
    expect(again.stdout, contains('The file already exists'));
  });

  test('a question without a terminal ends with a message', () async {
    final result = await mineral(['make:provider']);

    expect(result.exitCode, 1);
    expect(result.stderr, contains('interactive terminal'));
    expect(result.stderr, isNot(contains('#0')));
  });
}
