import 'data_anak.dart' show HubunganAnak;

const _keadaan = 'status_yatim_piatu';
const _kontak = 'kontak_utama';

/// Bukan field API: menentukan apakah data wali perlu diisi.
const isianTinggal = 'tinggal_dengan';

/// Bagian formulir data anak menurut urutan mengisinya. Tiap bagian disimpan sendiri, jadi pengisian bisa dilanjutkan
/// kapan saja. Isinya nama field di `PATCH /wali/anak/{id}`.
enum BagianFormulir {
  anak('Data anak', [
    'nik',
    'kewarganegaraan',
    'anak_ke',
    'jumlah_saudara_kandung',
    'jumlah_saudara_tiri',
    'jumlah_saudara_angkat',
    'bahasa_sehari_hari',
    'asal_sekolah',
  ]),
  alamat('Alamat anak', [
    'desa_kelurahan',
    'kecamatan',
    'kabupaten_kota',
    'provinsi',
    'jarak_rumah_km',
  ]),
  ayah('Ayah', [
    _keadaan,
    'ayah.nama',
    'ayah.status',
    'ayah.tempat_lahir',
    'ayah.tanggal_lahir',
    'ayah.agama',
    'ayah.kewarganegaraan',
  ]),
  pekerjaanAyah('Pekerjaan dan alamat ayah', [
    _keadaan,
    'ayah.pendidikan_terakhir',
    'ayah.pekerjaan',
    'ayah.pekerjaan_lainnya',
    'ayah.alamat_sama_dengan_anak',
    'ayah.alamat_rumah',
    'ayah.no_hp',
    'ayah.penghasilan',
    'ayah.alamat_kantor',
  ]),
  ibu('Ibu', [
    _keadaan,
    'ibu.nama',
    'ibu.status',
    'ibu.tempat_lahir',
    'ibu.tanggal_lahir',
    'ibu.agama',
    'ibu.kewarganegaraan',
  ]),
  pekerjaanIbu('Pekerjaan dan alamat ibu', [
    _keadaan,
    'ibu.pendidikan_terakhir',
    'ibu.pekerjaan',
    'ibu.pekerjaan_lainnya',
    'ibu.alamat_sama_dengan_anak',
    'ibu.alamat_rumah',
    'ibu.no_hp',
    'ibu.penghasilan',
    'ibu.alamat_kantor',
  ]),
  kontak('Kontak utama', [
    _keadaan,
    isianTinggal,
    'wali.hubungan',
    'wali.hubungan_lainnya',
    'wali.nama',
    'wali.no_hp',
    _kontak,
    'ayah.no_hp',
    'ibu.no_hp',
  ]),
  wali('Data wali', [
    'wali.tempat_lahir',
    'wali.tanggal_lahir',
    'wali.agama',
    'wali.kewarganegaraan',
    'wali.pendidikan_terakhir',
    'wali.pekerjaan',
    'wali.pekerjaan_lainnya',
    'wali.penghasilan',
    'wali.alamat_sama_dengan_anak',
    'wali.alamat_rumah',
    'wali.alamat_kantor',
  ], opsional: true),
  kesehatan('Kesehatan', [
    'golongan_darah',
    'tinggi_badan',
    'berat_badan',
    'riwayat_penyakit',
    'ciri_khusus',
    'imunisasi',
    'imunisasi_lainnya',
  ], opsional: true);

  const BagianFormulir(this.judul, this.isian, {this.opsional = false});

  final String judul;
  final List<String> isian;

  /// Semua isiannya boleh dikosongkan.
  final bool opsional;
}

/// Kode di API dan tulisannya, menurut nama kolomnya.
const pilihanIsian = <String, Map<String, String>>{
  _keadaan: {
    'tidak': 'Keduanya masih hidup',
    'yatim': 'Ayah sudah meninggal',
    'piatu': 'Ibu sudah meninggal',
    'yatim_piatu': 'Keduanya sudah meninggal',
  },
  isianTinggal: {
    'orang_tua': 'Ayah atau ibu',
    'wali': 'Wali lain, misalnya kakek atau nenek',
  },
  'alamat_sama_dengan_anak': {
    'sama': 'Sama dengan alamat anak',
    'lain': 'Alamat lain',
  },
  'kewarganegaraan': {'wni': 'WNI', 'wna': 'WNA'},
  'status': {'kandung': 'Kandung', 'tiri': 'Tiri', 'angkat': 'Angkat'},
  'hubungan': {
    'kakek': 'Kakek',
    'nenek': 'Nenek',
    'paman': 'Paman',
    'bibi': 'Bibi',
    'kakak': 'Kakak',
    'lainnya': 'Lainnya',
  },
  'agama': {
    'Islam': 'Islam',
    'Kristen': 'Kristen',
    'Katolik': 'Katolik',
    'Hindu': 'Hindu',
    'Buddha': 'Buddha',
    'Konghucu': 'Konghucu',
  },
  'pendidikan_terakhir': {
    'tidak_sekolah': 'Tidak sekolah',
    'sd': 'SD',
    'smp': 'SMP',
    'slta': 'SLTA',
    'd1_d3': 'D1-D3',
    'd4_s1': 'D4/S1',
    's2': 'S2',
    's3': 'S3',
  },
  'pekerjaan': {
    'tidak_bekerja': 'Tidak bekerja',
    'mengurus_rumah_tangga': 'Mengurus rumah tangga',
    'pns_tni_polri': 'PNS/TNI/Polri',
    'karyawan_swasta': 'Karyawan swasta',
    'karyawan_bumn': 'Karyawan BUMN',
    'wiraswasta': 'Wiraswasta',
    'pedagang': 'Pedagang',
    'petani_peternak': 'Petani/Peternak',
    'nelayan': 'Nelayan',
    'buruh': 'Buruh',
    'pensiunan': 'Pensiunan',
    'lainnya': 'Lainnya',
  },
  'penghasilan': {
    'di_bawah_500rb': 'Kurang dari Rp500.000',
    '500rb_1jt': 'Rp500.000 - Rp999.999',
    '1jt_2jt': 'Rp1.000.000 - Rp1.999.999',
    '2jt_5jt': 'Rp2.000.000 - Rp4.999.999',
    '5jt_20jt': 'Rp5.000.000 - Rp20.000.000',
    'di_atas_20jt': 'Lebih dari Rp20.000.000',
    'tidak_berpenghasilan': 'Tidak berpenghasilan',
  },
  'golongan_darah': {
    'A': 'A',
    'B': 'B',
    'AB': 'AB',
    'O': 'O',
    'tidak_tahu': 'Tidak tahu',
  },
  'imunisasi': {
    'bcg': 'BCG',
    'hepatitis_b': 'Hepatitis B',
    'polio': 'Polio',
    'dpt': 'DPT',
    'campak_mr': 'Campak/MR',
  },
};

/// Isian yang belum disimpan: nama field dan nilainya, berupa kode, tulisan, tanggal `YYYY-MM-DD`, atau daftar kode.
typedef Jawaban = Map<String, Object>;

/// 'ayah.nama' menjadi ('ayah', 'nama'), dan 'nik' menjadi (null, 'nik').
({String? orang, String kolom}) pecahIsian(String isian) =>
    switch (isian.split('.')) {
      [final orang, final kolom] => (orang: orang, kolom: kolom),
      _ => (orang: null, kolom: isian),
    };

/// Yang sudah dan belum terisi di formulir satu anak, dari `GET /murid/{id}`. Isian yang sudah terisi hanya bisa diubah
/// sekolah, jadi nilainya tidak disimpan di sini kecuali yang menentukan isian lain.
class FormulirAnak {
  const FormulirAnak._(this._terisi, this._acuan, this._kurang);

  factory FormulirAnak.fromJson(Map<String, dynamic> json) {
    final orangTua = json['orang_tua'] as Map<String, dynamic>;
    final terisi = <String>{};
    final acuan = <String, String>{};
    for (final isian in {for (final b in BagianFormulir.values) ...b.isian}) {
      final (:orang, :kolom) = pecahIsian(isian);
      final sumber = orang == null
          ? json
          : orangTua[orang] as Map<String, dynamic>?;
      final nilai = sumber?[kolom];
      if (const [null, '', false].contains(nilai) ||
          nilai is List && nilai.isEmpty) {
        continue;
      }
      terisi.add(isian);
      if (_menentukan.contains(kolom)) acuan[isian] = '$nilai';
    }
    // Backend menganggap keduanya satu isian.
    for (final HubunganAnak(name: orang) in HubunganAnak.values) {
      final alamat = {'$orang.alamat_sama_dengan_anak', '$orang.alamat_rumah'};
      if (alamat.any(terisi.contains)) terisi.addAll(alamat);
    }
    return FormulirAnak._(terisi, acuan, {
      ...(json['data_kurang'] as List? ?? const []).cast<String>(),
    });
  }

  static const _menentukan = {
    _keadaan,
    _kontak,
    'pekerjaan',
    'hubungan',
    'nama',
    'no_hp',
  };

  final Set<String> _terisi;
  final Map<String, String> _acuan;

  /// `data_kurang`: isian wajib yang kosong menurut backend.
  final Set<String> _kurang;

  /// Nama dan nomor HP yang sudah tercatat.
  String? nama(HubunganAnak orang) => _acuan['${orang.name}.nama'];
  String? noHp(HubunganAnak orang) => _acuan['${orang.name}.no_hp'];

  /// Bagian yang ditawarkan: yang masih punya isian wajib kosong, lalu yang opsional dan belum pernah diisi sama sekali.
  List<BagianFormulir> get bagian => [
    for (final b in BagianFormulir.values)
      if (b.opsional ? _belumPernahDiisi(b) : b.isian.any(_wajibDi(b))) b,
  ];

  bool _belumPernahDiisi(BagianFormulir b) =>
      (b != BagianFormulir.wali || _adaWali) && !b.isian.any(_terisi.contains);

  /// Keadaan ayah dan ibu serta nomor HP-nya ikut ditanyakan di bagian lain, tetapi hanya bagian kontak yang wajib dibuka
  /// karenanya.
  bool Function(String) _wajibDi(BagianFormulir b) =>
      (isian) =>
          _kurang.contains(isian) &&
          !_terisi.contains(isian) &&
          (b == BagianFormulir.kontak ||
              isian != _keadaan && !isian.endsWith('.no_hp'));

  bool adaYangKosong(BagianFormulir b) => !b.isian.every(_terisi.contains);

  /// Isian wajib yang bisa diisi wali, menurut urutan mengisinya.
  List<String> get kurang => [
    ...{for (final b in BagianFormulir.values) ...b.isian.where(_wajibDi(b))},
  ];

  /// Isian wajib yang kosong tetapi hanya bisa diisi sekolah, misalnya tempat lahir.
  List<String> get kurangDiSekolah => [
    for (final isian in _kurang)
      if (!kurang.contains(isian)) isian,
  ];

  /// Isian [bagian] yang ditanyakan setelah melihat [jawaban] sejauh ini.
  List<String> ditanyakan(BagianFormulir bagian, Jawaban jawaban) => [
    for (final isian in bagian.isian)
      if (!_terisi.contains(isian) && _berlaku(bagian, isian, jawaban)) isian,
  ];

  bool _berlaku(BagianFormulir bagian, String isian, Jawaban jawaban) {
    final (:orang, :kolom) = pecahIsian(isian);
    if (isian == isianTinggal) {
      return !_adaWali && HubunganAnak.values.any(_hidupTanpaWali(jawaban));
    }
    if (orang == null) return true;
    final hubungan = HubunganAnak.values.byName(orang);
    if (_meninggal(hubungan, jawaban)) return kolom == 'nama';
    if (hubungan == HubunganAnak.wali && !_perluWali(jawaban)) return false;
    return switch (kolom) {
      'pekerjaan_lainnya' => _nilai('$orang.pekerjaan', jawaban) == 'lainnya',
      'hubungan_lainnya' => _nilai('$orang.hubungan', jawaban) == 'lainnya',
      'alamat_rumah' => jawaban['$orang.alamat_sama_dengan_anak'] == 'lain',
      // Nomor ayah dan ibu sudah ditanyakan di bagiannya, di sini hanya yang dipilih sebagai kontak.
      'no_hp' =>
        bagian != BagianFormulir.kontak ||
            hubungan == HubunganAnak.wali ||
            _kontakTerpilih(jawaban) == hubungan,
      _ => true,
    };
  }

  bool wajib(BagianFormulir bagian, String isian, Jawaban jawaban) {
    if (bagian.opsional) return false;
    if (bagian == BagianFormulir.kontak) return true;
    final (:orang, :kolom) = pecahIsian(isian);
    return switch (kolom) {
      'alamat_sama_dengan_anak' => _kurang.contains('$orang.alamat_rumah'),
      'no_hp' => false,
      'pekerjaan_lainnya' => true,
      _ => _kurang.contains(isian),
    };
  }

  /// Orang yang bisa jadi kontak utama: masih hidup, dan wali hanya kalau datanya diisi.
  List<HubunganAnak> pilihanKontak(Jawaban jawaban) => [
    for (final h in HubunganAnak.values)
      if (h == HubunganAnak.wali
          ? _perluWali(jawaban)
          : !_meninggal(h, jawaban))
        h,
  ];

  /// Isi `PATCH /wali/anak/{id}`: hanya yang sedang ditanyakan dan sudah dijawab.
  Map<String, dynamic> kiriman(BagianFormulir bagian, Jawaban jawaban) {
    final isi = <String, dynamic>{};
    for (final isian in ditanyakan(bagian, jawaban)) {
      final (:orang, :kolom) = pecahIsian(isian);
      final nilai = switch ((kolom, jawaban[isian])) {
        (_, null) || (isianTinggal, _) => null,
        ('alamat_sama_dengan_anak', final pilihan) =>
          pilihan == 'sama' ? true : null,
        // Backend menolak kontak utama yang belum punya nomor HP. Kalau nomornya menyusul, kontaknya ikut menyusul.
        (_kontak, _) => _kontakBernomor(jawaban)?.name,
        (_, final String teks) when _angka.contains(kolom) => num.parse(
          teks.replaceAll(',', '.'),
        ),
        (_, final String teks) => teks.trim(),
        (_, final daftar) => daftar,
      };
      if (nilai == null) continue;
      if (orang == null) {
        isi[kolom] = nilai;
      } else {
        (isi[orang] ??= <String, dynamic>{})[kolom] = nilai;
      }
    }
    return isi;
  }

  static const _angka = {
    'anak_ke',
    'jumlah_saudara_kandung',
    'jumlah_saudara_tiri',
    'jumlah_saudara_angkat',
    'jarak_rumah_km',
    'tinggi_badan',
    'berat_badan',
  };

  Object? _nilai(String isian, Jawaban jawaban) =>
      _acuan[isian] ?? jawaban[isian];

  bool get _adaWali => _terisi.any((isian) => isian.startsWith('wali.'));

  bool _meninggal(HubunganAnak orang, Jawaban jawaban) =>
      switch (_nilai(_keadaan, jawaban)) {
        'yatim' => orang == HubunganAnak.ayah,
        'piatu' => orang == HubunganAnak.ibu,
        'yatim_piatu' => orang != HubunganAnak.wali,
        _ => false,
      };

  bool Function(HubunganAnak) _hidupTanpaWali(Jawaban jawaban) =>
      (orang) => orang != HubunganAnak.wali && !_meninggal(orang, jawaban);

  bool _perluWali(Jawaban jawaban) =>
      _adaWali ||
      jawaban[isianTinggal] == 'wali' ||
      !HubunganAnak.values.any(_hidupTanpaWali(jawaban));

  HubunganAnak? _kontakTerpilih(Jawaban jawaban) {
    final nama = _nilai(_kontak, jawaban);
    return pilihanKontak(jawaban).where((h) => h.name == nama).firstOrNull;
  }

  HubunganAnak? _kontakBernomor(Jawaban jawaban) {
    final orang = _kontakTerpilih(jawaban);
    return _nilai('${orang?.name}.no_hp', jawaban) == null ? null : orang;
  }
}
