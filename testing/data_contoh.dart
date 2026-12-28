/// Bentuknya disalin dari balasan `POST /auth/wali/login` BE lokal (DemoSeeder), isinya data contoh.
Map<String, dynamic> userContoh({
  bool wajibGantiPassword = false,
  bool profilLengkap = true,
  int jumlahAnak = 2,
}) => {
  'id': 9,
  'name': 'Adiarja Astuti',
  'email': null,
  'username': 'TA20260001',
  'role': 'wali_murid',
  'status': 'aktif',
  'wajib_ganti_password': wajibGantiPassword,
  'no_hp': '081200000001',
  'avatar_url': null,
  'guru': null,
  'wali_murid': {
    'id': 1,
    'profil_lengkap': profilLengkap,
    'nik': null,
    'alamat': null,
    'pekerjaan': null,
    'anak': [
      {
        'id': 1,
        'nama_panggilan': 'Asman',
        'status': 'aktif',
        'kelas': 'TK A1',
        'foto_url': null,
      },
      {
        'id': 31,
        'nama_panggilan': 'Emin',
        'status': 'lulus',
        'kelas': null,
        'foto_url': null,
      },
    ].take(jumlahAnak).toList(),
  },
};

/// Dari balasan `POST /auth/staff/google` BE lokal.
Map<String, dynamic> guruContoh({String peran = 'guru'}) => {
  'id': 3,
  'name': 'Sari Wulandari',
  'email': 'sari.wulandari@gmail.com',
  'username': null,
  'role': peran,
  'status': 'aktif',
  'wajib_ganti_password': false,
  'no_hp': '081200000003',
  'avatar_url': null,
  'guru': {
    'id': 2,
    'kelas_diampu': [
      {'id': 1, 'nama': 'TK A1'},
    ],
  },
  'wali_murid': null,
  'izin': {
    'keuangan': null,
    'konten_website': null,
    'laporan_absensi': null,
    'data_murid': null,
    'pengumuman': null,
  },
};

Map<String, dynamic> berandaGuruContoh({
  List<Map<String, dynamic>> kelas = const [
    {'id': 1, 'nama': 'TK A1', 'jumlah_murid': 15},
    {'id': 2, 'nama': 'TK A2', 'jumlah_murid': 14},
  ],
  List<Map<String, dynamic>> kegiatan = const [],
  List<Map<String, dynamic>> pengumuman = const [],
}) => {
  'kelas_saya': kelas,
  'progres_rapor': {
    'total': 29,
    'draft': 0,
    'diajukan': 0,
    'revisi': 0,
    'terbit': 0,
  },
  'kegiatan_terbaru': kegiatan,
  'pengumuman_terbaru': pengumuman,
  'agenda_mendatang': <Object>[],
  'keuangan_kelas': {'lunas': 0, 'belum': 0},
};

Map<String, dynamic> berandaKepalaSekolahContoh({
  int rapor = 3,
  int pendaftar = 0,
}) => {
  'statistik': {
    'murid_aktif': 60,
    'guru_aktif': 6,
    'kelas': 4,
    'wali_murid': 61,
  },
  'keuangan_bulan_ini': {
    'total_tagihan': 9000000,
    'terbayar': 4500000,
    'belum_terbayar': 4500000,
    'persen_lunas': 50.0,
  },
  'grafik_pemasukan': <Object>[],
  'tertunda': {
    'rapor_diajukan': rapor,
    'pendaftaran_baru': pendaftar,
    'murid_menunggu_nis': 0,
    'murid_data_belum_lengkap': 0,
  },
  'pengumuman_terbaru': <Object>[],
  'agenda_mendatang': <Object>[],
};

Map<String, dynamic> sukses(Object? data) => {
  'success': true,
  'message': 'Berhasil',
  'data': data,
  'meta': null,
};

Map<String, dynamic> gagal(
  String kode, {
  String pesan = 'Pesan dari backend',
  Map<String, List<String>>? errors,
}) => {'success': false, 'message': pesan, 'code': kode, 'errors': errors};

Map<String, dynamic> tagihanContoh({
  int id = 181,
  String jenis = 'SPP',
  String? periode = '2026-09-01',
  int total = 150000,
  int terbayar = 0,
  int potongan = 0,
  String jatuhTempo = '2026-09-10',
  String status = 'belum_bayar',
  String? lunasPada,
  String? catatan,
  List<Map<String, dynamic>>? pembayaran,
}) => {
  'id': id,
  'kode': 'INV-202609-00001',
  'murid': {
    'id': 1,
    'nis': 'TA20260001',
    'nama_lengkap': 'Asman Contoh',
    'nama_panggilan': 'Asman',
    'kelas': {'id': 1, 'nama': 'TK A1'},
  },
  'jenis_tagihan': {
    'id': 1,
    'nama': jenis,
    'periode': periode == null ? 'sekali' : 'bulanan',
  },
  'tahun_ajaran_id': 1,
  'periode': periode,
  'nominal': total + potongan,
  'potongan': potongan,
  'total': total,
  'terbayar': terbayar,
  'sisa': total - terbayar,
  'jatuh_tempo': jatuhTempo,
  'status': status,
  'lunas_at': lunasPada,
  'catatan': catatan,
  'created_at': '2026-09-01T00:10:00+07:00',
  'pembayaran': ?pembayaran,
};

Map<String, dynamic> pembayaranContoh({
  int id = 116,
  int jumlah = 150000,
  String status = 'diterima',
  String? alasan,
  Map<String, dynamic>? tagihan,
}) => {
  'id': id,
  'kode': 'PAY-20260902-00001',
  'tagihan_id': 181,
  'metode': 'tunai',
  'jumlah': jumlah,
  'tanggal_bayar': '2026-09-02',
  'status': status,
  'alasan_penolakan': null,
  'alasan_pembatalan': alasan,
  'tagihan': ?tagihan,
};

Map<String, dynamic> berandaContoh({
  List<Map<String, dynamic>> tagihan = const [],
  Map<String, dynamic>? info,
  bool dataLengkap = true,
  List<Map<String, dynamic>> kegiatan = const [],
  List<Map<String, dynamic>> pengumuman = const [],
  List<Map<String, dynamic>> agenda = const [
    {
      'id': 6,
      'judul': 'Libur semester 1',
      'deskripsi': null,
      'tanggal_mulai': '2026-12-21',
      'tanggal_selesai': '2027-01-02',
      'jenis': 'libur',
    },
  ],
}) => {
  'anak': {'id': 1, 'nama_panggilan': 'Asman', 'data_lengkap': dataLengkap},
  'tagihan_aktif': tagihan,
  'total_belum_bayar': tagihan.fold<int>(0, (n, t) => n + (t['sisa'] as int)),
  'kegiatan_terbaru': kegiatan,
  'pengumuman_terbaru': pengumuman,
  'agenda_mendatang': agenda,
  'info_sekolah': info,
};

/// Satu baris `GET /kelas`.
Map<String, dynamic> kelasDaftarContoh(
  int id,
  String nama, {
  bool aktif = true,
}) => {
  'id': id,
  'nama': nama,
  'jumlah_murid': 15,
  'tahun_ajaran': {'id': aktif ? 2 : 1, 'nama': '2026/2027', 'is_aktif': aktif},
};

Map<String, dynamic> kegiatanContoh({
  int id = 5,
  String judul = 'Membatik daun',
  int jumlahFoto = 2,
  int guru = 3,
}) => {
  'id': id,
  'kelas': {'id': 1, 'nama': 'TK A1'},
  'guru': {'id': guru, 'nama': 'Bu Sari'},
  'tanggal': '2026-12-18',
  'tema': 'Lingkunganku',
  'judul': judul,
  'deskripsi': 'Anak-anak mencetak pola daun di kain.',
  'foto': [
    for (var i = 1; i <= jumlahFoto; i++)
      {
        'id': id * 10 + i,
        'url': 'http://uji/media/foto-$i',
        'caption': i == 1 ? 'Memilih daun' : null,
        'urutan': i,
      },
  ],
  'created_at': '2026-12-18T10:00:00+07:00',
};

Map<String, dynamic> pengumumanContoh({
  int id = 7,
  String judul = 'Pentas akhir tahun',
  String isi = '<p>Isi formulir di <a href="https://contoh.test/form">tautan ini</a>.</p><ol><li>Baju putih</li><li>Bekal</li></ol>',
  Map<String, dynamic>? lampiran,
  bool disematkan = false,
  bool draf = false,
}) => {
  'id': id,
  'judul': judul,
  'slug': 'pentas',
  'isi': isi,
  'lampiran': lampiran,
  'target': 'semua',
  'is_publik': false,
  'is_pinned': disematkan,
  'penulis': {'id': 1, 'nama': 'Kepala Sekolah'},
  'published_at': draf ? null : '2026-12-20T08:00:00+07:00',
  'created_at': '2026-12-20T08:00:00+07:00',
  'updated_at': '2026-12-20T08:00:00+07:00',
};

const lampiranPdfContoh = {
  'nama': 'Surat izin.pdf',
  'jenis': 'pdf',
  'ukuran': 245000,
  'url': 'http://uji/media/surat',
};

Map<String, dynamic> notifikasiContoh({
  String id = 'a1',
  String judul = 'Tagihan baru',
  String url = '/dashboard/tagihan/181',
  bool dibaca = false,
}) => {
  'id': id,
  'jenis': 'tagihan_baru',
  'judul': judul,
  'pesan': 'SPP September 2026 untuk Asman.',
  'url': url,
  'dibaca_at': dibaca ? '2026-12-20T08:00:00+07:00' : null,
  'created_at': '2026-12-20T07:30:00+07:00',
};

Map<String, dynamic> dataAnakContoh({
  bool lengkap = false,
  List<Map<String, dynamic>> wali = const [],
  Map<String, dynamic>? orangTua,
  List<String> kurang = const [],
  String status = 'aktif',
  Map<String, dynamic> isian = const {},
}) => {
  'id': 1,
  'nis': 'TA20260001',
  'nama_lengkap': 'Asman Contoh',
  'nama_panggilan': 'Asman',
  'jenis_kelamin': 'L',
  'tempat_lahir': 'Semarang',
  'tanggal_lahir': '2021-03-14',
  'alamat': 'Jl. Contoh 1',
  'status': status,
  'kelas': {'id': 1, 'nama': 'TK A1', 'tingkat': 'A'},
  'riwayat_penyakit': null,
  'catatan_khusus': 'Alergi udang',
  'data_lengkap': lengkap,
  'data_kurang': kurang,
  'nik': '3374000000000001',
  'orang_tua':
      orangTua ??
      {
        'ayah': {'nama': 'Budi', 'no_hp': '081200000001'},
        'ibu': {'nama': 'Sri', 'no_hp': null},
        'wali': null,
      },
  'wali': wali,
  ...isian,
};

/// Murid lama dari Excel: hanya data diri yang terisi. [kecuali] dianggap sudah diisi, nilainya di [isian] atau [orangTua].
Map<String, dynamic> dataAnakKosongContoh({
  Map<String, dynamic> isian = const {},
  Map<String, dynamic> orangTua = const {},
  Set<String> kecuali = const {},
}) => dataAnakContoh(
  kurang: [
    for (final isian in [
      'nik',
      'desa_kelurahan',
      'kecamatan',
      'kabupaten_kota',
      'provinsi',
      'kewarganegaraan',
      'anak_ke',
      'status_yatim_piatu',
      'kontak_utama',
      for (final orang in ['ayah', 'ibu'])
        for (final kolom in [
          'status',
          'nama',
          'tempat_lahir',
          'tanggal_lahir',
          'agama',
          'kewarganegaraan',
          'pendidikan_terakhir',
          'pekerjaan',
          'alamat_rumah',
        ])
          '$orang.$kolom',
      'ayah.no_hp',
    ])
      if (!kecuali.contains(isian)) isian,
  ],
  isian: {'nik': null, ...isian},
  orangTua: {'ayah': null, 'ibu': null, 'wali': null, ...orangTua},
);

/// Satu akun wali di `wali` balasan `GET /murid/{id}`.
Map<String, dynamic> waliContoh({
  String nama = 'Sri Wahyuni',
  String hubungan = 'ibu',
  String? noHp = '081200000002',
  bool utama = true,
}) => {
  'id': 1,
  'nama': nama,
  'email': null,
  'username': 'TA20260001',
  'no_hp': noHp,
  'hubungan': hubungan,
  'is_kontak_utama': utama,
  'tertaut_at': '2026-07-10T08:00:00+07:00',
};

const muridContoh = ['Asman Contoh', 'Bilqis Contoh', 'Citra Contoh'];

/// Dari balasan `GET /kelas/{id}` BE lokal. Id murid urut dari 1. [pindah] tetap ada di daftar dengan status keluar.
Map<String, dynamic> kelasContoh({
  int id = 1,
  String nama = 'TK A1',
  List<String> murid = muridContoh,
  Set<int> pindah = const {},
}) => {
  'id': id,
  'nama': nama,
  'tingkat': 'A',
  'kapasitas': 30,
  'jumlah_murid': murid.length - pindah.length,
  'tahun_ajaran': {'id': 1, 'nama': '2026/2027', 'is_aktif': true},
  'wali_kelas': {'id': 2, 'nama': 'Sari Wulandari'},
  'guru_pendamping': null,
  'created_at': '2026-07-01T08:00:00+07:00',
  'murid': [
    for (final (i, m) in murid.indexed)
      {
        'id': i + 1,
        'nis': 'TA2026000${i + 1}',
        'nama_lengkap': m,
        'nama_panggilan': m.split(' ').first,
        'jenis_kelamin': 'P',
        'status': 'aktif',
        'status_kelas': pindah.contains(i + 1) ? 'keluar' : 'aktif',
        'foto_url': null,
      },
  ],
};

/// Dari balasan `GET /kelas/{id}/absensi-murid` BE lokal. [status] kosong kalau belum dicatat.
Map<String, dynamic> absensiMuridContoh({
  String tanggal = '2026-12-28',
  String? alasan,
  List<String> murid = muridContoh,
  Map<int, (String, String?)> status = const {},
}) => {
  'tanggal': tanggal,
  'bisa_dicatat': alasan == null,
  'alasan': alasan,
  'murid': [
    for (final (i, m) in murid.indexed)
      {
        'murid': {'id': i + 1, 'nis': 'TA2026000${i + 1}', 'nama_lengkap': m},
        'status': status[i + 1]?.$1,
        'keterangan': status[i + 1]?.$2,
      },
  ],
};

const semuaHadir = {1: ('hadir', null), 2: ('hadir', null), 3: ('hadir', null)};

Map<String, dynamic> rekapMuridContoh({int hari = 18}) => {
  'bulan': '2026-12',
  'hari_tercatat': hari,
  'murid': [
    for (final (i, m) in muridContoh.indexed)
      {
        'murid': {'id': i + 1, 'nis': null, 'nama_lengkap': m},
        'hadir': i == 2 ? 0 : hari - i,
        'izin': 0,
        'sakit': i == 1 ? 1 : 0,
        'alpa': 0,
      },
  ],
};

/// Dari balasan `GET /absensi/hari-ini` BE lokal. [jam] adalah jam server hari Senin, 28 Desember 2026.
Map<String, dynamic> absensiHariIniContoh({
  String jam = '07:00',
  Map<String, dynamic>? masuk,
  Map<String, dynamic>? pulang,
  bool hariKerja = true,
  bool libur = false,
  String? tanggalMulai = '2026-12-01',
  Map<String, dynamic>? lokasi = const {
    'latitude': -6.9903,
    'longitude': 110.4229,
  },
  List<Map<String, dynamic>> susulan = const [],
}) {
  bool di(String buka, String tutup) =>
      hariKerja && jam.compareTo(buka) >= 0 && jam.compareTo(tutup) <= 0;
  return {
    'tanggal': '2026-12-28',
    'waktu_server': '2026-12-28T$jam:10+07:00',
    'hari_kerja': hariKerja,
    'tanggal_libur': libur,
    'tanggal_mulai': tanggalMulai,
    'lokasi': lokasi,
    'radius_meter': 100,
    'batas_akurasi_meter': 100,
    'masuk': {
      'buka': '06:30',
      'batas_terlambat': '07:15',
      'tutup': '09:00',
      'terbuka': di('06:30', '09:00'),
      'absensi': masuk,
    },
    'pulang': {
      'buka': '11:00',
      'tutup': '15:00',
      'terbuka': di('11:00', '15:00'),
      'absensi': pulang,
      'boleh_lebih_awal':
          hariKerja &&
          jam.compareTo('11:00') < 0 &&
          pulang == null &&
          const ['hadir', 'terlambat'].contains(masuk?['status']),
    },
    'susulan': susulan,
  };
}

Map<String, dynamic> absensiContoh({
  int id = 40,
  String tanggal = '2026-12-28',
  String jenis = 'masuk',
  String? status = 'hadir',
  String? jam = '06:58',
  String? keterangan,
  bool pulangAwal = false,
  bool susulan = false,
  String? catatan,
  Map<String, dynamic>? lampiran,
}) => {
  'id': id,
  'user_id': 3,
  'tanggal': tanggal,
  'jenis': jenis,
  'status': jenis == 'pulang' ? null : status,
  'waktu': jam == null ? null : '${tanggal}T$jam:20+07:00',
  'latitude': jam == null ? null : -6.9903,
  'longitude': jam == null ? null : 110.4229,
  'akurasi_meter': jam == null ? null : 12,
  'jarak_meter': jam == null ? null : 11,
  'ada_foto': jam != null,
  'keterangan': keterangan,
  'pulang_awal': pulangAwal,
  'susulan': susulan,
  'lampiran': lampiran,
  'catatan_koreksi': catatan,
  'dikoreksi_oleh': catatan == null ? null : {'id': 1, 'nama': 'Siti Aminah'},
  'dikoreksi_at': catatan == null ? null : '${tanggal}T12:00:00+07:00',
};

Map<String, dynamic> susulanContoh({
  int id = 5,
  String jenis = 'masuk',
  String berlakuSampai = '2026-12-28T23:59:59+07:00',
  String? dipakai,
}) => {
  'id': id,
  'user_id': 3,
  'tanggal': '2026-12-26',
  'jenis': jenis,
  'catatan': 'Wifi sekolah mati',
  'berlaku_sampai': berlakuSampai,
  'dipakai_at': dipakai,
  'diberikan_oleh': {'id': 1, 'nama': 'Siti Aminah'},
};

/// Dari balasan `GET /auth/me` BE lokal untuk Kepala Sekolah.
Map<String, dynamic> kepalaSekolahContoh() => {
  ...guruContoh(peran: 'super_admin'),
  'id': 1,
  'name': 'Siti Aminah',
  'guru': null,
};

/// Satu baris `peserta` di `GET /absensi/harian`.
Map<String, dynamic> pesertaContoh(
  int id,
  String nama, {
  String? jabatan = 'Guru Kelas',
  Map<String, dynamic>? masuk,
  Map<String, dynamic>? pulang,
  List<Map<String, dynamic>> akses = const [],
}) => {
  'user': {'id': id, 'nama': nama, 'jabatan': jabatan},
  'masuk': masuk,
  'pulang': pulang,
  'akses_susulan': akses,
};

/// Dari balasan `GET /absensi/harian` BE lokal.
Map<String, dynamic> absensiHarianContoh({
  String tanggal = '2026-12-28',
  bool hariKerja = true,
  bool libur = false,
  String? tanggalMulai = '2026-12-01',
  bool bisaBeriSusulan = true,
  required List<Map<String, dynamic>> peserta,
}) => {
  'tanggal': tanggal,
  'hari_kerja': hariKerja,
  'tanggal_libur': libur,
  'tanggal_mulai': tanggalMulai,
  'bisa_beri_susulan': bisaBeriSusulan,
  'peserta': peserta,
};

/// Dari balasan `GET /absensi/rekap` BE lokal.
Map<String, dynamic> rekapGuruContoh(
  int id,
  String nama, {
  int hadir = 0,
  int terlambat = 0,
  int izin = 0,
  int sakit = 0,
  int tidakHadir = 0,
  int tanpaPulang = 0,
}) => {
  'user': {'id': id, 'nama': nama, 'jabatan': 'Guru Kelas'},
  'hadir': hadir,
  'terlambat': terlambat,
  'izin': izin,
  'sakit': sakit,
  'tidak_hadir': tidakHadir,
  'tidak_absen_pulang': tanpaPulang,
};
