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
  'anak': null,
  'tagihan_aktif': tagihan,
  'total_belum_bayar': tagihan.fold<int>(0, (n, t) => n + (t['sisa'] as int)),
  'kegiatan_terbaru': <Object>[],
  'pengumuman_terbaru': <Object>[],
  'agenda_mendatang': agenda,
  'info_sekolah': info,
};
