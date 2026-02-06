String pascalCase(String input) {
  final cleaned = input
      .replaceAll(RegExp(r'[^a-zA-Z0-9_ ]'), ' ')
      .replaceAll(RegExp(r'[\s_]+'), ' ')
      .trim();

  if (cleaned.isEmpty) return 'Model';

  final parts = cleaned.split(' ').where((e) => e.isNotEmpty).toList();
  final out = parts.map((p) {
    final s = p.trim();
    if (s.isEmpty) return '';
    final first = s.substring(0, 1).toUpperCase();
    final rest = s.length > 1 ? s.substring(1) : '';
    return '$first$rest';
  }).join();

  final startsWithDigit = RegExp(r'^\d').hasMatch(out);
  return startsWithDigit ? 'Model$out' : out;
}

String camelCase(String input) {
  final p = pascalCase(input);
  if (p.isEmpty) return 'field';
  return p.substring(0, 1).toLowerCase() + p.substring(1);
}

String safeDartIdentifier(String raw) {
  final id = camelCase(raw);
  const reserved = {
    'class',
    'enum',
    'extends',
    'with',
    'switch',
    'case',
    'default',
    'break',
    'continue',
    'return',
    'final',
    'const',
    'var',
    'void',
    'int',
    'double',
    'String',
    'bool',
    'dynamic',
    'late',
    'required',
    'this',
    'super',
    'new',
    'null',
    'true',
    'false',
  };

  if (reserved.contains(id)) return '${id}Value';
  return id;
}

String fileNameFromClass(String className) {
  final s = className.replaceAllMapped(
    RegExp(r'[A-Z]'),
    (m) => '_${m.group(0)!.toLowerCase()}',
  );
  return s.startsWith('_') ? s.substring(1) : s;
}
