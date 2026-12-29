import 'package:material_ui/material_ui.dart';

import 'tema/tema.dart';
import 'tema/ukuran.dart';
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
        // Isinya sejajar dengan isi kotak `Grup` di bawahnya.
        padding: EdgeInsets.fromLTRB(
          Ukuran.isi,
          Ukuran.isi,
          Ukuran.isi,
          diakhiriTombolTeks ? 6 : Ukuran.isi,
        ),
        child: child,
      ),
    ),
  );
}

/// Satu kotak untuk tiap baris yang berdiri sendiri atau bisa ditekan: kelas, murid, tagihan, menu.
class Grup extends StatelessWidget {
  const Grup(this.baris, {super.key}) : _menyatu = false, foto = null;

  /// Rincian satu benda di satu kotak, dipisahkan jarak: `BarisRincian` atau `BarisJumlah`.
  const Grup.menyatu(this.baris, {this.foto, super.key}) : _menyatu = true;

  final List<Widget> baris;

  /// Di atas rinciannya, selebar kotak.
  final Widget? foto;
  final bool _menyatu;

  static Widget _kotak(Widget isi) => Material(
    color: Warna.kartu,
    clipBehavior: Clip.antiAlias,
    borderRadius: BorderRadius.circular(Ukuran.sudut),
    child: isi,
  );

  @override
  Widget build(BuildContext context) {
    if (!_menyatu) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Ukuran.antarKotak,
        children: [for (final b in baris) _kotak(b)],
      );
    }
    return _kotak(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?foto,
          if (baris.isNotEmpty)
            Padding(
              // Ditambah jarak tiap barisnya sendiri, jadinya sama dengan jarak ke tepi kiri.
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: baris,
              ),
            ),
        ],
      ),
    );
  }
}

/// Isi satu kotak di `Grup`: jarak ke tepinya dan tinggi minimalnya sama di semua daftar.
class IsiKotak extends StatelessWidget {
  const IsiKotak({
    required this.child,
    this.diakhiriTombolTeks = false,
    super.key,
  });

  final Widget child;

  /// Lihat [KartuUtama.diakhiriTombolTeks].
  final bool diakhiriTombolTeks;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: Ukuran.tinggiBaris),
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        Ukuran.isi,
        12,
        Ukuran.isi,
        diakhiriTombolTeks ? 2 : 12,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        heightFactor: 1,
        child: child,
      ),
    ),
  );
}

/// Judul bagian di atas daftarnya, dengan tautan ke daftar lengkapnya kalau ada.
class JudulBagian extends StatelessWidget {
  const JudulBagian(this.judul, {this.saatSemua, super.key});

  final String judul;
  final VoidCallback? saatSemua;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    // Setinggi tautannya, supaya jarak judul ke isinya sama dengan atau tanpa tautan.
    constraints: const BoxConstraints(minHeight: 48),
    child: Wrap(
      spacing: 12,
      alignment: WrapAlignment.spaceBetween,
      runAlignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(judul, style: Theme.of(context).textTheme.titleLarge),
        if (saatSemua != null)
          TextButton(
            onPressed: saatSemua,
            style: tombolTeksRata,
            child: Text('Lihat Semua', semanticsLabel: 'Lihat semua $judul'),
          ),
      ],
    ),
  );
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
        IsiKotak(child: Text(teks, style: huruf.bodyLarge))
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
                  style: huruf.bodyLarge?.copyWith(color: Warna.teksRedup),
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
                Text(teks, style: Theme.of(context).textTheme.bodyLarge),
                ?tombol,
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Lingkaran 40 di kiri baris atau kartu: ikon status, atau huruf awal nama. Yang `kecil` untuk tombol di bar hijau.
class Bulatan extends StatelessWidget {
  const Bulatan({
    required this.warna,
    required this.latar,
    required this.child,
    this.kecil = false,
    super.key,
  });

  /// Huruf awal nama. Tidak dibacakan karena namanya tertulis di sebelahnya.
  factory Bulatan.inisial(String nama, {bool kecil = false}) => Bulatan(
    warna: Warna.hijauTua,
    latar: Warna.hijauLembut,
    kecil: kecil,
    child: ExcludeSemantics(child: Text(nama.characters.first.toUpperCase())),
  );

  final Color warna;
  final Color latar;
  final Widget child;
  final bool kecil;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: kecil ? 15 : 20,
    backgroundColor: latar,
    foregroundColor: warna,
    child: IconTheme.merge(
      data: IconThemeData(color: warna, size: 22),
      child: DefaultTextStyle.merge(
        style:
            (kecil
                    ? Theme.of(context).textTheme.labelLarge
                    : Theme.of(context).textTheme.titleLarge)
                ?.copyWith(color: warna),
        child: child,
      ),
    ),
  );
}
