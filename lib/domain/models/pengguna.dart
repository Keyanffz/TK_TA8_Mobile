import 'kegiatan.dart';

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

/// Yang sedang masuk, dari `user` di balasan login dan `/auth/me`.
sealed class Akun {
  const Akun();

  factory Akun.fromJson(Map<String, dynamic> json) => switch (json['role']) {
    'wali_murid' => Pengguna.fromJson(json),
    'guru' || 'super_admin' => Staf.fromJson(json),
    final peran => throw FormatException('Peran tidak dikenal', peran),
  };
}

/// Guru atau Kepala Sekolah.
class Staf extends Akun {
  const Staf({
    required this.id,
    required this.nama,
    required this.email,
    required this.kepalaSekolah,
    this.idGuru,
  });

  factory Staf.fromJson(Map<String, dynamic> json) => Staf(
    id: json['id'] as int,
    nama: json['name'] as String,
    email: json['email'] as String,
    kepalaSekolah: json['role'] == 'super_admin',
    idGuru: (json['guru'] as Map<String, dynamic>?)?['id'] as int?,
  );

  final int id;
  final String nama;
  final String email;
  final bool kepalaSekolah;

  /// Profil gurunya, yang disebut sebagai pencatat kegiatan kelas. Berbeda dari [id] akunnya.
  final int? idGuru;

  /// Guru hanya mengurus kegiatan yang dicatatnya sendiri, Kepala Sekolah semuanya.
  bool bisaMengurus(Kegiatan kegiatan) =>
      kepalaSekolah || kegiatan.idGuru == idGuru;

  String get jabatan => kepalaSekolah ? 'Kepala Sekolah' : 'Guru';
}

/// Wali murid.
class Pengguna extends Akun {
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
