import '../../utils/format.dart';
import 'formulir_anak.dart';
import 'pengguna.dart';

class OrangTua {
  const OrangTua({required this.nama, required this.noHp});

  static OrangTua? dariJson(Object? json) => switch (json) {
    {'nama': final String nama, 'no_hp': final String? noHp} => OrangTua(
      nama: nama,
      noHp: noHp,
    ),
    _ => null,
  };

  final String nama;
  final String? noHp;
}

/// Yang bisa dihubungi guru. Nomornya selalu ada.
typedef KontakWali = ({String nama, HubunganAnak hubungan, String noHp});

/// Data satu anak dari `GET /murid/{id}`. NIK sengaja tidak dibaca karena tidak ditampilkan.
class DataAnak {
  const DataAnak({
    required this.id,
    required this.nis,
    required this.namaLengkap,
    required this.aktif,
    required this.keterangan,
    required this.jenisKelamin,
    required this.tempatLahir,
    required this.tanggalLahir,
    required this.alamat,
    required this.riwayatPenyakit,
    required this.catatanKhusus,
    required this.ayah,
    required this.ibu,
    required this.lengkap,
    required this.formulir,
    required this.kontak,
  });

  factory DataAnak.fromJson(Map<String, dynamic> json) {
    final orangTua = json['orang_tua'] as Map<String, dynamic>;
    final status = StatusMurid.dariApi(json['status'] as String);
    final kelas = (json['kelas'] as Map<String, dynamic>?)?['nama'] as String?;
    return DataAnak(
      id: json['id'] as int,
      nis: json['nis'] as String?,
      namaLengkap: json['nama_lengkap'] as String,
      aktif: status == StatusMurid.aktif,
      keterangan: keteranganMurid(status, kelas),
      jenisKelamin: json['jenis_kelamin'] == 'L' ? 'Laki-laki' : 'Perempuan',
      tempatLahir: json['tempat_lahir'] as String?,
      tanggalLahir: DateTime.parse(json['tanggal_lahir'] as String),
      alamat: json['alamat'] as String?,
      riwayatPenyakit: json['riwayat_penyakit'] as String?,
      catatanKhusus: json['catatan_khusus'] as String?,
      ayah: OrangTua.dariJson(orangTua['ayah']),
      ibu: OrangTua.dariJson(orangTua['ibu']),
      lengkap: json['data_lengkap'] as bool,
      formulir: FormulirAnak.fromJson(json),
      kontak: _kontak(json['wali'] as List, orangTua),
    );
  }

  /// Akun wali yang tertaut, kontak utama dulu, lalu orang tua di formulir yang nomornya belum disebut.
  static List<KontakWali> _kontak(List wali, Map<String, dynamic> orangTua) {
    final tertaut = wali.cast<Map<String, dynamic>>();
    final perNomor = <String, KontakWali>{};
    void tambah(Object? nama, String hubungan, Object? noHp) {
      if (noHp is! String || noHp.trim().isEmpty) return;
      final sebutan = HubunganAnak.values.byName(hubungan);
      perNomor.putIfAbsent(
        nomorWhatsApp(noHp) ?? noHp,
        () => (
          nama: nama is String ? nama : sebutan.label,
          hubungan: sebutan,
          noHp: noHp.trim(),
        ),
      );
    }

    for (final utama in [true, false]) {
      for (final w in tertaut.where((w) => w['is_kontak_utama'] == utama)) {
        tambah(w['nama'], w['hubungan'] as String, w['no_hp']);
      }
    }
    for (final h in HubunganAnak.values) {
      if (orangTua[h.name] case final Map<String, dynamic> orang) {
        tambah(orang['nama'], h.name, orang['no_hp']);
      }
    }
    return perNomor.values.toList();
  }

  final int id;
  final String? nis;
  final String namaLengkap;
  final bool aktif;
  final String keterangan;
  final String jenisKelamin;
  final String? tempatLahir;
  final DateTime tanggalLahir;
  final String? alamat;
  final String? riwayatPenyakit;
  final String? catatanKhusus;
  final OrangTua? ayah;
  final OrangTua? ibu;

  /// False kalau masih ada isian wajib formulir yang kosong.
  final bool lengkap;
  final FormulirAnak formulir;
  final List<KontakWali> kontak;
}

enum HubunganAnak {
  ayah('Ayah'),
  ibu('Ibu'),
  wali('Wali');

  const HubunganAnak(this.label);

  final String label;
}
