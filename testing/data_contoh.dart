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
