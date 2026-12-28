import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/galat_api.dart';
import '../../domain/models/data_anak.dart';
import '../../domain/models/formulir_anak.dart';
import '../../routing/rute.dart';
import '../core/form/form_view_model.dart';
import '../core/form/periksa_form.dart';
import '../core/form/pesan_galat.dart';
import '../core/form/tanya_buang.dart';
import '../core/form/tombol_kirim.dart';
import '../core/gerak.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../core/tema/warna.dart';
import '../sesi/sesi_view_model.dart';
import 'isian_anak.dart';
import 'lengkapi_data_anak_view_model.dart';

/// Menanyakan dulu kalau ada isian data anak yang belum disimpan, lalu membuangnya. False kalau pengguna tetap di sana.
Future<bool> tinggalkanFormulir(BuildContext context, WidgetRef ref) async {
  if (ref.read(simpanFormulirProvider).mengirim) return false;
  final dibuka = ref.read(formulirBelumDisimpanProvider);
  if (dibuka == null) return true;
  final formulir = lengkapiProvider(dibuka);
  if (ref.read(formulir).value?.kini case final bagian?) {
    final buang = await tanyaBuang(
      context,
      judul: 'Buang isian ini?',
      isi:
          'Isian di bagian ${bagian.judul} belum disimpan. Bagian yang sudah disimpan tidak akan hilang.',
    );
    if (!buang || !context.mounted) return false;
    ref.read(formulir.notifier).buang();
  }
  ref.read(formulirBelumDisimpanProvider.notifier).tandai(null);
  return true;
}

/// Dari luar tab Akun, yang mungkin masih menyimpan formulir anak lain.
Future<void> bukaFormulir(BuildContext context, WidgetRef ref, int id) async {
  if (ref.read(formulirBelumDisimpanProvider)?.id != id &&
      !await tinggalkanFormulir(context, ref)) {
    return;
  }
  if (context.mounted) context.go(Rute.lengkapiAnak(id));
}

/// Formulir data anak untuk walinya, satu bagian per layar. Hanya menanyakan yang masih kosong.
class LengkapiDataAnakScreen extends ConsumerWidget {
  const LengkapiDataAnakScreen(this.id, {this.hanya, super.key});

  final int id;

  /// Membuka satu bagian saja, tanpa melanjutkan ke bagian lain.
  final BagianFormulir? hanya;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dibuka = (id: id, hanya: hanya);
    final nilai = ref.watch(lengkapiProvider(dibuka));
    final form = ref.watch(simpanFormulirProvider);
    final keadaan = nilai.value;
    final nama = switch (ref.watch(sesiProvider).value) {
      WaliMasuk(:final pengguna) =>
        pengguna.anak.where((a) => a.id == id).firstOrNull?.namaPanggilan,
      _ => null,
    };
    return PopScope(
      canPop: !form.mengirim && (keadaan?.jawaban.isEmpty ?? true),
      onPopInvokedWithResult: (sudah, _) async {
        if (sudah || !await tinggalkanFormulir(context, ref)) return;
        if (context.mounted) context.pop();
      },
      child: Halaman(
        judul: 'Lengkapi Data ${nama ?? 'Anak'}',
        bisaKembali: true,
        bawah: keadaan != null && keadaan.jumlah > 1 && keadaan.kini != null
            ? _Kemajuan(keadaan)
            : null,
        isi: GantiHalus(
          tinggiTetap: true,
          child: IsiDariBackend<KeadaanLengkapi>(
            key: ValueKey((dibuka, keadaan?.kini)),
            nilai: nilai,
            muatUlang: () => ref.refresh(lengkapiProvider(dibuka).future),
            utama: keadaan?.kini == null
                ? null
                : (k) => KartuUtama(
                    child: _Bagian(k, dibuka: dibuka, form: form, nama: nama),
                  ),
            lainnya: (k) => [
              if (k.kini == null)
                const KotakKosong('Tidak ada lagi yang perlu Anda isi.'),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bagian ke berapa, di bawah bar hijau supaya tetap terlihat saat isiannya digulir.
class _Kemajuan extends StatelessWidget {
  const _Kemajuan(this.keadaan);

  final KeadaanLengkapi keadaan;

  @override
  Widget build(BuildContext context) {
    final KeadaanLengkapi(:dilewati, :jumlah) = keadaan;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Bagian ${dilewati.length + 1} dari $jumlah',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Warna.teksRedup),
        ),
        const SizedBox(height: 6),
        ExcludeSemantics(
          child: TweenAnimationBuilder(
            tween: Tween<double>(end: dilewati.length / jumlah),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : lamaGerak,
            curve: Curves.easeInOut,
            builder: (_, isi, _) => LinearProgressIndicator(
              value: isi,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
              color: Warna.hijau,
              backgroundColor: Warna.hijauLembutTua,
            ),
          ),
        ),
      ],
    );
  }
}

/// Isinya dari [keadaan] saat dibuat, bukan dari provider, supaya bagian yang memudar keluar tidak ikut berganti.
class _Bagian extends ConsumerStatefulWidget {
  const _Bagian(
    this.keadaan, {
    required this.dibuka,
    required this.form,
    required this.nama,
  });

  final KeadaanLengkapi keadaan;
  final FormulirDibuka dibuka;
  final KeadaanForm form;
  final String? nama;

  @override
  ConsumerState<_Bagian> createState() => _BagianState();
}

class _BagianState extends ConsumerState<_Bagian> {
  final _form = GlobalKey<FormState>();
  bool _periksaWajib = true;

  LengkapiViewModel get _vm =>
      ref.read(lengkapiProvider(widget.dibuka).notifier);

  Future<void> _simpan({required bool lengkap}) async {
    _periksaWajib = lengkap;
    if (!periksaForm(_form)) return;
    final form = ref.read(simpanFormulirProvider.notifier);
    DataAnak? hasil;
    await form.kirim(() async {
      final tersimpan = await _vm.simpan();
      await form.tandaiBerhasil();
      hasil = tersimpan;
    });
    if (!mounted) return;
    if (hasil case final anak?) return _lanjut(anak);
    if (ref.read(simpanFormulirProvider).galat?.isian.isEmpty ?? true) return;
    // Menunggu pesan di atas tombolnya selesai terbuka, karena selama itu halamannya mengikuti tombol.
    await Future<void>.delayed(lamaGerak * 2);
    if (mounted) periksaForm(_form);
  }

  void _lanjut([DataAnak? anak]) {
    ref.read(simpanFormulirProvider.notifier).hapusGalat();
    if (_vm.lanjut(anak)) return;
    if (anak != null && anak.lengkap && !widget.keadaan.anak.lengkap) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Data ${widget.nama} sudah lengkap.')),
      );
    }
    context.pop();
  }

  /// Penolakan untuk isian yang tidak ada di bagian ini ditulis di sini, karena tidak punya tempat lain.
  String? _pesanUmum(List<String> ditanyakan) {
    final galat = widget.form.galat;
    if (galat == null) return null;
    if (galat.kode == KodeGalat.terlaluSering &&
        (galat.tungguDetik ?? 0) > 3600) {
      return 'NIK sudah terlalu sering ditolak hari ini. Coba lagi besok, atau minta sekolah memeriksanya.';
    }
    final lain = {
      for (final MapEntry(:key, :value) in galat.isian.entries)
        if (!ditanyakan.contains(key)) value,
    };
    return lain.isEmpty ? widget.form.pesanUmum : lain.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final huruf = Theme.of(context).textTheme;
    final KeadaanLengkapi(:formulir, :jawaban) = widget.keadaan;
    final bagian = widget.keadaan.kini!;
    final ditanyakan = formulir.ditanyakan(bagian, jawaban);
    bool wajib(String isian) => formulir.wajib(bagian, isian, jawaban);
    final wajibKosong = ditanyakan.any(
      (isian) => wajib(isian) && !jawaban.containsKey(isian),
    );
    final penjelasan = _penjelasan(bagian);
    final nanti = switch (jawaban.isEmpty) {
      _ when widget.dibuka.hanya != null => null,
      true => bagian.opsional ? 'Lewati' : 'Isi Nanti',
      false => wajibKosong ? 'Isi Sisanya Nanti' : null,
    };
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(bagian.judul, style: huruf.titleLarge),
          ),
          if (penjelasan != null) ...[
            const SizedBox(height: 4),
            Text(penjelasan, style: huruf.bodyLarge),
          ],
          const SizedBox(height: 16),
          // Yang bergantung pada jawaban lain muncul dan hilang di tempatnya.
          for (final isian in bagian.isian)
            GantiHalus(
              key: ValueKey(isian),
              child: ditanyakan.contains(isian)
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _isian(isian, wajib: wajib(isian)),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          const SizedBox(height: 4),
          Text(
            'Setelah disimpan, hanya sekolah yang dapat mengubahnya.',
            style: huruf.bodyMedium?.copyWith(color: Warna.teksRedup),
          ),
          const SizedBox(height: 12),
          PesanGalat(_pesanUmum(ditanyakan)),
          TombolKirim(
            label: widget.keadaan.sisa.length > 1
                ? 'Simpan dan Lanjut'
                : 'Simpan',
            labelMengirim: 'Menyimpan...',
            keadaan: widget.form,
            saatDitekan: bagian.opsional && jawaban.isEmpty
                ? null
                : () => _simpan(lengkap: true),
          ),
          if (nanti != null) ...[
            const SizedBox(height: 4),
            TextButton(
              onPressed: widget.form.mengirim
                  ? null
                  : jawaban.isEmpty
                  ? _lanjut
                  : () => _simpan(lengkap: false),
              child: Text(nanti),
            ),
          ],
        ],
      ),
    );
  }

  Widget _isian(String isian, {required bool wajib}) {
    final KeadaanLengkapi(:formulir, :jawaban, :kini) = widget.keadaan;
    final kontak = isian == 'kontak_utama'
        ? {
            for (final h in formulir.pilihanKontak(jawaban))
              h.name: [h.label, ?formulir.noHp(h)].join(', '),
          }
        : null;
    return IsianAnak(
      isian,
      // Pilihannya bisa berkurang setelah jawaban lain berubah, jadi radionya dimulai lagi.
      key: ValueKey((isian, kontak?.keys.join())),
      nilai: jawaban[isian],
      wajib: wajib,
      periksaWajib: () => _periksaWajib,
      tandaOpsional: !wajib && !kini!.opsional,
      pilihan: kontak,
      galat: widget.form.pesanIsian(isian),
      saatBerubah: (nilai) {
        ref.read(simpanFormulirProvider.notifier).hapusGalat();
        _vm.jawab(isian, nilai);
      },
    );
  }

  String? _penjelasan(BagianFormulir bagian) {
    final DataAnak(:alamat, :formulir) = widget.keadaan.anak;
    String? tercatat(HubunganAnak orang) => switch (formulir.nama(orang)) {
      final nama? => 'Nama yang tercatat: $nama.',
      null => null,
    };
    return switch (bagian) {
      BagianFormulir.anak || BagianFormulir.kontak => null,
      BagianFormulir.alamat =>
        alamat == null ? null : 'Alamat yang sudah tercatat: $alamat',
      BagianFormulir.ayah ||
      BagianFormulir.pekerjaanAyah => tercatat(HubunganAnak.ayah),
      BagianFormulir.ibu ||
      BagianFormulir.pekerjaanIbu => tercatat(HubunganAnak.ibu),
      BagianFormulir.wali || BagianFormulir.kesehatan =>
        'Semua isian di bagian ini boleh dikosongkan.',
    };
  }
}
