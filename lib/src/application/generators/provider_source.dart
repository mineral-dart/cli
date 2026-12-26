import 'package:code_builder/code_builder.dart';
import 'package:mineral_cli/src/application/generators/source.dart';

String buildProviderSource({required String className}) => renderSource([
  importOf('package:mineral/api.dart'),
  Class(
    (clazz) => clazz
      ..name = className
      ..modifier = ClassModifier.final$
      ..extend = refer('Provider')
      ..constructors.add(
        Constructor(
          (constructor) => constructor
            ..requiredParameters.add(parameterOf('Client', 'client'))
            ..body = const Code('// client.register(...);\n'),
        ),
      ),
  ),
]);
