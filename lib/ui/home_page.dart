import 'package:flutter/material.dart';

import '../state/app_state.dart';
import 'json_editor.dart';
import 'options_panel.dart';
import 'output_panel.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  AppState state = AppState.initial();
  String selectedFile = 'response_all.dart';

  void _rebuild(AppState next) {
    final rebuilt = next.rebuild();
    setState(() {
      state = rebuilt;
      if (!state.files.containsKey(selectedFile)) {
        selectedFile = state.files.keys.isNotEmpty
            ? state.files.keys.first
            : 'response_all.dart';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final files = state.files.keys.toList()..sort();

    return Scaffold(
      appBar: AppBar(title: const Text('DartJ Clone'), centerTitle: false),
      body: Row(
        children: [
          SizedBox(
            width: 320,
            child: OptionsPanel(state: state, onChanged: (s) => _rebuild(s)),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            flex: 2,
            child: JsonEditor(
              value: state.jsonInput,
              onChanged: (v) => _rebuild(state.copyWith(jsonInput: v)),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            flex: 3,
            child: OutputPanel(
              files: files,
              selectedFile: selectedFile,
              error: state.error,
              code: state.files[selectedFile] ?? '',
              onSelectFile: (f) => setState(() => selectedFile = f),
            ),
          ),
        ],
      ),
    );
  }
}
