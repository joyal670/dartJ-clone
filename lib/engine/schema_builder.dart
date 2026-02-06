import 'name_utils.dart';
import 'type_inference.dart';

class SchemaBuilder {
  static Schema build({
    required String rootClassName,
    required dynamic json,
    required bool makeNullable,
  }) {
    final models = <String, ModelDef>{};
    final root = pascalCase(rootClassName);

    if (json is List) {
      final first = json.isNotEmpty ? json.first : <String, dynamic>{};
      if (first is Map<String, dynamic>) {
        _buildModel(root, first, models, makeNullable);
      } else {
        _buildModel(
          root,
          <String, dynamic>{'items': json},
          models,
          makeNullable,
        );
      }
    } else if (json is Map<String, dynamic>) {
      _buildModel(root, json, models, makeNullable);
    } else {
      _buildModel(root, <String, dynamic>{'value': json}, models, makeNullable);
    }

    return Schema(rootClassName: root, models: models);
  }

  static void _buildModel(
    String className,
    Map<String, dynamic> map,
    Map<String, ModelDef> models,
    bool makeNullable,
  ) {
    if (models.containsKey(className)) return;

    final fields = <FieldDef>[];

    for (final entry in map.entries) {
      final jsonKey = entry.key;
      final fieldName = safeDartIdentifier(jsonKey);
      final value = entry.value;

      final isNullable = makeNullable || value == null;
      final type = inferTypeFromValue(jsonKey, value);

      fields.add(
        FieldDef(
          jsonKey: jsonKey,
          name: fieldName,
          type: type,
          nullable: isNullable,
        ),
      );

      if (value is Map<String, dynamic>) {
        final nestedName = (type as ObjectType).className;
        _buildModel(nestedName, value, models, makeNullable);
      } else if (value is List) {
        final firstNonNull = value.firstWhere(
          (e) => e != null,
          orElse: () => null,
        );
        if (firstNonNull is Map<String, dynamic>) {
          final innerType = inferTypeFromValue(jsonKey, firstNonNull);
          if (innerType is ObjectType) {
            _buildModel(
              innerType.className,
              firstNonNull,
              models,
              makeNullable,
            );
          }
        }
      }
    }

    models[className] = ModelDef(className: className, fields: fields);
  }
}
