enum StatusMurid {
  aktif('Aktif'),
  lulus('Lulus'),
  pindah('Pindah'),
  keluar('Keluar'),
  lain('Tidak aktif');

  const StatusMurid(this.label);

  factory StatusMurid.dariApi(String nilai) =>
      values.firstWhere((s) => s.name == nilai, orElse: () => lain);

  final String label;
}

class Anak {
  const Anak({
    required this.id,
    required this.namaPanggilan,
    required this.status,
    required this.kelas,
  });

  factory Anak.fromJson(Map<String, dynamic> json) => Anak(
    id: json['id'] as int,
    namaPanggilan: json['nama_panggilan'] as String,
    status: StatusMurid.dariApi(json['status'] as String),
    kelas: json['kelas'] as String?,
  );

  final int id;
  final String namaPanggilan;
  final StatusMurid status;
  final String? kelas;

  String get keterangan => keteranganMurid(status, kelas);
}

/// Kelas untuk murid aktif, statusnya untuk yang sudah tidak bersekolah.
String keteranganMurid(StatusMurid status, String? kelas) =>
    status == StatusMurid.aktif ? kelas ?? 'Belum ada kelas' : status.label;

/// Wali murid yang sedang masuk, dari `user` di `/auth/wali/login` dan `/auth/me`.
class Pengguna {
  const Pengguna({
    required this.nama,
    required this.username,
    required this.noHp,
    required this.alamat,
    required this.pekerjaan,
    required this.nik,
    required this.wajibGantiPassword,
    required this.profilLengkap,
    required this.anak,
  });

  factory Pengguna.fromJson(Map<String, dynamic> json) {
    final wali = json['wali_murid'] as Map<String, dynamic>;
    return Pengguna(
      nama: json['name'] as String,
      username: json['username'] as String,
      noHp: json['no_hp'] as String?,
      alamat: wali['alamat'] as String?,
      pekerjaan: wali['pekerjaan'] as String?,
      nik: wali['nik'] as String?,
      wajibGantiPassword: json['wajib_ganti_password'] as bool,
      profilLengkap: wali['profil_lengkap'] as bool,
      anak: [
        for (final anak in wali['anak'] as List)
          Anak.fromJson(anak as Map<String, dynamic>),
      ],
    );
  }

  final String nama;
  final String username;
  final String? noHp;
  final String? alamat;
  final String? pekerjaan;
  final String? nik;
  final bool wajibGantiPassword;
  final bool profilLengkap;
  final List<Anak> anak;

  Pengguna setelahGantiPassword() => Pengguna(
    nama: nama,
    username: username,
    noHp: noHp,
    alamat: alamat,
    pekerjaan: pekerjaan,
    nik: nik,
    wajibGantiPassword: false,
    profilLengkap: profilLengkap,
    anak: anak,
  );

  /// Anak yang terakhir dipilih kalau masih tertaut, selain itu anak pertama.
  Anak? anakAktif(int? idTerpilih) {
    for (final a in anak) {
      if (a.id == idTerpilih) return a;
    }
    return anak.firstOrNull;
  }
}
