import '../engine/name_utils.dart';
import '../engine/type_inference.dart';

class FreezedGenerator {
  static Map<String, String> generate({
    required Schema schema,
    required bool generateFromJson,
    required bool generateToJson,
  }) {
    final ordered = _orderModels(schema);

    final files = <String, String>{};
    for (final model in ordered) {
      final code = _generateOne(
        model: model,
        generateFromJson: generateFromJson,
        generateToJson: generateToJson,
      );
      files['${fileNameFromClass(model.className)}.dart'] = code;
    }

    files['response_all.dart'] = _barrelFile(ordered);
    files['build_instructions.txt'] = _buildInstructions(ordered);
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

  static String _buildInstructions(List<ModelDef> ordered) {
    final b = StringBuffer();
    b.writeln('Add these dependencies to pubspec.yaml:');
    b.writeln();
    b.writeln('dependencies:');
    b.writeln('  freezed_annotation: any');
    b.writeln('  json_annotation: any');
    b.writeln();
    b.writeln('dev_dependencies:');
    b.writeln('  build_runner: any');
    b.writeln('  freezed: any');
    b.writeln('  json_serializable: any');
    b.writeln();
    b.writeln('Then run:');
    b.writeln(
      'flutter pub run build_runner build --delete-conflicting-outputs',
    );
    return b.toString();
  }

  static String _generateOne({
    required ModelDef model,
    required bool generateFromJson,
    required bool generateToJson,
  }) {
    final b = StringBuffer();

    b.writeln("import 'package:freezed_annotation/freezed_annotation.dart';");

    final imports = _importsForModel(model);
    for (final i in imports) {
      b.writeln(i);
    }

    b.writeln();
    b.writeln("part '${fileNameFromClass(model.className)}.freezed.dart';");
    if (generateFromJson || generateToJson) {
      b.writeln("part '${fileNameFromClass(model.className)}.g.dart';");
    }

    b.writeln();
    b.writeln('@freezed');
    b.writeln('class ${model.className} with _\$${model.className} {');

    b.writeln('  const factory ${model.className}({');
    for (final f in model.fields) {
      final t = f.type.asDartType(nullable: f.nullable);
      b.writeln("    @JsonKey(name: '${f.jsonKey}') $t ${f.name},");
    }
    b.writeln('  }) = _${model.className};');

    if (generateFromJson) {
      b.writeln();
      b.writeln(
        '  factory ${model.className}.fromJson(Map<String, dynamic> json) => _\$${model.className}FromJson(json);',
      );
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
}
