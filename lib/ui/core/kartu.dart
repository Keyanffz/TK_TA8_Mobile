import 'package:material_ui/material_ui.dart';

import 'tema/warna.dart';

/// Hal terpenting di halaman. Satu-satunya yang berbayangan, supaya terbaca lebih dulu.
class KartuUtama extends StatelessWidget {
  const KartuUtama({
    required this.child,
    this.diakhiriTombolTeks = false,
    super.key,
  });

  final Widget child;

  /// Tombol teks sudah membawa ruang kosongnya sendiri, jadi jarak ke tepi bawah kartunya dikurangi.
  final bool diakhiriTombolTeks;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Warna.kartu,
      borderRadius: BorderRadius.circular(24),
      boxShadow: const [
        BoxShadow(color: Warna.bayangan, blurRadius: 12, offset: Offset(0, 4)),
      ],
    ),
    // Material supaya riak sentuhan tombol di dalamnya terlihat.
    child: Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, diakhiriTombolTeks ? 8 : 20),
        child: child,
      ),
    ),
  );
}

/// Kotak-kotak yang dibaca sendiri-sendiri: tagihan, pembayaran, pengumuman, notifikasi, agenda.
class Grup extends StatelessWidget {
  const Grup(this.baris, {super.key}) : _menyatu = false;

  /// Satu kotak dengan garis tipis antarbaris, untuk rincian dan menu.
  const Grup.menyatu(this.baris, {super.key}) : _menyatu = true;

  final List<Widget> baris;
  final bool _menyatu;

  static Widget _kotak(Widget isi) => Material(
    color: Warna.kartu,
    clipBehavior: Clip.antiAlias,
    borderRadius: BorderRadius.circular(20),
    child: isi,
  );

  @override
  Widget build(BuildContext context) {
    final isi = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, b) in baris.indexed) ...[
          if (i > 0)
            _menyatu
                ? const Divider(height: 1, indent: 16, endIndent: 16)
                : const SizedBox(height: 12),
          _menyatu ? b : _kotak(b),
        ],
      ],
    );
    return _menyatu ? _kotak(isi) : isi;
  }
}

/// Satu kalimat pengganti daftar yang kosong atau tidak bisa ditampilkan.
class KotakKosong extends StatelessWidget {
  const KotakKosong(this.teks, {super.key}) : ikon = null, tombol = null;

  /// Satu-satunya isi halaman: mengisi layarnya, dan menawarkan langkah berikutnya kalau ada.
  const KotakKosong.sehalaman(
    this.teks, {
    required IconData this.ikon,
    this.tombol,
    super.key,
  });

  final String teks;
  final IconData? ikon;
  final Widget? tombol;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final ikon = this.ikon;
    return Grup([
      if (ikon == null)
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(teks, style: huruf.bodyLarge),
        )
      else
        ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: MediaQuery.sizeOf(context).height * 0.52,
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Warna.hijauLembut,
                  child: Icon(ikon, size: 40, color: Warna.hijauTua),
                ),
                const SizedBox(height: 20),
                Text(teks, textAlign: TextAlign.center, style: huruf.bodyLarge),
                if (tombol case final tombol?) ...[
                  const SizedBox(height: 20),
                  tombol,
                ],
              ],
            ),
          ),
        ),
    ]);
  }
}

/// Pemilik halaman di `KartuUtama`: huruf awal, nama, dan satu keterangan.
class KepalaNama extends StatelessWidget {
  const KepalaNama(this.nama, {required this.keterangan, super.key});

  final String nama;
  final String keterangan;

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Row(
        children: [
          Bulatan.inisial(nama),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nama, style: huruf.titleLarge),
                Text(
                  keterangan,
                  style: huruf.bodyMedium?.copyWith(color: Warna.teksRedup),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Catatan di dalam `KartuUtama`: ikon, satu atau dua kalimat, dan tombol kalau ada yang bisa dilakukan.
class KotakCatatan extends StatelessWidget {
  const KotakCatatan(this.teks, {required this.ikon, this.tombol, super.key});

  final String teks;
  final Widget ikon;
  final Widget? tombol;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Warna.latarMenu,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Padding(
      padding: EdgeInsets.fromLTRB(12, 12, 12, tombol == null ? 12 : 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ikon,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(teks, style: Theme.of(context).textTheme.bodyMedium),
                ?tombol,
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Lingkaran 40 di kiri baris atau kartu: ikon status, atau huruf awal nama.
class Bulatan extends StatelessWidget {
  const Bulatan({
    required this.warna,
    required this.latar,
    required this.child,
    super.key,
  });

  /// Huruf awal nama. Tidak dibacakan karena namanya tertulis di sebelahnya.
  factory Bulatan.inisial(String nama) => Bulatan(
    warna: Warna.hijauTua,
    latar: Warna.hijauLembut,
    child: ExcludeSemantics(child: Text(nama.characters.first.toUpperCase())),
  );

  final Color warna;
  final Color latar;
  final Widget child;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: 20,
    backgroundColor: latar,
    foregroundColor: warna,
    child: IconTheme.merge(
      data: IconThemeData(color: warna, size: 22),
      child: DefaultTextStyle.merge(
        style: Theme.of(context).textTheme.titleLarge?.copyWith(color: warna),
        child: child,
      ),
    ),
  );
}
