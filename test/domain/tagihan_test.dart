import 'package:app/domain/models/beranda.dart';
import 'package:app/domain/models/tagihan.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../testing/data_contoh.dart';

void main() {
  test('nama memuat bulan untuk tagihan bulanan saja', () {
    expect(Tagihan.fromJson(tagihanContoh()).nama, 'SPP September 2026');
    expect(
      Tagihan.fromJson(tagihanContoh(jenis: 'Uang Kegiatan', periode: null))
          .nama,
      'Uang Kegiatan',
    );
  });

  test('baru dicicil masih terbuka dengan sisanya', () {
    final t = Tagihan.fromJson(tagihanContoh(terbayar: 50000));
    expect((t.terbuka, t.dicicil, t.sisa), (true, true, 100000));
  });

  test('nilai baru dari backend tidak membuat app gagal', () {
    expect(StatusTagihan.dariApi('status_baru'), StatusTagihan.lain);
    expect(StatusPembayaran.dariApi('status_baru'), StatusPembayaran.lain);
    expect(NadaInfo.dariApi('nada_baru'), NadaInfo.info);
  });

  test('detail memuat pembayaran beserta alasan pembatalannya', () {
    final t = Tagihan.fromJson(
      tagihanContoh(
        pembayaran: [
          pembayaranContoh(),
          pembayaranContoh(status: 'dibatalkan', alasan: 'Salah catat'),
        ],
      ),
    );
    expect(t.pembayaran.map((p) => p.alasan), [null, 'Salah catat']);
  });
}
