import 'dart:io';

import 'package:commander_ui/prompt.dart';

/// Asks in which directory of `lib` a file must be created. Asks nothing when
/// `lib` has no subdirectory.
Future<Directory> askDirectory(
  InlineCommander commander,
  String message,
) async {
  final lib = Directory('lib');
  final directories = lib.existsSync()
      ? lib.listSync(recursive: true).whereType<Directory>().toList()
      : <Directory>[];

  if (directories.isEmpty) {
    return lib;
  }

  return commander.select<Directory>(
    message,
    options: [lib, ...directories],
    display: (directory) => directory.path,
    filterable: true,
  );
}

/// Refuses an empty answer.
String? notEmpty(String value) =>
    value.trim().isEmpty ? 'A value is required' : null;

/// Runs [work] behind a spinner, or without it when there is no terminal, in a
/// script for example. An error is displayed, then thrown again.
Future<T> runTask<T>(
  InlineCommander commander,
  String description,
  Future<T> Function() work,
) async {
  if (stdin.hasTerminal && stdout.hasTerminal) {
    return commander.task(description, work);
  }

  try {
    return await work();
  } catch (error) {
    commander.error('$description: $error');
    rethrow;
  }
}

/// Writes [source] in [directory], and refuses to replace an existing file.
Future<File> createSourceFile(
  Directory directory,
  String filename,
  String source,
) async {
  final file = File('${directory.path}/$filename.dart');
  if (file.existsSync()) {
    throw FileSystemException('The file already exists', file.path);
  }

  await file.create(recursive: true);
  return file.writeAsString(source);
}
