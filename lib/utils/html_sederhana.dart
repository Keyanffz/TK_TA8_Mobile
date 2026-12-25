/// Pembaca HTML untuk isi pengumuman. Backend hanya meloloskan `p br hr h2 h3 strong b em i u s blockquote ul
/// ol[start] li a[href]` dengan susunan yang sudah rapi (`config/purify.php`). Tag lain diabaikan, teksnya tetap tampil.
library;

enum JenisBlok { paragraf, judul, kutipan, garis }

class Potongan {
  const Potongan(
    this.teks, {
    this.tebal = false,
    this.miring = false,
    this.garisBawah = false,
    this.coret = false,
    this.tautan,
  });

  final String teks;
  final bool tebal;
  final bool miring;
  final bool garisBawah;
  final bool coret;
  final String? tautan;
}

class Blok {
  Blok(this.jenis, {this.penanda, this.tingkat = 0});

  final JenisBlok jenis;

  /// "•" atau "2." untuk isi daftar.
  final String? penanda;

  /// Kedalaman daftar, 0 kalau bukan isi daftar.
  final int tingkat;
  final List<Potongan> isi = [];
}

final _token = RegExp(
  r'''<(/?)([a-zA-Z][a-zA-Z0-9]*)((?:"[^"]*"|'[^']*'|[^>"'])*)>|([^<]+|<)''',
);
final _href = RegExp(r'''href\s*=\s*(?:"([^"]*)"|'([^']*)')''');
final _start = RegExp(r'''start\s*=\s*["']?(\d+)''');
final _entitas = RegExp(r'&(#x[0-9a-fA-F]+|#\d+|[a-zA-Z]+);');
final _spasi = RegExp(r'[ \t\r\n]+');

List<Blok> bacaHtml(String html) {
  final hasil = <Blok>[];
  final gaya = <String, int>{};
  // Nomor berikutnya untuk tiap daftar yang sedang terbuka; null untuk daftar berbutir.
  final daftar = <int?>[];
  var kutipan = 0;
  String? tautan;
  Blok? blok;

  bool aktif(String a, [String? b]) =>
      (gaya[a] ?? 0) + (b == null ? 0 : gaya[b] ?? 0) > 0;
  Blok buka(JenisBlok jenis, {String? penanda}) {
    final baru = Blok(jenis, penanda: penanda, tingkat: daftar.length);
    hasil.add(baru);
    return blok = baru;
  }

  JenisBlok biasa() => kutipan > 0 ? JenisBlok.kutipan : JenisBlok.paragraf;

  for (final m in _token.allMatches(html)) {
    final teksMentah = m[4];
    if (teksMentah != null) {
      final teks = _uraikan(teksMentah).replaceAll(_spasi, ' ');
      if (teks.trim().isEmpty && (blok?.isi.isEmpty ?? true)) continue;
      (blok ?? buka(biasa())).isi.add(
        Potongan(
          teks,
          tebal: aktif('strong', 'b'),
          miring: aktif('em', 'i'),
          garisBawah: aktif('u'),
          coret: aktif('s'),
          tautan: tautan,
        ),
      );
      continue;
    }
    final tutup = m[1]!.isNotEmpty;
    final tag = m[2]!.toLowerCase();
    final atribut = m[3]!;
    switch (tag) {
      case 'p':
        // <li><p>...</p></li>: paragraf pertama tetap memakai blok milik butirnya.
        if (tutup) {
          blok = null;
        } else if (blok == null || blok!.isi.isNotEmpty) {
          buka(biasa());
        }
      case 'h2' || 'h3':
        tutup ? blok = null : buka(JenisBlok.judul);
      case 'blockquote':
        kutipan += tutup ? -1 : 1;
        blok = null;
      case 'hr':
        buka(JenisBlok.garis);
        blok = null;
      case 'br':
        blok?.isi.add(const Potongan('\n'));
      case 'ul' || 'ol':
        if (tutup) {
          if (daftar.isNotEmpty) daftar.removeLast();
        } else {
          final mulai = int.tryParse(_start.firstMatch(atribut)?[1] ?? '');
          daftar.add(tag == 'ol' ? mulai ?? 1 : null);
        }
        blok = null;
      case 'li':
        if (tutup) {
          blok = null;
        } else {
          final nomor = daftar.lastOrNull;
          if (nomor != null) daftar.last = nomor + 1;
          buka(biasa(), penanda: nomor == null ? '•' : '$nomor.');
        }
      case 'a':
        final href = _href.firstMatch(atribut);
        tautan = tutup ? null : _uraikan(href?[1] ?? href?[2] ?? '');
      default:
        gaya[tag] = (gaya[tag] ?? 0) + (tutup ? -1 : 1);
    }
  }
  return [
    for (final b in hasil)
      if (b.isi.isNotEmpty || b.jenis == JenisBlok.garis) b,
  ];
}

/// Isi tanpa susunan, untuk cuplikan di daftar.
String teksDariHtml(String html) =>
    bacaHtml(html)
        .map((b) => b.isi.map((p) => p.teks).join())
        .join(' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

String _uraikan(String teks) => teks.replaceAllMapped(_entitas, (m) {
  final isi = m[1]!;
  if (isi.startsWith('#')) {
    final heksa = isi[1] == 'x';
    final kode = int.tryParse(
      isi.substring(heksa ? 2 : 1),
      radix: heksa ? 16 : 10,
    );
    return kode == null || kode > 0x10FFFF ? m[0]! : String.fromCharCode(kode);
  }
  return const {
        'amp': '&',
        'lt': '<',
        'gt': '>',
        'quot': '"',
        'apos': "'",
        'nbsp': '\u00A0',
      }[isi] ??
      m[0]!;
});
