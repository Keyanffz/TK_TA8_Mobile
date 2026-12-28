import 'package:material_ui/material_ui.dart';

import '../../domain/models/absensi.dart';
import '../../domain/models/kelas.dart';
import '../../domain/models/tagihan.dart';
import 'kartu.dart';
import 'tema/warna.dart';

enum _Nada {
  sukses(Warna.hijauTua, Warna.hijauLembut, Icons.check_rounded),
  bahaya(Warna.bahaya, Warna.bahayaLembut, Icons.priority_high_rounded),
  menunggu(Warna.menunggu, Warna.menungguLembut, Icons.schedule_rounded),
  netral(Warna.teksRedup, Warna.netralLembut, Icons.block_rounded);

  const _Nada(this.warna, this.latar, this.ikon);

  factory _Nada.tagihan(StatusTagihan status) => switch (status) {
    StatusTagihan.lunas => sukses,
    StatusTagihan.terlambat => bahaya,
    StatusTagihan.belumBayar || StatusTagihan.menungguVerifikasi => menunggu,
    StatusTagihan.dibatalkan || StatusTagihan.lain => netral,
  };

  factory _Nada.pembayaran(StatusPembayaran status) => switch (status) {
    StatusPembayaran.diterima => sukses,
    StatusPembayaran.ditolak => bahaya,
    StatusPembayaran.menunggu => menunggu,
    StatusPembayaran.dibatalkan || StatusPembayaran.lain => netral,
  };

  factory _Nada.absensi(StatusAbsensi status) => switch (status) {
    StatusAbsensi.hadir => sukses,
    StatusAbsensi.tidakHadir => bahaya,
    StatusAbsensi.terlambat => menunggu,
    StatusAbsensi.izin || StatusAbsensi.sakit || StatusAbsensi.lain => netral,
  };

  factory _Nada.absensiMurid(StatusAbsensiMurid status) => switch (status) {
    StatusAbsensiMurid.hadir => sukses,
    StatusAbsensiMurid.alpa => bahaya,
    StatusAbsensiMurid.izin || StatusAbsensiMurid.sakit => netral,
  };

  final Color warna;
  final Color latar;
  final IconData ikon;
}

class LencanaStatus extends StatelessWidget {
  LencanaStatus.tagihan(StatusTagihan status, {String? label, super.key})
    : label = label ?? status.label,
      _nada = _Nada.tagihan(status);

  LencanaStatus.pembayaran(StatusPembayaran status, {super.key})
    : label = status.label,
      _nada = _Nada.pembayaran(status);

  /// Null berarti belum absen masuk.
  LencanaStatus.absensi(StatusAbsensi? status, {super.key})
    : label = status?.label ?? 'Belum Absen',
      _nada = status == null ? _Nada.menunggu : _Nada.absensi(status);

  LencanaStatus.absensiMurid(StatusAbsensiMurid status, {super.key})
    : label = status.label,
      _nada = _Nada.absensiMurid(status);

  /// Absensi murid satu kelas di satu tanggal.
  const LencanaStatus.tercatat({required bool sudah, super.key})
    : label = sudah ? 'Sudah dicatat' : 'Belum dicatat',
      _nada = sudah ? _Nada.sukses : _Nada.menunggu;

  final String label;
  final _Nada _nada;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: _nada.latar,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: _nada.warna, fontWeight: FontWeight.w700),
      ),
    ),
  );
}

/// Status di kiri baris. Tidak dibacakan: teks di sebelahnya wajib menyebut statusnya.
class IkonStatus extends StatelessWidget {
  IkonStatus.tagihan(StatusTagihan status, {super.key})
    : _nada = _Nada.tagihan(status);

  IkonStatus.pembayaran(StatusPembayaran status, {super.key})
    : _nada = _Nada.pembayaran(status);

  final _Nada _nada;

  @override
  Widget build(BuildContext context) =>
      Bulatan(warna: _nada.warna, latar: _nada.latar, child: Icon(_nada.ikon));
}
