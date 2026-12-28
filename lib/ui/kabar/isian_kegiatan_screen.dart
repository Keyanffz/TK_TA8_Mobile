import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/beranda_guru.dart';
import '../../domain/models/kegiatan.dart';
import '../../routing/rute.dart';
import '../../utils/format.dart';
import '../beranda/beranda_view_model.dart';
import '../core/form/aturan_isian.dart';
import '../core/form/form_view_model.dart';
import '../core/form/kolom_ketuk.dart';
import '../core/form/periksa_form.dart';
import '../core/form/pesan_galat.dart';
import '../core/form/tanya_buang.dart';
import '../core/form/tombol_kirim.dart';
import '../core/halaman.dart';
import '../core/kartu.dart';
import '../sesi/sesi_view_model.dart';
import 'isian_foto.dart';
import 'isian_kegiatan_view_model.dart';
import 'kabar_view_model.dart';

/// Menanyakan dulu kalau formulir kegiatan yang terbuka belum disimpan. False kalau pengguna tetap di sana.
Future<bool> tinggalkanKegiatan(BuildContext context, WidgetRef ref) async {
  if (ref.read(simpanKegiatanProvider).mengirim) return false;
  if (!ref.read(kegiatanBelumDisimpanProvider)) return true;
  final buang = await tanyaBuang(
    context,
    judul: 'Buang isian ini?',
    isi: 'Isian dan foto yang belum disimpan akan hilang.',
  );
  if (!buang || !context.mounted) return false;
  ref.read(kegiatanBelumDisimpanProvider.notifier).tandai(belum: false);
  return true;
}

/// Formulir kegiatan kelas: baru, atau mengubah yang sudah ada kalau [id] diisi.
class IsianKegiatanScreen extends ConsumerWidget {
  const IsianKegiatanScreen({this.id, this.terputus, super.key});

  final int? id;

  /// Isian dan foto dari sebelum app dimatikan Android.
  final DrafKegiatan? terputus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id;
    return PopScope(
      canPop:
          !ref.watch(kegiatanBelumDisimpanProvider) &&
          !ref.watch(simpanKegiatanProvider).mengirim,
      onPopInvokedWithResult: (sudah, _) async {
        if (sudah || !await tinggalkanKegiatan(context, ref)) return;
        if (context.mounted) context.pop();
      },
      child: Halaman(
        judul: id == null ? 'Tambah Kegiatan' : 'Ubah Kegiatan',
        bisaKembali: true,
        isi: id == null
            ? IsiDariBackend(
                nilai: ref.watch(kelasKegiatanProvider),
                muatUlang: () async {
                  final sesi = ref.read(sesiProvider).value;
                  if (sesi is StafMasuk && sesi.staf.kepalaSekolah) {
                    return ref.refresh(semuaKelasProvider.future);
                  }
                  return ref.refresh(berandaGuruProvider.future);
                },
                lainnya: (kelas) => [
                  if (kelas.isEmpty)
                    const KotakKosong(
                      'Belum ada kelas di tahun ajaran ini, jadi kegiatannya belum bisa dicatat.',
                    )
                  else
                    _Form(kelas: kelas, terputus: terputus),
                ],
              )
            : IsiDariBackend(
                nilai: ref.watch(kegiatanProvider(id)),
                muatUlang: () => ref.refresh(kegiatanProvider(id).future),
                lainnya: (kegiatan) => [
                  _Form(lama: kegiatan, terputus: terputus),
                ],
              ),
      ),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({this.kelas = const [], this.lama, this.terputus});

  final List<KelasDiampu> kelas;
  final Kegiatan? lama;
  final DrafKegiatan? terputus;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final _form = GlobalKey<FormState>();
  final _hariIni = hariIniDiSekolah();

  late final IsianKegiatan _semula =
      widget.lama?.isian ??
      (judul: '', tema: '', tanggal: _hariIni, cerita: '');
  late final IsianKegiatan _awal = widget.terputus?.isian ?? _semula;
  late final _judul = TextEditingController(text: _awal.judul);
  late final _tema = TextEditingController(text: _awal.tema);
  late final _cerita = TextEditingController(text: _awal.cerita);
  late DateTime _tanggal = _awal.tanggal;
  late int? _kelas =
      widget.terputus?.kelas ??
      (widget.kelas.length == 1 ? widget.kelas.single.id : null);

  IsianKegiatan get _isian => (
    judul: _judul.text.trim(),
    tema: _tema.text.trim(),
    tanggal: _tanggal,
    cerita: _cerita.text.trim(),
  );

  DrafKegiatan get _draf =>
      DrafKegiatan(id: widget.lama?.id, kelas: _kelas, isian: _isian);

  IsianKegiatanViewModel get _vm => ref.read(isianKegiatanProvider.notifier);

  @override
  void initState() {
    super.initState();
    if (widget.terputus case final draf?) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _vm.pulihkan(draf);
        _catat();
      });
    }
  }

  @override
  void dispose() {
    _judul.dispose();
    _tema.dispose();
    _cerita.dispose();
    super.dispose();
  }

  void _catat() {
    final (:baru, :dihapus, galat: _, terkirim: _) = ref.read(
      isianKegiatanProvider,
    );
    ref
        .read(kegiatanBelumDisimpanProvider.notifier)
        .tandai(
          belum:
              _isian != _semula ||
              (widget.kelas.length > 1 && _kelas != null) ||
              baru.isNotEmpty ||
              dihapus.isNotEmpty,
        );
  }

  void _berubah() {
    ref.read(simpanKegiatanProvider.notifier).hapusGalat();
    _catat();
  }

  Future<void> _simpan() async {
    if (!periksaForm(_form)) return;
    final papan = ScaffoldMessenger.of(context);
    final form = ref.read(simpanKegiatanProvider.notifier);
    final lama = widget.lama;
    await form.kirim(() async {
      final int id;
      if (lama == null) {
        id = await _vm.simpanBaru(_kelas!, _isian);
      } else {
        id = lama.id;
        await _vm.simpanPerubahan(lama, _isian);
      }
      await form.tandaiBerhasil();
      if (!mounted) return;
      ref.read(kegiatanBelumDisimpanProvider.notifier).tandai(belum: false);
      papan.showSnackBar(
        SnackBar(
          content: Text(
            lama == null ? 'Kegiatan tersimpan.' : 'Perubahan tersimpan.',
          ),
        ),
      );
      context.go(Rute.detailKegiatan(id));
    });
  }

  /// Penolakan untuk isian yang tidak punya tempat di formulir ditulis di atas tombolnya.
  String? _pesanUmum(KeadaanForm form) {
    final isian = form.galat?.isian ?? const {};
    final tanpaTempat = [
      for (final MapEntry(:key, :value) in isian.entries)
        if (key == 'kelas_id' && widget.kelas.length < 2) value,
    ];
    return tanpaTempat.isEmpty ? form.pesanUmum : tanpaTempat.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(isianKegiatanProvider, (_, _) => _catat());
    final huruf = Theme.of(context).textTheme;
    final form = ref.watch(simpanKegiatanProvider);
    final terkirim = ref.watch(isianKegiatanProvider).terkirim;
    final lama = widget.lama;
    final namaKelas = lama?.kelas ?? widget.kelas.first.nama;
    return KartuUtama(
      // Mengirim banyak foto bisa lama. Yang diubah selama itu tidak akan ikut terkirim.
      child: AbsorbPointer(
        absorbing: form.mengirim,
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.kelas.length > 1)
                KolomPilihan(
                  label: 'Kelas',
                  pilihan: {for (final k in widget.kelas) '${k.id}': k.nama},
                  nilai: _kelas == null ? null : '$_kelas',
                  validator: (_) => _kelas == null ? 'Pilih kelasnya.' : null,
                  galat: form.pesanIsian('kelas_id'),
                  saatDipilih: (id) {
                    setState(() => _kelas = int.parse(id!));
                    _berubah();
                  },
                )
              else
                Text(
                  'Untuk $namaKelas. Wali murid kelas ini bisa melihatnya.',
                  style: huruf.bodyLarge,
                ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _judul,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                onChanged: (_) => _berubah(),
                autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                validator: AturanIsian.wajib('Judul', maksimal: 255),
                forceErrorText: form.pesanIsian('judul'),
                decoration: const InputDecoration(
                  labelText: 'Judul',
                  helperText: 'Misalnya Menanam kacang hijau.',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _tema,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => _berubah(),
                autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                validator: AturanIsian.paling('Tema', 100),
                forceErrorText: form.pesanIsian('tema'),
                decoration: const InputDecoration(
                  labelText: 'Tema (opsional)',
                  helperText: 'Tema belajar minggu ini.',
                ),
              ),
              const SizedBox(height: 16),
              KolomTanggal(
                label: 'Tanggal',
                tahunDulu: false,
                nilai: _tanggal,
                bukaDi: _hariIni,
                palingAwal: DateTime(_hariIni.year - 1),
                palingAkhir: _hariIni,
                galat: form.pesanIsian('tanggal'),
                saatDipilih: (tanggal) {
                  setState(() => _tanggal = tanggal);
                  _berubah();
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _cerita,
                minLines: 3,
                maxLines: 8,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => _berubah(),
                autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                validator: AturanIsian.paling('Cerita', 5000),
                forceErrorText: form.pesanIsian('deskripsi'),
                decoration: const InputDecoration(
                  labelText: 'Cerita (opsional)',
                  helperText: 'Apa yang dilakukan anak-anak.',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),
              IsianFoto(
                tersimpan: lama?.foto ?? const [],
                mati: form.mengirim,
                galat: form.galat?.isian.entries
                    .where((e) => e.key.startsWith('foto'))
                    .firstOrNull
                    ?.value,
                saatTambah: ({required galeri}) {
                  ref.read(simpanKegiatanProvider.notifier).hapusGalat();
                  _vm.tambah(
                    _draf,
                    tersimpan: lama?.foto.length ?? 0,
                    galeri: galeri,
                  );
                },
              ),
              const SizedBox(height: 20),
              PesanGalat(_pesanUmum(form)),
              TombolKirim(
                label: lama == null ? 'Simpan Kegiatan' : 'Simpan Perubahan',
                labelMengirim: terkirim == null || terkirim == 1
                    ? 'Menyimpan...'
                    : 'Mengirim foto ${(terkirim * 100).floor()}%',
                keadaan: form,
                saatDitekan: _simpan,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
