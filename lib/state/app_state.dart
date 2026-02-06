import 'dart:convert';

import '../engine/schema_builder.dart';
import '../generator/classic_generator.dart';
import '../generator/freezed_generator.dart';

enum GeneratorMode { classic, freezed }

class AppState {
  final GeneratorMode mode;
  final String rootClassName;
  final bool makeNullable;
  final bool generateFromJson;
  final bool generateToJson;
  final bool generateCopyWith;

  final String jsonInput;

  final Map<String, String> files;
  final String? error;

  const AppState({
    required this.mode,
    required this.rootClassName,
    required this.makeNullable,
    required this.generateFromJson,
    required this.generateToJson,
    required this.generateCopyWith,
    required this.jsonInput,
    required this.files,
    required this.error,
  });

  factory AppState.initial() {
    const sample = '''
[
  {
    "id": 1,
    "name": "Leanne Graham",
    "username": "Bret",
    "email": "Sincere@april.biz",
    "address": {
      "street": "Kulas Light",
      "suite": "Apt. 556",
      "city": "Gwenborough",
      "zipcode": "92998-3874",
      "geo": { "lat": "-37.3159", "lng": "81.1496" }
    },
    "phone": "1-770-736-8031 x56442",
    "website": "hildegard.org",
    "company": {
      "name": "Romaguera-Crona",
      "catchPhrase": "Multi-layered client-server neural-net",
      "bs": "harness real-time e-markets"
    }
  }
]
''';

    final s = AppState(
      mode: GeneratorMode.classic,
      rootClassName: 'Response',
      makeNullable: true,
      generateFromJson: true,
      generateToJson: true,
      generateCopyWith: true,
      jsonInput: sample,
      files: const {},
      error: null,
    );

    return s.rebuild();
  }

  AppState copyWith({
    GeneratorMode? mode,
    String? rootClassName,
    bool? makeNullable,
    bool? generateFromJson,
    bool? generateToJson,
    bool? generateCopyWith,
    String? jsonInput,
    Map<String, String>? files,
    String? error,
  }) {
    return AppState(
      mode: mode ?? this.mode,
      rootClassName: rootClassName ?? this.rootClassName,
      makeNullable: makeNullable ?? this.makeNullable,
      generateFromJson: generateFromJson ?? this.generateFromJson,
      generateToJson: generateToJson ?? this.generateToJson,
      generateCopyWith: generateCopyWith ?? this.generateCopyWith,
      jsonInput: jsonInput ?? this.jsonInput,
      files: files ?? this.files,
      error: error,
    );
  }

  AppState rebuild() {
    try {
      final dynamic parsed = jsonDecode(
        jsonInput.trim().isEmpty ? '{}' : jsonInput,
      );

      final schema = SchemaBuilder.build(
        rootClassName: rootClassName,
        json: parsed,
        makeNullable: makeNullable,
      );

      final Map<String, String> out = switch (mode) {
        GeneratorMode.classic => ClassicGenerator.generate(
          schema: schema,
          generateFromJson: generateFromJson,
          generateToJson: generateToJson,
          generateCopyWith: generateCopyWith,
        ),
        GeneratorMode.freezed => FreezedGenerator.generate(
          schema: schema,
          generateFromJson: generateFromJson,
          generateToJson: generateToJson,
        ),
      };

      return copyWith(files: out, error: null);
    } catch (e) {
      return copyWith(files: const {}, error: e.toString());
    }
  }
}
