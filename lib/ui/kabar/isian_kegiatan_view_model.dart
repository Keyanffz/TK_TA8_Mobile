import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/kabar_repository.dart';
import '../../data/repositories/kelas_repository.dart';
import '../../data/services/galat_api.dart';
import '../../data/services/gudang_foto.dart';
import '../../data/services/kamera_hp.dart';
import '../../domain/models/beranda_guru.dart';
import '../../domain/models/kegiatan.dart';
import '../../utils/format.dart';
import '../beranda/beranda_view_model.dart';
import '../core/form/form_view_model.dart';
import '../sesi/sesi_view_model.dart';
import 'kabar_view_model.dart';

final semuaKelasProvider = FutureProvider.autoDispose<List<KelasDiampu>>(
  (ref) => ref.watch(kelasRepositoryProvider).aktif(),
);

/// Kelas yang kegiatannya bisa dicatat: yang diampu guru, atau semua kelas untuk Kepala Sekolah.
/// Kelas guru dari data Beranda, jadi tidak perlu dimuat lagi.
final kelasKegiatanProvider =
    Provider.autoDispose<AsyncValue<List<KelasDiampu>>>((ref) {
      final sesi = ref.watch(sesiProvider).value;
      return sesi is StafMasuk && sesi.staf.kepalaSekolah
          ? ref.watch(semuaKelasProvider)
          : ref.watch(berandaGuruProvider).whenData((b) => b.kelas);
    });

/// Isian yang sudah ditulis sebelum kamera dibuka. Ikut disimpan selama itu, karena Android bisa mematikan app.
class DrafKegiatan {
  const DrafKegiatan({
    required this.isian,
    this.id,
    this.kelas,
    this.foto = const [],
    this.dihapus = const {},
  });

  static const _penanda = 'kegiatan:';

  /// Null kalau fotonya bukan untuk kegiatan.
  static DrafKegiatan? dariTeks(String teks) {
    if (!teks.startsWith(_penanda)) return null;
    final json =
        jsonDecode(teks.substring(_penanda.length)) as Map<String, dynamic>;
    return DrafKegiatan(
      id: json['id'] as int?,
      kelas: json['kelas'] as int?,
      isian: (
        judul: json['judul'] as String,
        tema: json['tema'] as String,
        tanggal: DateTime.parse(json['tanggal'] as String),
        cerita: json['cerita'] as String,
      ),
      foto: [for (final alamat in json['foto'] as List) File(alamat as String)],
      dihapus: {for (final id in json['dihapus'] as List) id as int},
    );
  }

  /// Kegiatan yang sedang diubah, atau null kalau baru.
  final int? id;
  final int? kelas;
  final IsianKegiatan isian;

  /// Dari HP, belum dikirim.
  final List<File> foto;

  /// Id foto tersimpan yang akan dihapus.
  final Set<int> dihapus;

  DrafKegiatan dengan(KeadaanFoto keadaan) => DrafKegiatan(
    id: id,
    kelas: kelas,
    isian: isian,
    foto: keadaan.baru,
    dihapus: keadaan.dihapus,
  );

  /// Dengan foto yang baru diambil. Yang sudah dibuang Android tidak ikut.
  DrafKegiatan ditambah(List<File> baru) => DrafKegiatan(
    id: id,
    kelas: kelas,
    isian: isian,
    foto: [
      for (final f in [...foto, ...baru])
        if (f.existsSync()) f,
    ],
    dihapus: dihapus,
  );

  String keTeks() =>
      _penanda +
      jsonEncode({
        'id': id,
        'kelas': kelas,
        'judul': isian.judul,
        'tema': isian.tema,
        'tanggal': tanggalApi(isian.tanggal),
        'cerita': isian.cerita,
        'foto': [for (final f in foto) f.path],
        'dihapus': [...dihapus],
      });
}

/// [terkirim] dari 0 sampai 1, hanya ada selama fotonya dikirim.
typedef KeadaanFoto = ({
  List<File> baru,
  Set<int> dihapus,
  String? galat,
  double? terkirim,
});

final simpanKegiatanProvider =
    NotifierProvider.autoDispose<FormViewModel, KeadaanForm>(FormViewModel.new);

final hapusKegiatanProvider =
    NotifierProvider.autoDispose<HapusKegiatan, KeadaanForm>(HapusKegiatan.new);

/// Formulir kegiatan yang terbuka berisi sesuatu yang belum disimpan. Dibaca sebelum notifikasi yang diketuk dibuka.
final kegiatanBelumDisimpanProvider =
    NotifierProvider.autoDispose<KegiatanBelumDisimpan, bool>(
      KegiatanBelumDisimpan.new,
    );

class KegiatanBelumDisimpan extends Notifier<bool> {
  @override
  bool build() => false;

  void tandai({required bool belum}) => state = belum;
}

final isianKegiatanProvider =
    NotifierProvider.autoDispose<IsianKegiatanViewModel, KeadaanFoto>(
      IsianKegiatanViewModel.new,
    );

/// Foto dan pengiriman satu formulir kegiatan. Fotonya bertahan kalau kirimannya gagal, dan dibuang dari HP saat
/// formulirnya ditutup.
class IsianKegiatanViewModel extends Notifier<KeadaanFoto> {
  static const maksimalSekaliKirim = 10;
  static const maksimalPerKegiatan = 30;

  KabarRepository get _repo => ref.read(kabarRepositoryProvider);

  /// Percobaan sebelumnya mungkin sudah tersimpan: galatnya datang sesudah kirimannya bisa saja diterima.
  bool _mungkinTersimpan = false;
  Set<int>? _idFotoSemula;
  final _sudahDihapus = <int>{};

  @override
  KeadaanFoto build() {
    ref.onDispose(ref.watch(kameraHpProvider).buangKegiatan);
    return (baru: const [], dihapus: const {}, galat: null, terkirim: null);
  }

  void _ubah({
    List<File>? baru,
    Set<int>? dihapus,
    String? galat,
    double? terkirim,
  }) => state = (
    baru: baru ?? state.baru,
    dihapus: dihapus ?? state.dihapus,
    galat: galat,
    terkirim: terkirim,
  );

  /// Berapa foto lagi yang bisa ditambah ke kegiatan yang sudah punya [tersimpan] foto.
  int sisa(int tersimpan) {
    final muat =
        maksimalPerKegiatan -
        (tersimpan - state.dihapus.length) -
        state.baru.length;
    final sekaliKirim = maksimalSekaliKirim - state.baru.length;
    return muat < sekaliKirim ? muat : sekaliKirim;
  }

  /// Melanjutkan formulir dari sebelum app dimatikan Android.
  void pulihkan(DrafKegiatan draf) =>
      _ubah(baru: draf.foto, dihapus: draf.dihapus);

  Future<void> tambah(
    DrafKegiatan draf, {
    required int tersimpan,
    bool galeri = false,
  }) async {
    final kamera = ref.read(kameraHpProvider);
    var foto = const <File>[];
    String? galat;
    try {
      foto = await kamera.ambilKegiatan(
        untuk: draf.dengan(state).keTeks(),
        sisa: sisa(tersimpan),
        galeri: galeri,
      );
    } on PlatformException catch (_) {
      galat = galeri ? 'Ada foto yang tidak dapat dibuka. Pilih foto lain.' : 'Kamera tidak dapat dibuka. Tutup aplikasi lain yang menggunakan kamera, lalu coba lagi.';
    }
    if (!ref.mounted) {
      await kamera.buangKegiatan();
    } else if (foto.isNotEmpty || galat != null) {
      _ubah(baru: [...state.baru, ...foto], galat: galat);
    }
  }

  void lepas(File foto) => _ubah(
    baru: [
      for (final f in state.baru)
        if (f != foto) f,
    ],
  );

  void hapus(int idFoto) => _ubah(dihapus: {...state.dihapus, idFoto});

  /// Hasilnya id kegiatan yang tersimpan.
  Future<int> simpanBaru(int kelas, IsianKegiatan isian) async {
    final foto = _baca();
    final idGuru = switch (ref.read(sesiProvider).value) {
      StafMasuk(:final staf) => staf.idGuru,
      _ => null,
    };
    int? id;
    if (_mungkinTersimpan) {
      id = await _repo.cariKegiatan(
        kelas,
        isian,
        idGuru: idGuru,
        jumlahFoto: foto.length,
      );
    }
    id ??= await _kirim<int>(
      () => _repo.tambahKegiatan(kelas, isian, foto, saatMaju: _maju),
    );
    _muatUlang();
    return id;
  }

  /// Hanya mengirim yang berubah. Kalau putus di tengah, percobaan berikutnya melanjutkan sisanya.
  Future<void> simpanPerubahan(Kegiatan lama, IsianKegiatan isian) async {
    final foto = _baca();
    final semula = _idFotoSemula ??= {for (final f in lama.foto) ?f.id};
    if (isian != lama.isian) await _repo.ubahKegiatan(lama.id, isian);
    for (final f in lama.foto) {
      final id = f.id;
      if (!state.dihapus.contains(id) || _sudahDihapus.contains(id)) continue;
      await _repo.hapusFotoKegiatan(id!);
      _sudahDihapus.add(id);
      await ref.read(gudangFotoProvider).buang(f);
    }
    if (foto.isNotEmpty) {
      final sudahMasuk =
          _mungkinTersimpan &&
          (await _repo.satuKegiatan(lama.id)).foto
                  .where((f) => !semula.contains(f.id))
                  .length >=
              foto.length;
      if (!sudahMasuk) {
        await _kirim(
          () => _repo.tambahFotoKegiatan(lama.id, foto, saatMaju: _maju),
        );
      }
    }
    if (ref.mounted) ref.invalidate(kegiatanProvider(lama.id));
    _muatUlang();
  }

  void _maju(double terkirim) {
    if (ref.mounted) _ubah(terkirim: terkirim);
  }

  Future<T> _kirim<T>(Future<T> Function() aksi) async {
    try {
      return await aksi();
    } on GalatApi catch (galat) {
      _mungkinTersimpan =
          galat.kode == KodeGalat.jaringan || galat.kode == KodeGalat.server;
      rethrow;
    } finally {
      if (ref.mounted) _ubah();
    }
  }

  List<Uint8List> _baca() {
    final ada = [
      for (final f in state.baru)
        if (f.existsSync()) f,
    ];
    if (ada.length < state.baru.length) {
      const pesan =
          'Ada foto yang sudah tidak ada di HP. Tambahkan foto itu kembali, lalu simpan.';
      _ubah(baru: ada);
      throw const GalatApi(KodeGalat.isianSalah, pesan);
    }
    return [for (final f in ada) f.readAsBytesSync()];
  }

  void _muatUlang() {
    if (!ref.mounted) return;
    ref
      ..invalidate(daftarKegiatanProvider)
      ..invalidate(berandaGuruProvider);
  }
}

class HapusKegiatan extends FormViewModel {
  /// Galatnya, atau null kalau berhasil.
  Future<GalatApi?> hapus(Kegiatan kegiatan) async {
    // Daftarnya tetap harus dimuat ulang walau halamannya ditutup selama menghapus.
    final tahan = ref.keepAlive();
    try {
      await kirim(() async {
        await ref.read(kabarRepositoryProvider).hapusKegiatan(kegiatan.id);
        for (final foto in kegiatan.foto) {
          await ref.read(gudangFotoProvider).buang(foto);
        }
        ref
          ..invalidate(daftarKegiatanProvider)
          ..invalidate(berandaGuruProvider);
      });
      return state.galat;
    } finally {
      tahan.close();
    }
  }
}
