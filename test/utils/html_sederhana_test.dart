import 'package:app/utils/html_sederhana.dart';
import 'package:flutter_test/flutter_test.dart';

String ringkas(Blok b) =>
    '${b.jenis.name}|${b.penanda ?? ''}|${b.tingkat}|${b.isi.map((p) => p.teks).join()}';

void main() {
  test('paragraf, judul, garis, dan kutipan', () {
    expect(
      bacaHtml(
        '<h2>Libur</h2><p>Satu<br>dua</p><hr><blockquote><p>Kata</p></blockquote><p></p>',
      ).map(ringkas),
      [
        'judul||0|Libur',
        'paragraf||0|Satu\ndua',
        'garis||0|',
        'kutipan||0|Kata',
      ],
    );
  });

  test(
    'daftar bernomor melanjutkan start, daftar di dalam daftar menjorok',
    () {
      expect(
        bacaHtml(
          '<ol start="3"><li><p>Bekal</p><ul><li>Nasi</li></ul></li><li>Topi</li></ol><p>Selesai</p>',
        ).map(ringkas),
        [
          'paragraf|3.|1|Bekal',
          'paragraf|•|2|Nasi',
          'paragraf|4.|1|Topi',
          'paragraf||0|Selesai',
        ],
      );
    },
  );

  test('gaya huruf dan tautan', () {
    final isi = bacaHtml(
      '<p>Isi <strong>formulir <em>ini</em></strong> di <a href="https://a.test/?x=1&amp;y=2">sini</a>.</p>',
    ).single.isi;
    expect(isi.map((p) => p.teks), [
      'Isi ',
      'formulir ',
      'ini',
      ' di ',
      'sini',
      '.',
    ]);
    expect(isi[1].tebal && !isi[1].miring, isTrue);
    expect(isi[2].tebal && isi[2].miring, isTrue);
    expect(isi[4].tautan, 'https://a.test/?x=1&y=2');
    expect(isi[5].tautan, isNull);
  });

  test('entitas, tag tak dikenal, dan teks polos tetap terbaca', () {
    expect(
      teksDariHtml('<p>A &amp; B &lt;3&nbsp;&#8226; &#x41; &zzz;</p>'),
      'A & B <3 • A &zzz;',
    );
    expect(teksDariHtml('<div><span>halo</span></div>'), 'halo');
    expect(teksDariHtml('tanpa tag, 1 < 2'), 'tanpa tag, 1 < 2');
    expect(teksDariHtml(''), '');
  });
}
