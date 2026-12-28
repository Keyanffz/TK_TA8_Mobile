import 'package:geolocator/geolocator.dart' show Geolocator;

import '../../utils/format.dart';

enum JenisAbsen { masuk, pulang }

enum StatusAbsensi {
  hadir('Hadir', 'hadir'),
  terlambat('Terlambat', 'terlambat'),
  izin('Izin', 'izin'),
  sakit('Sakit', 'sakit'),
  tidakHadir('Tidak Hadir', 'tidak_hadir'),
  lain('Tercatat', '');

  const StatusAbsensi(this.label, this.nilaiApi);

  factory StatusAbsensi.dariApi(String nilai) =>
      values.firstWhere((s) => s.nilaiApi == nilai, orElse: () => lain);

  final String label;
  final String nilaiApi;

  bool get datang => this == hadir || this == terlambat;
}

/// "2 hadir, 1 tidak hadir". Status yang tidak ada tidak disebut.
String ringkasAbsensi(int Function(StatusAbsensi status) jumlah) => [
  for (final s in StatusAbsensi.values)
    if (jumlah(s) case final n when n > 0) '$n ${s.label.toLowerCase()}',
].join(', ');

/// Satu absen masuk atau pulang.
class Absensi {
  const Absensi({
    required this.id,
    required this.tanggal,
    required this.jenis,
    this.status,
    this.waktu,
    this.jarak,
    this.adaFoto = false,
    this.keterangan,
    this.pulangAwal = false,
    this.susulan = false,
    this.lampiran,
    this.catatanKoreksi,
    this.pengoreksi,
    this.dikoreksiPada,
  });

  factory Absensi.fromJson(Map<String, dynamic> json) => Absensi(
    id: json['id'] as int,
    tanggal: DateTime.parse(json['tanggal'] as String),
    jenis: JenisAbsen.values.byName(json['jenis'] as String),
    status: switch (json['status']) {
      final String nilai => StatusAbsensi.dariApi(nilai),
      _ => null,
    },
    waktu: switch (json['waktu']) {
      final String iso => waktuSekolah(iso),
      _ => null,
    },
    jarak: (json['jarak_meter'] as num?)?.round(),
    adaFoto: json['ada_foto'] as bool,
    keterangan: json['keterangan'] as String?,
    pulangAwal: json['pulang_awal'] as bool,
    susulan: json['susulan'] as bool,
    lampiran: switch (json['lampiran']) {
      {'jenis': final String jenis, 'url': final String url} => (
        pdf: jenis == 'pdf',
        url: url,
      ),
      _ => null,
    },
    catatanKoreksi: json['catatan_koreksi'] as String?,
    pengoreksi:
        (json['dikoreksi_oleh'] as Map<String, dynamic>?)?['nama'] as String?,
    dikoreksiPada: switch (json['dikoreksi_at']) {
      final String iso => waktuSekolah(iso),
      _ => null,
    },
  );

  final int id;
  final DateTime tanggal;
  final JenisAbsen jenis;

  /// Hanya absen masuk yang punya status.
  final StatusAbsensi? status;

  /// Null untuk tidak hadir dan absen yang dicatat Kepala Sekolah.
  final DateTime? waktu;

  /// Meter dari sekolah. Null kalau dikirim tanpa lokasi.
  final int? jarak;
  final bool adaFoto;
  final String? keterangan;
  final bool pulangAwal;
  final bool susulan;

  /// Surat atau foto dari pengoreksi. Alamatnya bertanda tangan dan berlaku 30 menit.
  final ({bool pdf, String url})? lampiran;
  final String? catatanKoreksi;
  final String? pengoreksi;
  final DateTime? dikoreksiPada;

  /// Ditandai backend saat jam masuk tutup, jadi masih boleh diganti absen susulan.
  bool get tidakHadirOtomatis =>
      status == StatusAbsensi.tidakHadir &&
      waktu == null &&
      !adaFoto &&
      dikoreksiPada == null;
}

/// Absen masuk dan pulang di satu tanggal.
class HariAbsensi {
  const HariAbsensi(this.tanggal, {this.masuk, this.pulang});

  final DateTime tanggal;
  final Absensi? masuk;
  final Absensi? pulang;

  /// "Masuk 06.58, pulang 11.20", atau null kalau tidak ada jamnya.
  String? get jam {
    final datang = masuk?.status?.datang ?? false;
    final bagian = [
      if (masuk?.waktu case final w? when datang) 'masuk ${formatJam(w)}',
      if (pulang?.waktu case final w?) 'pulang ${formatJam(w)}',
    ].join(', ');
    if (bagian.isEmpty) return null;
    return bagian[0].toUpperCase() + bagian.substring(1);
  }
}

/// `GET /absensi` mengirim absen masuk dan pulang terpisah, terbaru dulu.
List<HariAbsensi> kelompokkanPerHari(List<Absensi> semua) {
  final perTanggal = <DateTime, HariAbsensi>{};
  for (final a in semua) {
    final hari = perTanggal[a.tanggal];
    perTanggal[a.tanggal] = HariAbsensi(
      a.tanggal,
      masuk: a.jenis == JenisAbsen.masuk ? a : hari?.masuk,
      pulang: a.jenis == JenisAbsen.pulang ? a : hari?.pulang,
    );
  }
  return perTanggal.values.toList();
}

/// Izin dari Kepala Sekolah untuk absen di luar jam dan lokasi, sekali pakai.
class AksesSusulan {
  const AksesSusulan({
    required this.id,
    required this.tanggal,
    required this.jenis,
    required this.catatan,
    required this.berlakuSampai,
    required this.dipakai,
  });

  factory AksesSusulan.fromJson(Map<String, dynamic> json) => AksesSusulan(
    id: json['id'] as int,
    tanggal: DateTime.parse(json['tanggal'] as String),
    jenis: JenisAbsen.values.byName(json['jenis'] as String),
    catatan: json['catatan'] as String,
    berlakuSampai: waktuSekolah(json['berlaku_sampai'] as String),
    dipakai: json['dipakai_at'] != null,
  );

  final int id;
  final DateTime tanggal;
  final JenisAbsen jenis;
  final String catatan;
  final DateTime berlakuSampai;
  final bool dipakai;

  bool get aktif => !dipakai && berlakuSampai.isAfter(sekarangDiSekolah());
}

enum ModeAbsen {
  masuk('masuk', 'Absen Masuk'),
  pulang('pulang', 'Absen Pulang'),
  pulangAwal('pulang-awal', 'Pulang Lebih Awal'),
  berhalangan('izin-sakit', 'Izin atau Sakit'),
  susulan('susulan', 'Absen Susulan');

  const ModeAbsen(this.path, this.judul);

  final String path;
  final String judul;

  bool get butuhLokasi => this == masuk || this == pulang || this == pulangAwal;
  bool get butuhKeterangan => this == pulangAwal || this == berhalangan;
}

typedef Posisi = ({double latitude, double longitude, double akurasi});

/// Jam satu jenis absen hari ini, `HH:MM` menurut jam sekolah.
typedef JamAbsen = ({
  String buka,
  String tutup,
  bool terbuka,
  Absensi? absensi,
});

/// Tombol yang tampil, atau null kalau belum bisa absen. [keterangan] menyebut batas jamnya atau sebabnya.
typedef LangkahAbsen = ({JenisAbsen? jenis, String keterangan});

/// Balasan `GET /absensi/hari-ini`. Diterima atau tidaknya absen tetap keputusan backend.
class AbsensiHariIni {
  const AbsensiHariIni({
    required this.tanggal,
    required this.waktuServer,
    required this.hariKerja,
    required this.libur,
    required this.tanggalMulai,
    required this.lokasi,
    required this.radius,
    required this.batasAkurasi,
    required this.masuk,
    required this.batasTerlambat,
    required this.pulang,
    required this.bolehPulangAwal,
    required this.susulan,
  });

  factory AbsensiHariIni.fromJson(Map<String, dynamic> json) {
    final masuk = json['masuk'] as Map<String, dynamic>;
    final pulang = json['pulang'] as Map<String, dynamic>;
    return AbsensiHariIni(
      tanggal: DateTime.parse(json['tanggal'] as String),
      waktuServer: waktuSekolah(json['waktu_server'] as String),
      hariKerja: json['hari_kerja'] as bool,
      libur: json['tanggal_libur'] as bool,
      tanggalMulai: switch (json['tanggal_mulai']) {
        final String tanggal => DateTime.parse(tanggal),
        _ => null,
      },
      lokasi: switch (json['lokasi']) {
        {'latitude': final num lat, 'longitude': final num lng} => (
          latitude: lat.toDouble(),
          longitude: lng.toDouble(),
        ),
        _ => null,
      },
      radius: json['radius_meter'] as int,
      batasAkurasi: json['batas_akurasi_meter'] as int,
      masuk: _jam(masuk),
      batasTerlambat: masuk['batas_terlambat'] as String,
      pulang: _jam(pulang),
      bolehPulangAwal: pulang['boleh_lebih_awal'] as bool,
      susulan: [
        for (final s in json['susulan'] as List)
          AksesSusulan.fromJson(s as Map<String, dynamic>),
      ],
    );
  }

  static JamAbsen _jam(Map<String, dynamic> json) => (
    buka: json['buka'] as String,
    tutup: json['tutup'] as String,
    terbuka: json['terbuka'] as bool,
    absensi: switch (json['absensi']) {
      final Map<String, dynamic> isi => Absensi.fromJson(isi),
      _ => null,
    },
  );

  final DateTime tanggal;
  final DateTime waktuServer;
  final bool hariKerja;
  final bool libur;
  final DateTime? tanggalMulai;

  /// Titik sekolah. Null selama Kepala Sekolah belum mengaturnya, dan selama itu hanya izin dan sakit yang diterima.
  final ({double latitude, double longitude})? lokasi;
  final int radius;
  final int batasAkurasi;
  final JamAbsen masuk;
  final String batasTerlambat;
  final JamAbsen pulang;
  final bool bolehPulangAwal;
  final List<AksesSusulan> susulan;

  HariAbsensi get tercatat =>
      HariAbsensi(tanggal, masuk: masuk.absensi, pulang: pulang.absensi);

  bool get bolehBerhalangan => masuk.terbuka && masuk.absensi == null;

  LangkahAbsen langkah({required bool kepalaSekolah}) {
    LangkahAbsen belum(String sebab) => (jenis: null, keterangan: sebab);
    final koreksi = kepalaSekolah
        ? ''
        : ' Hubungi Kepala Sekolah jika perlu koreksi.';
    final status = masuk.absensi?.status;
    final datang = status?.datang ?? false;
    final jam = _menit(waktuServer);

    if (!hariKerja) {
      return belum(
        libur
            ? 'Hari ini libur sekolah sehingga tidak ada absensi.'
            : 'Hari ini bukan hari kerja sehingga tidak ada absensi.',
      );
    }
    if (tanggalMulai case final mulai? when tanggal.isBefore(mulai)) {
      return belum('Absensi baru berlaku mulai ${formatTanggal(mulai)}.');
    }
    if (lokasi == null) {
      return belum(
        'Lokasi sekolah belum diatur sehingga absen belum dapat dilakukan.'
        '${kepalaSekolah ? '' : ' Minta Kepala Sekolah mengisinya.'}',
      );
    }
    if (bolehBerhalangan) {
      return (
        jenis: JenisAbsen.masuk,
        keterangan:
            'Absen masuk sampai pukul ${_tulis(masuk.tutup)}. Setelah pukul ${_tulis(batasTerlambat)} tercatat terlambat.',
      );
    }
    if (pulang.terbuka && pulang.absensi == null && datang) {
      return (
        jenis: JenisAbsen.pulang,
        keterangan: 'Absen pulang sampai pukul ${_tulis(pulang.tutup)}.',
      );
    }
    if (masuk.absensi == null) {
      return belum(
        jam.compareTo(masuk.buka) < 0
            ? 'Absen masuk dibuka pukul ${_tulis(masuk.buka)}.'
            : 'Absen masuk sudah ditutup pukul ${_tulis(masuk.tutup)} dan Anda belum absen.$koreksi',
      );
    }
    if (!datang) {
      return belum(
        'Tidak ada absen pulang hari ini.'
        '${status == StatusAbsensi.tidakHadir ? koreksi : ''}',
      );
    }
    if (pulang.absensi != null) return belum('Absen hari ini sudah lengkap.');
    return belum(
      jam.compareTo(pulang.buka) < 0
          ? 'Absen pulang dibuka pukul ${_tulis(pulang.buka)}.'
          : 'Absen pulang sudah ditutup pukul ${_tulis(pulang.tutup)}.$koreksi',
    );
  }

  /// Alur yang sedang diisi masih bisa dikirim. False misalnya karena jamnya baru tutup atau sudah absen lewat web.
  bool masihBisa(ModeAbsen mode, int? idSusulan) {
    final terbuka = langkah(kepalaSekolah: false).jenis;
    return switch (mode) {
      ModeAbsen.masuk => terbuka == JenisAbsen.masuk,
      ModeAbsen.pulang => terbuka == JenisAbsen.pulang,
      // Jam pulang yang baru buka tidak membuang alasan yang sudah ditulis; backend mencatatnya sebagai absen pulang biasa.
      ModeAbsen.pulangAwal => bolehPulangAwal || terbuka == JenisAbsen.pulang,
      ModeAbsen.berhalangan => bolehBerhalangan,
      ModeAbsen.susulan => susulan.any((a) => a.id == idSusulan),
    };
  }

  /// Waktu sampai jam absen berikutnya buka atau tutup, atau null kalau tidak ada lagi hari ini.
  Duration? get sampaiBerubah {
    if (!hariKerja) return null;
    // Jam tutup masih berlaku sampai detik ke-59.
    final batas = [
      _pada(masuk.buka),
      _pada(masuk.tutup).add(const Duration(minutes: 1)),
      _pada(pulang.buka),
      _pada(pulang.tutup).add(const Duration(minutes: 1)),
    ].where((b) => b.isAfter(waktuServer)).toList()..sort();
    return batas.firstOrNull?.difference(waktuServer);
  }

  DateTime _pada(String jam) {
    final [j, m] = jam.split(':');
    final w = waktuServer;
    return DateTime.utc(w.year, w.month, w.day, int.parse(j), int.parse(m));
  }

  /// Hanya untuk ditampilkan. Null kalau titik sekolah belum diatur.
  int? jarak(Posisi posisi) => switch (lokasi) {
    final titik? => Geolocator.distanceBetween(
      posisi.latitude,
      posisi.longitude,
      titik.latitude,
      titik.longitude,
    ).ceil(),
    null => null,
  };

  bool kurangTepat(Posisi posisi) => posisi.akurasi > batasAkurasi;

  bool diLuarArea(Posisi posisi) => (jarak(posisi) ?? 0) > radius;

  /// Cukup tepat untuk berhenti mencari: di dalam area, atau di luar walau ketidaktepatannya dihitung.
  bool jelas(Posisi posisi) =>
      !kurangTepat(posisi) &&
      (!diLuarArea(posisi) || jarak(posisi)! - posisi.akurasi > radius);
}

String _menit(DateTime w) =>
    '${'${w.hour}'.padLeft(2, '0')}:${'${w.minute}'.padLeft(2, '0')}';

String _tulis(String jam) => jam.replaceFirst(':', '.');
