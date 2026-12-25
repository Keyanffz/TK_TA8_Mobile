import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/kegiatan.dart';
import 'klien_api.dart';
import 'pembuka_berkas.dart';

final gudangFotoProvider = Provider<GudangFoto>(
  (ref) =>
      GudangFoto(ref.watch(klienApiProvider), ref.watch(pembukaBerkasProvider)),
);

/// Foto disimpan sementara di HP supaya kuota wali tidak terpakai untuk foto yang sama. Ikut terhapus saat keluar.
class GudangFoto {
  const GudangFoto(this._klien, this._berkas);

  final KlienApi _klien;
  final PembukaBerkas _berkas;

  // ponytail: tanpa batas jumlah, Android membersihkan folder sementara saat penyimpanan menipis.
  Future<Uint8List> ambil(Foto foto) async {
    final berkas = await _berkas.tempat('foto-${foto.kunci}');
    if (berkas.existsSync()) return berkas.readAsBytes();

    final isi = Uint8List.fromList(await _klien.unduhTautan(foto.url));
    try {
      // Ditulis ke nama lain dulu supaya unduhan yang terputus tidak tersimpan sebagai foto rusak.
      final sementara = await _berkas.tempat(
        'foto-${foto.kunci}.${identityHashCode(isi)}',
      );
      await sementara.writeAsBytes(isi, flush: true);
      await sementara.rename(berkas.path);
    } on Exception catch (_) {
      // Penyimpanan penuh: fotonya tetap bisa tampil dari memori.
    }
    return isi;
  }

  Future<void> buang(Foto foto) async {
    final berkas = await _berkas.tempat('foto-${foto.kunci}');
    if (berkas.existsSync()) await berkas.delete();
  }
}
