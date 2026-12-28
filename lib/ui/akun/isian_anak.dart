import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/formulir_anak.dart';
import '../../utils/format.dart';
import '../core/form/aturan_isian.dart';
import '../core/form/kolom_ketuk.dart';
import '../core/form/pilihan_radio.dart';
import '../core/tema/tema.dart';

const _label = <String, String>{
  'nik': 'NIK anak',
  'kewarganegaraan': 'Kewarganegaraan',
  'anak_ke': 'Anak ke-',
  'jumlah_saudara_kandung': 'Jumlah saudara kandung',
  'jumlah_saudara_tiri': 'Jumlah saudara tiri',
  'jumlah_saudara_angkat': 'Jumlah saudara angkat',
  'bahasa_sehari_hari': 'Bahasa sehari-hari di rumah',
  'asal_sekolah': 'KB atau PAUD sebelumnya',
  'desa_kelurahan': 'Desa/kelurahan',
  'kecamatan': 'Kecamatan',
  'kabupaten_kota': 'Kabupaten/kota',
  'provinsi': 'Provinsi',
  'jarak_rumah_km': 'Jarak rumah ke sekolah (km)',
  'status_yatim_piatu': 'Keadaan ayah dan ibu',
  isianTinggal: 'Anak tinggal dengan',
  'kontak_utama': 'Yang pertama dihubungi sekolah',
  'golongan_darah': 'Golongan darah',
  'tinggi_badan': 'Tinggi badan (cm)',
  'berat_badan': 'Berat badan (kg)',
  'riwayat_penyakit': 'Penyakit yang pernah diderita',
  'ciri_khusus': 'Ciri-ciri khusus',
  'imunisasi': 'Imunisasi yang pernah diterima',
  'imunisasi_lainnya': 'Imunisasi lainnya',
  'status': 'Status',
  'hubungan': 'Hubungan dengan anak',
  'hubungan_lainnya': 'Tulis hubungannya',
  'nama': 'Nama',
  'tempat_lahir': 'Tempat lahir',
  'tanggal_lahir': 'Tanggal lahir',
  'agama': 'Agama',
  'pendidikan_terakhir': 'Pendidikan terakhir',
  'pekerjaan': 'Pekerjaan',
  'pekerjaan_lainnya': 'Tulis pekerjaannya',
  'penghasilan': 'Penghasilan per bulan',
  'alamat_sama_dengan_anak': 'Alamat rumah',
  'alamat_rumah': 'Tulis alamatnya',
  'alamat_kantor': 'Alamat kantor',
  'no_hp': 'Nomor HP',
};

/// Untuk kalimat ringkasan, misalnya "pekerjaan ibu".
String sebutanIsian(String isian) {
  final (:orang, :kolom) = pecahIsian(isian);
  final label = switch (kolom) {
    'pekerjaan_lainnya' => 'Pekerjaan',
    'hubungan_lainnya' => 'Hubungan',
    'alamat_rumah' => 'Alamat rumah',
    'kontak_utama' => 'Kontak utama',
    _ => _label[kolom] ?? kolom.replaceAll('_', ' '),
  };
  if (orang != null) return '${label.toLowerCase()} $orang';
  return label.startsWith('NIK') ? label : label.toLowerCase();
}

/// Satu isian formulir data anak menurut nama field-nya di API.
class IsianAnak extends StatelessWidget {
  const IsianAnak(
    this.isian, {
    required this.nilai,
    required this.saatBerubah,
    required this.wajib,
    required this.periksaWajib,
    required this.tandaOpsional,
    this.pilihan,
    this.galat,
    super.key,
  });

  final String isian;
  final Object? nilai;
  final ValueChanged<Object?> saatBerubah;
  final bool wajib;

  /// Dibaca saat form diperiksa. False kalau sisanya akan diisi nanti, jadi hanya bentuk yang sudah diisi yang diperiksa.
  final bool Function() periksaWajib;
  final bool tandaOpsional;

  /// Mengganti [pilihanIsian] untuk pilihan yang bergantung pada data anaknya.
  final Map<String, String>? pilihan;
  final String? galat;

  static const _maksimal = {
    'nama': 255,
    'alamat_rumah': 500,
    'alamat_kantor': 500,
    'asal_sekolah': 150,
    'bahasa_sehari_hari': 50,
    'hubungan_lainnya': 50,
    'riwayat_penyakit': 1000,
    'ciri_khusus': 1000,
    'imunisasi_lainnya': 255,
  };
  static const _panjang = {
    'alamat_rumah',
    'alamat_kantor',
    'riwayat_penyakit',
    'ciri_khusus',
  };
  static const _keterangan = {
    'nik': '16 angka, tertulis di Kartu Keluarga.',
    'nama': 'Sesuai Kartu Keluarga.',
    'anak_ke': 'Misalnya 1 untuk anak pertama.',
    'riwayat_penyakit': 'Termasuk alergi, misalnya alergi udang.',
    'imunisasi_lainnya': 'Misalnya Rotavirus.',
  };

  ({String? orang, String kolom}) get _pecah => pecahIsian(isian);

  /// Nama dan nomor HP menyebut orangnya, karena dua orang bisa ditanyakan di bagian yang sama.
  String get _nama {
    final (:orang, :kolom) = _pecah;
    final label = _label[kolom]!;
    return orang != null && const {'nama', 'no_hp', 'status'}.contains(kolom)
        ? '$label $orang'
        : label;
  }

  String get _tulisan => tandaOpsional ? '$_nama (opsional)' : _nama;

  FormFieldValidator<String> _aturan([FormFieldValidator<String>? bentuk]) =>
      (isi) {
        if (isi == null || isi.trim().isEmpty) {
          return wajib && periksaWajib() ? '$_nama wajib diisi.' : null;
        }
        return bentuk?.call(isi);
      };

  @override
  Widget build(BuildContext context) {
    final kolom = _pecah.kolom;
    if (kolom == 'imunisasi') return _centang(context);
    if (pilihan ?? pilihanIsian[kolom] case final daftar?) {
      return _pilih(daftar);
    }
    return switch (kolom) {
      'tanggal_lahir' => _tanggal(),
      'nik' => _angka(16, AturanIsian.nik, gaya: hurufKode),
      'no_hp' => _angka(
        15,
        AturanIsian.nomorHp,
        papan: TextInputType.phone,
        contoh: '08xxxxxxxxxx',
      ),
      'anak_ke' => _angka(2, AturanIsian.antara(1, 20)),
      'jumlah_saudara_kandung' ||
      'jumlah_saudara_tiri' ||
      'jumlah_saudara_angkat' => _angka(
        2,
        AturanIsian.antara(0, 20),
        contoh: '0 kalau tidak ada',
      ),
      'jarak_rumah_km' => _desimal(2, AturanIsian.antara(0, 999)),
      'tinggi_badan' => _desimal(1, AturanIsian.antara(30, 200)),
      'berat_badan' => _desimal(1, AturanIsian.antara(2, 150)),
      _ => _teks(kolom),
    };
  }

  Widget _pilih(Map<String, String> daftar) {
    // Yang boleh kosong lewat daftar, karena radio tidak bisa dikosongkan lagi.
    if (wajib && daftar.length <= 4) {
      return PilihanRadio(
        label: _tulisan,
        pilihan: daftar,
        pesanKosong: '$_nama wajib diisi.',
        wajib: periksaWajib,
        awal: daftar.containsKey(nilai) ? nilai as String : null,
        galat: galat,
        saatBerubah: saatBerubah,
      );
    }
    return KolomPilihan(
      label: _tulisan,
      pilihan: daftar,
      nilai: nilai as String?,
      bisaDikosongkan: !wajib,
      validator: _aturan(),
      galat: galat,
      saatDipilih: saatBerubah,
    );
  }

  Widget _tanggal() {
    final kini = hariIniDiSekolah();
    return KolomTanggal(
      label: _tulisan,
      nilai: DateTime.tryParse('$nilai'),
      bukaDi: DateTime(kini.year - 35, kini.month),
      palingAwal: DateTime(kini.year - 100),
      palingAkhir: DateTime(kini.year, kini.month, kini.day - 1),
      validator: _aturan(),
      galat: galat,
      saatDipilih: (tanggal) => saatBerubah(tanggalApi(tanggal)),
    );
  }

  Widget _centang(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final dipilih = (nilai as List<String>?) ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_tulisan, style: huruf.labelLarge),
        for (final MapEntry(key: kode, value: tulisan)
            in pilihanIsian['imunisasi']!.entries)
          CheckboxListTile(
            value: dipilih.contains(kode),
            onChanged: (dicentang) {
              HapticFeedback.selectionClick();
              saatBerubah([
                for (final k in pilihanIsian['imunisasi']!.keys)
                  if (k == kode ? dicentang! : dipilih.contains(k)) k,
              ]);
            },
            title: Text(tulisan, style: huruf.bodyLarge),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
      ],
    );
  }

  Widget _teks(String kolom) {
    final panjang = _panjang.contains(kolom);
    return _kolom(
      papan: panjang ? TextInputType.multiline : TextInputType.text,
      saring: [LengthLimitingTextInputFormatter(_maksimal[kolom] ?? 100)],
      bentuk: null,
      kapital:
          panjang || kolom.endsWith('lainnya') || kolom == 'bahasa_sehari_hari'
          ? TextCapitalization.sentences
          : TextCapitalization.words,
      baris: panjang ? 2 : 1,
    );
  }

  Widget _angka(
    int digit,
    FormFieldValidator<String> bentuk, {
    TextInputType papan = TextInputType.number,
    TextStyle? gaya,
    String? contoh,
  }) => _kolom(
    papan: papan,
    saring: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(digit),
    ],
    bentuk: bentuk,
    gaya: gaya,
    contoh: contoh,
  );

  Widget _desimal(int belakangKoma, FormFieldValidator<String> bentuk) =>
      _kolom(
        papan: const TextInputType.numberWithOptions(decimal: true),
        saring: [
          FilteringTextInputFormatter.allow(
            RegExp('^\\d{1,3}([.,]\\d{0,$belakangKoma})?'),
          ),
        ],
        bentuk: bentuk,
      );

  Widget _kolom({
    required TextInputType papan,
    required List<TextInputFormatter> saring,
    required FormFieldValidator<String>? bentuk,
    TextCapitalization kapital = TextCapitalization.none,
    TextStyle? gaya,
    String? contoh,
    int baris = 1,
  }) => TextFormField(
    initialValue: nilai as String?,
    style: gaya,
    keyboardType: papan,
    textCapitalization: kapital,
    textInputAction: baris > 1 ? null : TextInputAction.next,
    minLines: baris,
    maxLines: baris > 1 ? 4 : 1,
    inputFormatters: saring,
    // Data keluarga tidak boleh diingat papan ketik. Isi otomatis dari HP sudah mati selama `autofillHints` tidak diisi.
    enableIMEPersonalizedLearning: false,
    onChanged: saatBerubah,
    validator: _aturan(bentuk),
    autovalidateMode: AutovalidateMode.onUserInteractionIfError,
    forceErrorText: galat,
    decoration: InputDecoration(
      labelText: _tulisan,
      hintText: contoh,
      helperText: _keterangan[_pecah.kolom],
      alignLabelWithHint: baris > 1,
    ),
  );
}
