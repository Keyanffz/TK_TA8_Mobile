import '../../utils/format.dart';

enum StatusTagihan {
  belumBayar('belum_bayar', 'Belum lunas'),
  menungguVerifikasi('menunggu_verifikasi', 'Menunggu verifikasi'),
  lunas('lunas', 'Lunas'),
  terlambat('terlambat', 'Terlambat'),
  dibatalkan('dibatalkan', 'Dibatalkan'),
  lain('', 'Hubungi sekolah');

  const StatusTagihan(this.kode, this.label);

  factory StatusTagihan.dariApi(String kode) =>
      values.firstWhere((s) => s.kode == kode, orElse: () => lain);

  final String kode;
  final String label;
}

enum StatusPembayaran {
  menunggu('Menunggu verifikasi'),
  diterima('Diterima'),
  ditolak('Ditolak'),
  dibatalkan('Dibatalkan'),
  lain('Hubungi sekolah');

  const StatusPembayaran(this.label);

  factory StatusPembayaran.dariApi(String kode) =>
      values.firstWhere((s) => s.name == kode, orElse: () => lain);

  final String label;
}

class Tagihan {
  const Tagihan({
    required this.id,
    required this.kode,
    required this.nama,
    required this.namaMurid,
    required this.kelas,
    required this.nominal,
    required this.potongan,
    required this.total,
    required this.terbayar,
    required this.sisa,
    required this.jatuhTempo,
    required this.status,
    required this.lunasPada,
    required this.catatan,
    required this.pembayaran,
  });

  factory Tagihan.fromJson(Map<String, dynamic> json) {
    final murid = json['murid'] as Map<String, dynamic>;
    final jenis = json['jenis_tagihan'] as Map<String, dynamic>;
    final periode = json['periode'] as String?;
    final lunasPada = json['lunas_at'] as String?;
    return Tagihan(
      id: json['id'] as int,
      kode: json['kode'] as String,
      nama: periode == null
          ? jenis['nama'] as String
          : '${jenis['nama']} ${formatBulan(DateTime.parse(periode))}',
      namaMurid: murid['nama_panggilan'] as String,
      kelas: (murid['kelas'] as Map<String, dynamic>?)?['nama'] as String?,
      nominal: json['nominal'] as int,
      potongan: json['potongan'] as int,
      total: json['total'] as int,
      terbayar: json['terbayar'] as int,
      sisa: json['sisa'] as int,
      jatuhTempo: DateTime.parse(json['jatuh_tempo'] as String),
      status: StatusTagihan.dariApi(json['status'] as String),
      lunasPada: lunasPada == null ? null : waktuSekolah(lunasPada),
      catatan: json['catatan'] as String?,
      // Hanya dikirim di detail.
      pembayaran: [
        for (final p in json['pembayaran'] as List? ?? const [])
          Pembayaran.fromJson(p as Map<String, dynamic>),
      ],
    );
  }

  final int id;
  final String kode;

  /// "SPP September 2026" untuk tagihan bulanan, "Uang Kegiatan" untuk tagihan sekali.
  final String nama;
  final String namaMurid;
  final String? kelas;
  final int nominal;
  final int potongan;
  final int total;
  final int terbayar;
  final int sisa;
  final DateTime jatuhTempo;
  final StatusTagihan status;
  final DateTime? lunasPada;
  final String? catatan;
  final List<Pembayaran> pembayaran;

  bool get terbuka =>
      status == StatusTagihan.belumBayar || status == StatusTagihan.terlambat;

  bool get dicicil => terbayar > 0 && sisa > 0;
}

class Pembayaran {
  const Pembayaran({
    required this.id,
    required this.kode,
    required this.jumlah,
    required this.tanggal,
    required this.tunai,
    required this.status,
    required this.alasan,
    required this.tagihan,
  });

  factory Pembayaran.fromJson(Map<String, dynamic> json) {
    final tagihan = json['tagihan'] as Map<String, dynamic>?;
    return Pembayaran(
      id: json['id'] as int,
      kode: json['kode'] as String,
      jumlah: json['jumlah'] as int,
      tanggal: DateTime.parse(json['tanggal_bayar'] as String),
      tunai: json['metode'] == 'tunai',
      status: StatusPembayaran.dariApi(json['status'] as String),
      alasan:
          (json['alasan_pembatalan'] ?? json['alasan_penolakan']) as String?,
      tagihan: tagihan == null ? null : Tagihan.fromJson(tagihan),
    );
  }

  final int id;
  final String kode;
  final int jumlah;
  final DateTime tanggal;
  final bool tunai;
  final StatusPembayaran status;

  /// Sebab dibatalkan atau ditolak.
  final String? alasan;

  /// Hanya dikirim di riwayat pembayaran.
  final Tagihan? tagihan;

  String get cara => tunai ? 'Tunai' : 'Transfer bank';
}
