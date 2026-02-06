import '../engine/name_utils.dart';
import '../engine/type_inference.dart';

class ClassicGenerator {
  static Map<String, String> generate({
    required Schema schema,
    required bool generateFromJson,
    required bool generateToJson,
    required bool generateCopyWith,
  }) {
    final ordered = _orderModels(schema);

    final files = <String, String>{};
    for (final model in ordered) {
      final code = _generateOne(
        schema: schema,
        model: model,
        generateFromJson: generateFromJson,
        generateToJson: generateToJson,
        generateCopyWith: generateCopyWith,
      );

      files['${fileNameFromClass(model.className)}.dart'] = code;
    }

    files['response_all.dart'] = _barrelFile(ordered);
    return files;
  }

  static List<ModelDef> _orderModels(Schema schema) {
    final root = schema.models[schema.rootClassName]!;
    final visited = <String>{};
    final out = <ModelDef>[];

    void dfs(String name) {
      if (visited.contains(name)) return;
      visited.add(name);

      final m = schema.models[name];
      if (m == null) return;

      for (final f in m.fields) {
        if (f.type is ObjectType) dfs((f.type as ObjectType).className);
        if (f.type is ListType) {
          final inner = (f.type as ListType).inner;
          if (inner is ObjectType) dfs(inner.className);
        }
      }
      out.add(m);
    }

    dfs(root.className);
    return out.reversed.toList();
  }

  static String _barrelFile(List<ModelDef> ordered) {
    final b = StringBuffer();
    for (final m in ordered) {
      b.writeln("export '${fileNameFromClass(m.className)}.dart';");
    }
    return b.toString();
  }

  static String _generateOne({
    required Schema schema,
    required ModelDef model,
    required bool generateFromJson,
    required bool generateToJson,
    required bool generateCopyWith,
  }) {
    final b = StringBuffer();

    final imports = _importsForModel(model);
    for (final i in imports) {
      b.writeln(i);
    }
    if (imports.isNotEmpty) b.writeln();

    b.writeln('class ${model.className} {');

    for (final f in model.fields) {
      final t = f.type.asDartType(nullable: f.nullable);
      b.writeln('  final $t ${f.name};');
    }

    b.writeln();
    b.writeln('  const ${model.className}({');
    for (final f in model.fields) {
      b.writeln('    this.${f.name},');
    }
    b.writeln('  });');

    if (generateFromJson) {
      b.writeln();
      b.writeln(
        '  factory ${model.className}.fromJson(Map<String, dynamic> json) {',
      );
      b.writeln('    return ${model.className}(');
      for (final f in model.fields) {
        b.writeln('      ${f.name}: ${_fromJsonExpr(f)},');
      }
      b.writeln('    );');
      b.writeln('  }');
    }

    if (generateToJson) {
      b.writeln();
      b.writeln('  Map<String, dynamic> toJson() {');
      b.writeln('    return {');
      for (final f in model.fields) {
        b.writeln("      '${f.jsonKey}': ${_toJsonExpr(f)},");
      }
      b.writeln('    };');
      b.writeln('  }');
    }

    if (generateCopyWith) {
      b.writeln();
      b.writeln('  ${model.className} copyWith({');
      for (final f in model.fields) {
        final t = f.type.asDartType(nullable: true);
        b.writeln('    $t ${f.name},');
      }
      b.writeln('  }) {');
      b.writeln('    return ${model.className}(');
      for (final f in model.fields) {
        b.writeln('      ${f.name}: ${f.name} ?? this.${f.name},');
      }
      b.writeln('    );');
      b.writeln('  }');
    }

    b.writeln('}');
    return b.toString();
  }

  static List<String> _importsForModel(ModelDef model) {
    final imports = <String>{};
    for (final f in model.fields) {
      if (f.type is ObjectType) {
        final cn = (f.type as ObjectType).className;
        imports.add("import '${fileNameFromClass(cn)}.dart';");
      } else if (f.type is ListType) {
        final inner = (f.type as ListType).inner;
        if (inner is ObjectType) {
          imports.add("import '${fileNameFromClass(inner.className)}.dart';");
        }
      }
    }
    return imports.toList()..sort();
  }

  static String _fromJsonExpr(FieldDef f) {
    final k = f.jsonKey;

    if (f.type is PrimitiveType) {
      final t = (f.type as PrimitiveType).name;
      if (t == 'dynamic') return "json['$k']";
      return "json['$k'] as $t${f.nullable ? '?' : ''}";
    }

    if (f.type is ObjectType) {
      final cn = (f.type as ObjectType).className;
      if (f.nullable) {
        return "json['$k'] == null ? null : $cn.fromJson(json['$k'] as Map<String, dynamic>)";
      }
      return "$cn.fromJson(json['$k'] as Map<String, dynamic>)";
    }

    if (f.type is ListType) {
      final inner = (f.type as ListType).inner;

      if (inner is PrimitiveType) {
        final t = inner.name;
        if (f.nullable) {
          return "(json['$k'] as List?)?.map((e) => e as $t).toList()";
        }
        return "(json['$k'] as List).map((e) => e as $t).toList()";
      }

      if (inner is ObjectType) {
        final cn = inner.className;
        if (f.nullable) {
          return "(json['$k'] as List?)?.map((e) => $cn.fromJson(e as Map<String, dynamic>)).toList()";
        }
        return "(json['$k'] as List).map((e) => $cn.fromJson(e as Map<String, dynamic>)).toList()";
      }

      if (f.nullable) return "json['$k'] as List?";
      return "json['$k'] as List";
    }

    return "json['$k']";
  }

  static String _toJsonExpr(FieldDef f) {
    if (f.type is PrimitiveType) return f.name;

    if (f.type is ObjectType) {
      if (f.nullable) return '${f.name}?.toJson()';
      return '${f.name}.toJson()';
    }

    if (f.type is ListType) {
      final inner = (f.type as ListType).inner;

      if (inner is PrimitiveType) return f.name;

      if (inner is ObjectType) {
        if (f.nullable) return '${f.name}?.map((e) => e.toJson()).toList()';
        return '${f.name}.map((e) => e.toJson()).toList()';
      }

      return f.name;
    }

    return f.name;
  }
}
