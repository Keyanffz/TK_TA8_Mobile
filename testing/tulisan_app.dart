import 'dart:io';

final _teks = RegExp(
  r"'(?:[^'\\\n]|\\.)*'"
  '|'
  r'"(?:[^"\\\n]|\\.)*"',
);

/// Semua teks di dalam tanda petik di [kode], tanpa komentar.
Iterable<String> tulisan(String kode) => kode
    .split('\n')
    .where((baris) => !baris.trimLeft().startsWith('//'))
    .expand((baris) => _teks.allMatches(baris).map((c) => c[0]!));

/// Tulisan di `lib/` yang memuat [larangan], dengan letaknya.
List<String> temukanTulisan(RegExp larangan) => [
  for (final berkas in Directory('lib').listSync(recursive: true))
    if (berkas is File && berkas.path.endsWith('.dart'))
      for (final t in tulisan(berkas.readAsStringSync()))
        if (larangan.hasMatch(t)) '${berkas.path}: $t',
];
