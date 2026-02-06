import 'package:flutter/material.dart';

import '../state/app_state.dart';

class OptionsPanel extends StatelessWidget {
  final AppState state;
  final ValueChanged<AppState> onChanged;

  const OptionsPanel({super.key, required this.state, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: ListView(
          children: [
            const Text('Class name'),
            const SizedBox(height: 8),
            TextFormField(
              initialValue: state.rootClassName,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => onChanged(
                state.copyWith(
                  rootClassName: v.trim().isEmpty ? 'Response' : v.trim(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Choose a class content'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Classic'),
                  selected: state.mode == GeneratorMode.classic,
                  onSelected: (_) =>
                      onChanged(state.copyWith(mode: GeneratorMode.classic)),
                ),
                ChoiceChip(
                  label: const Text('Freezed'),
                  selected: state.mode == GeneratorMode.freezed,
                  onSelected: (_) =>
                      onChanged(state.copyWith(mode: GeneratorMode.freezed)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Options'),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Declare nullable types'),
              value: state.makeNullable,
              onChanged: (v) => onChanged(state.copyWith(makeNullable: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Generate fromJson'),
              value: state.generateFromJson,
              onChanged: (v) => onChanged(state.copyWith(generateFromJson: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Generate toJson'),
              value: state.generateToJson,
              onChanged: (v) => onChanged(state.copyWith(generateToJson: v)),
            ),
            if (state.mode == GeneratorMode.classic)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Generate copyWith'),
                value: state.generateCopyWith,
                onChanged: (v) =>
                    onChanged(state.copyWith(generateCopyWith: v)),
              ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () =>
                  onChanged(state.copyWith(jsonInput: state.jsonInput)),
              child: const Text('Regenerate'),
            ),
          ],
        ),
      ),
    );
  }
}
