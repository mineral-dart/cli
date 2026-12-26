import 'package:code_builder/code_builder.dart';
import 'package:dart_style/dart_style.dart';

final _formatter = DartFormatter(
  languageVersion: DartFormatter.latestLanguageVersion,
);

/// Renders [specs] as a formatted Dart source.
String renderSource(List<Spec> specs) {
  final library = Library((library) => library..body.addAll(specs));
  return _formatter.format(
    '${library.accept(DartEmitter(useNullSafetySyntax: true))}',
  );
}

Code importOf(String uri) => Code("import '$uri';\n");

/// [value] as a single-quoted Dart string literal.
String stringLiteral(String value) {
  final escaped = value
      .replaceAll(r'\', r'\\')
      .replaceAll("'", r"\'")
      .replaceAll(r'$', r'\$')
      .replaceAll('\n', r'\n');
  return "'$escaped'";
}

Parameter parameterOf(String type, String name) => Parameter(
  (parameter) => parameter
    ..name = name
    ..type = refer(type),
);
