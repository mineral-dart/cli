import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart';
import 'package:test/test.dart';

/// A project in a temporary directory, analyzed against the version of mineral
/// resolved for this package. No network access is needed.
final class GeneratedProject {
  static const name = 'demo_bot';

  final Directory root;

  GeneratedProject._(this.root);

  factory GeneratedProject.create() {
    final root = Directory.systemTemp.createTempSync('mineral_cli_');
    addTearDown(() => root.deleteSync(recursive: true));

    return GeneratedProject._(root)
      ..write('pubspec.yaml', 'name: $name\nenvironment:\n  sdk: ^3.9.0\n')
      .._linkPackages();
  }

  void write(String path, String content) => File(join(root.path, path))
    ..createSync(recursive: true)
    ..writeAsStringSync(content);

  Future<void> expectNoIssue() async {
    final result = await Process.run(Platform.resolvedExecutable, [
      'analyze',
      '--fatal-infos',
      root.path,
    ]);

    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
  }

  void _linkPackages() {
    final source = File('.dart_tool/package_config.json').absolute;
    final config =
        jsonDecode(source.readAsStringSync()) as Map<String, dynamic>;
    final packages = (config['packages'] as List).cast<Map<String, dynamic>>();

    config['packages'] = [
      for (final package in packages)
        if (package['name'] != 'mineral_cli')
          {
            ...package,
            'rootUri': '${source.uri.resolve(package['rootUri'] as String)}',
          },
      {
        'name': name,
        'rootUri': '../',
        'packageUri': 'lib/',
        'languageVersion': '3.9',
      },
    ];

    write('.dart_tool/package_config.json', jsonEncode(config));
  }
}
