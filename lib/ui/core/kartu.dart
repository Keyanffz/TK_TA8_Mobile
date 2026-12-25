import 'package:material_ui/material_ui.dart';

import 'tema/warna.dart';

/// Hal terpenting di halaman. Satu-satunya yang berbayangan, karena menumpang di tepi blok hijau.
class KartuUtama extends StatelessWidget {
  const KartuUtama({required this.child, super.key});

  final Widget child;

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
      child: Padding(padding: const EdgeInsets.all(20), child: child),
    ),
  );
}

/// Baris-baris sejenis: sudut luar besar, sudut antarbaris kecil.
class Grup extends StatelessWidget {
  const Grup(this.baris, {super.key});

  final List<Widget> baris;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, isi) in baris.indexed) ...[
        if (i > 0) const SizedBox(height: 3),
        Material(
          color: Warna.kartu,
          clipBehavior: Clip.antiAlias,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(i == 0 ? 20 : 6),
            bottom: Radius.circular(i == baris.length - 1 ? 20 : 6),
          ),
          child: isi,
        ),
      ],
    ],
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
