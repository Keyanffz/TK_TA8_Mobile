import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/notifikasi_repository.dart';
import '../../data/services/galat_api.dart';
import '../../data/services/penyimpanan.dart';
import '../../data/services/push_hp.dart';
import '../sesi/sesi_view_model.dart';
import 'notifikasi_view_model.dart';

/// Hidup selama menu utama terbuka, jadi HP hanya didaftarkan untuk wali yang sudah masuk.
final pushProvider = AsyncNotifierProvider.autoDispose<PushViewModel, IzinPush>(
  PushViewModel.new,
);

class PushViewModel extends AsyncNotifier<IzinPush> {
  String? _alamat;

  /// Backend sudah atau sedang menerima [_alamat].
  bool _terkirim = false;

  PushHp get _push => ref.read(pushHpProvider);
  NotifikasiRepository get _repo => ref.read(notifikasiRepositoryProvider);
  Penyimpanan get _penyimpanan => ref.read(penyimpananProvider);

  // Backend baru mendaftarkan HP wali (Fase 9 di docs/prd/aplikasi-mobile-v2-guru.md).
  bool get _staf => ref.read(sesiProvider).value is StafMasuk;

  @override
  Future<IzinPush> build() async {
    if (_staf) return IzinPush.tidakTersedia;
    final alamat = _push.alamat.listen(_kirim);
    final datang = _push.datangSaatTerbuka.listen(
      (_) => ref
        ..invalidate(jumlahBelumDibacaProvider)
        ..invalidate(daftarNotifikasiProvider),
    );
    ref.onDispose(() {
      alamat.cancel();
      datang.cancel();
    });

    final izin = await _terapkan(await _push.izin());
    if (izin != IzinPush.belumDitanya || !ref.mounted) return izin;
    final pernah = await _penyimpanan.baca(KunciSimpan.pushDitawarkan);
    return pernah == null ? izin : _setelahDitawarkan(izin);
  }

  /// Wali bisa mengubah izinnya di Pengaturan HP, dan pendaftaran bisa gagal karena tidak ada internet.
  Future<void> periksaLagi() async {
    if (_staf || !state.hasValue || state.value == IzinPush.belumDitanya) {
      return;
    }
    final izin = await _terapkan(await _push.izin());
    if (ref.mounted) state = AsyncData(_setelahDitawarkan(izin));
  }

  Future<IzinPush> nyalakan() async {
    await _tandaiDitawarkan();
    final izin = _setelahDitawarkan(await _terapkan(await _push.mintaIzin()));
    if (ref.mounted) state = AsyncData(izin);
    return izin;
  }

  Future<void> nanti() async {
    await _tandaiDitawarkan();
    if (ref.mounted) state = const AsyncData(IzinPush.mati);
  }

  /// Tanda baca yang gagal tersimpan tidak perlu mengganggu wali yang sedang membuka halamannya.
  Future<void> tandaiDibaca(String id) async {
    try {
      await _repo.baca(id);
    } on GalatApi {
      return;
    }
    if (ref.mounted) ref.invalidate(jumlahBelumDibacaProvider);
  }

  static IzinPush _setelahDitawarkan(IzinPush izin) =>
      izin == IzinPush.belumDitanya ? IzinPush.mati : izin;

  Future<void> _tandaiDitawarkan() =>
      _penyimpanan.tulis(KunciSimpan.pushDitawarkan, 'ya');

  Future<IzinPush> _terapkan(IzinPush izin) async {
    if (izin == IzinPush.nyala && !_terkirim && ref.mounted) {
      final alamat = _alamat;
      await (alamat == null ? _push.daftar() : _kirim(alamat));
    }
    return izin;
  }

  Future<void> _kirim(String alamat) async {
    if (!ref.mounted || (_terkirim && alamat == _alamat)) return;
    _alamat = alamat;
    _terkirim = true;
    try {
      await _repo.daftarkanHp(alamat);
    } on GalatApi {
      // Dicoba lagi oleh periksaLagi().
      _terkirim = false;
    }
  }
}
