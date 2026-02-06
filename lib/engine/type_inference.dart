import 'name_utils.dart';

sealed class TypeRef {
  const TypeRef();
  String asDartType({required bool nullable});
}

class PrimitiveType extends TypeRef {
  final String name;
  const PrimitiveType(this.name);

  @override
  String asDartType({required bool nullable}) => '$name${nullable ? '?' : ''}';
}

class ObjectType extends TypeRef {
  final String className;
  const ObjectType(this.className);

  @override
  String asDartType({required bool nullable}) =>
      '$className${nullable ? '?' : ''}';
}

class ListType extends TypeRef {
  final TypeRef inner;
  const ListType(this.inner);

  @override
  String asDartType({required bool nullable}) {
    final innerType = inner.asDartType(nullable: false);
    return 'List<$innerType>${nullable ? '?' : ''}';
  }
}

class FieldDef {
  final String jsonKey;
  final String name;
  final TypeRef type;
  final bool nullable;

  const FieldDef({
    required this.jsonKey,
    required this.name,
    required this.type,
    required this.nullable,
  });
}

class ModelDef {
  final String className;
  final List<FieldDef> fields;

  const ModelDef({required this.className, required this.fields});
}

class Schema {
  final String rootClassName;
  final Map<String, ModelDef> models;

  const Schema({required this.rootClassName, required this.models});
}

TypeRef inferTypeFromValue(String keyForNaming, dynamic value) {
  if (value == null) return const PrimitiveType('dynamic');
  if (value is bool) return const PrimitiveType('bool');
  if (value is int) return const PrimitiveType('int');
  if (value is double) return const PrimitiveType('double');
  if (value is num) return const PrimitiveType('num');
  if (value is String) return const PrimitiveType('String');

  if (value is Map) {
    return ObjectType(pascalCase(keyForNaming));
  }

  if (value is List) {
    if (value.isEmpty) return const ListType(PrimitiveType('dynamic'));
    final firstNonNull = value.firstWhere((e) => e != null, orElse: () => null);
    if (firstNonNull == null) return const ListType(PrimitiveType('dynamic'));
    return ListType(inferTypeFromValue(keyForNaming, firstNonNull));
  }

  return const PrimitiveType('dynamic');
}
