import 'package:code_builder/code_builder.dart';
import 'package:mineral_cli/src/application/generators/source.dart';

/// Builds the contract `<name>Contract` and its implementation [className].
String buildStateSource({required String className, required String type}) {
  final initialValue = _initialValueOf(type);

  return renderSource([
    importOf('package:mineral/api.dart'),
    Class(
      (clazz) => clazz
        ..name = '${className}Contract'
        ..abstract = true
        ..modifier = ClassModifier.interface
        ..implements.add(refer('GlobalState<$type>')),
    ),
    Class(
      (clazz) => clazz
        ..name = className
        ..modifier = ClassModifier.final$
        ..implements.add(refer('${className}Contract'))
        ..fields.add(
          Field(
            (field) => field
              ..name = 'state'
              ..type = refer(type)
              ..late = initialValue == null
              ..assignment = initialValue == null ? null : Code(initialValue)
              ..annotations.add(refer('override')),
          ),
        ),
    ),
  ]);
}

/// `null` when [type] has no obvious initial value: the field is then `late`.
String? _initialValueOf(String type) => switch (type) {
  'int' || 'num' => '0',
  'double' => '0.0',
  'bool' => 'false',
  'String' => "''",
  _ when type.endsWith('?') => 'null',
  _ when type == 'List' || type.startsWith('List<') => '[]',
  _ when type == 'Map' || type.startsWith('Map<') => '{}',
  _ when type.startsWith('Set<') => '{}',
  _ => null,
};
