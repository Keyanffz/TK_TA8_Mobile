import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/anak_repository.dart';
import '../../data/services/galat_api.dart';
import '../../domain/models/data_anak.dart';
import '../../domain/models/formulir_anak.dart';
import '../beranda/beranda_view_model.dart';
import '../core/form/form_view_model.dart';

final dataAnakProvider = FutureProvider.autoDispose.family<DataAnak, int>(
  (ref, id) => ref.watch(anakRepositoryProvider).detail(id),
);

/// Formulir satu anak. [hanya] membuka satu bagian saja, selain itu semua bagian yang belum lengkap.
typedef FormulirDibuka = ({int id, BagianFormulir? hanya});

class KeadaanLengkapi {
  const KeadaanLengkapi({
    required this.anak,
    required this.sisa,
    this.dilewati = const {},
    this.jawaban = const {},
  });

  final DataAnak anak;

  /// Bagian yang belum dikerjakan, yang pertama sedang terbuka.
  final List<BagianFormulir> sisa;

  /// Sudah disimpan atau dilewati sejak formulirnya dibuka, jadi tidak ditawarkan lagi.
  final Set<BagianFormulir> dilewati;

  /// Isian bagian yang terbuka dan belum disimpan.
  final Jawaban jawaban;

  FormulirAnak get formulir => anak.formulir;
  BagianFormulir? get kini => sisa.firstOrNull;
  int get jumlah => dilewati.length + sisa.length;
}

final lengkapiProvider = AsyncNotifierProvider.autoDispose
    .family<LengkapiViewModel, KeadaanLengkapi, FormulirDibuka>(
      LengkapiViewModel.new,
    );

final simpanFormulirProvider =
    NotifierProvider.autoDispose<FormViewModel, KeadaanForm>(FormViewModel.new);

/// Formulir yang isiannya belum disimpan, atau null. Dibaca menu bawah, karena mengetuk tab Akun menutup formulirnya.
final formulirBelumDisimpanProvider =
    NotifierProvider.autoDispose<FormulirBelumDisimpan, FormulirDibuka?>(
      FormulirBelumDisimpan.new,
    );

class FormulirBelumDisimpan extends Notifier<FormulirDibuka?> {
  @override
  FormulirDibuka? build() => null;

  void tandai(FormulirDibuka? formulir) => state = formulir;
}

/// Isian hanya ada di memori sampai bagiannya disimpan. Data keluarga tidak ditulis ke HP.
class LengkapiViewModel extends AsyncNotifier<KeadaanLengkapi> {
  LengkapiViewModel(this.dibuka);

  final FormulirDibuka dibuka;

  AnakRepository get _repo => ref.read(anakRepositoryProvider);

  @override
  Future<KeadaanLengkapi> build() async {
    final anak = await ref.watch(anakRepositoryProvider).detail(dibuka.id);
    if (!ref.mounted) return _susun(anak);
    final hasil = _susun(anak, state.value);
    _tandai(hasil);
    return hasil;
  }

  /// Bagian yang tersisa menurut data terbaru. Isian dari [lama] dipertahankan selama masih ditanyakan.
  KeadaanLengkapi _susun(DataAnak anak, [KeadaanLengkapi? lama]) {
    final formulir = anak.formulir;
    final hanya = dibuka.hanya;
    final dilewati = lama?.dilewati ?? const {};
    final sisa = [
      for (final b in hanya == null ? formulir.bagian : [hanya])
        if (!dilewati.contains(b) && formulir.adaYangKosong(b)) b,
    ];
    final kini = sisa.firstOrNull;
    final jawaban = lama?.jawaban ?? const <String, Object>{};
    final ditanyakan = kini == null
        ? const <String>[]
        : formulir.ditanyakan(kini, jawaban);
    return KeadaanLengkapi(
      anak: anak,
      sisa: sisa,
      dilewati: dilewati,
      jawaban: {
        for (final MapEntry(:key, :value) in jawaban.entries)
          if (ditanyakan.contains(key)) key: value,
      },
    );
  }

  void _tandai(KeadaanLengkapi keadaan) => ref
      .read(formulirBelumDisimpanProvider.notifier)
      .tandai(keadaan.jawaban.isEmpty ? null : dibuka);

  void _pakai(KeadaanLengkapi keadaan) {
    state = AsyncData(keadaan);
    _tandai(keadaan);
  }

  /// [nilai] kosong menghapus jawabannya.
  void jawab(String isian, Object? nilai) {
    final KeadaanLengkapi(:anak, :sisa, :dilewati, :jawaban) =
        state.requireValue;
    final baru = {...jawaban}..remove(isian);
    if (nilai != null && '$nilai'.trim().isNotEmpty) baru[isian] = nilai;
    _pakai(
      KeadaanLengkapi(
        anak: anak,
        sisa: sisa,
        dilewati: dilewati,
        jawaban: baru,
      ),
    );
  }

  void buang() {
    final KeadaanLengkapi(:anak, :sisa, :dilewati) = state.requireValue;
    _pakai(KeadaanLengkapi(anak: anak, sisa: sisa, dilewati: dilewati));
  }

  /// Menyimpan bagian yang terbuka. Hasilnya diserahkan ke [lanjut] sesudah centangnya terlihat.
  Future<DataAnak> simpan() async {
    final KeadaanLengkapi(:anak, :formulir, :kini, :jawaban) =
        state.requireValue;
    final isi = formulir.kiriman(kini!, jawaban);
    if (isi.isEmpty) return anak;
    try {
      final hasil = await _repo.lengkapi(dibuka.id, isi);
      if (ref.mounted) {
        ref
          ..invalidate(dataAnakProvider(dibuka.id))
          ..invalidate(berandaProvider);
      }
      return hasil;
    } on GalatApi catch (galat) {
      if (galat.kode == KodeGalat.isianSalah && ref.mounted) {
        await _perbarui();
      }
      rethrow;
    }
  }

  /// Isian yang ditolak bisa jadi baru saja diisi orang tua lain dari HP-nya, jadi tidak perlu ditanyakan lagi.
  Future<void> _perbarui() async {
    try {
      final anak = await _repo.detail(dibuka.id);
      if (ref.mounted) _pakai(_susun(anak, state.requireValue));
    } on GalatApi catch (_) {}
  }

  /// Membuka bagian berikutnya. False kalau tidak ada lagi, dan keadaannya tidak diubah karena halamannya akan ditutup.
  bool lanjut([DataAnak? tersimpan]) {
    final KeadaanLengkapi(:anak, :kini, :dilewati) = state.requireValue;
    final berikut = _susun(
      tersimpan ?? anak,
      KeadaanLengkapi(
        anak: anak,
        sisa: const [],
        dilewati: {...dilewati, ?kini},
      ),
    );
    if (berikut.kini == null) {
      ref.read(formulirBelumDisimpanProvider.notifier).tandai(null);
      return false;
    }
    _pakai(berikut);
    return true;
  }
}
