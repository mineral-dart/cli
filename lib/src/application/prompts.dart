import 'dart:io';

import 'package:commander_ui/commander_ui.dart';

/// Asks in which directory of `lib` a file must be created. Asks nothing when
/// `lib` has no subdirectory.
Future<Directory> askDirectory(Commander commander, String message) async {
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
    onDisplay: (directory) => directory.path,
    placeholder: 'search…',
  );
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
