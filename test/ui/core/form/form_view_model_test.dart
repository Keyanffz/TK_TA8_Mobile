import 'package:app/data/services/galat_api.dart';
import 'package:app/ui/core/form/form_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final formProvider = NotifierProvider<FormViewModel, KeadaanForm>(
    FormViewModel.new,
  );

  test('galat tak terduga tidak membuat tombol macet', () async {
    final wadah = ProviderContainer.test();
    final form = wadah.read(formProvider.notifier);

    await expectLater(
      form.kirim(() async => throw TypeError()),
      throwsA(isA<TypeError>()),
    );

    final keadaan = wadah.read(formProvider);
    expect(keadaan.mengirim, isFalse);
    expect(keadaan.pesanUmum, const GalatApi.server().pesan);
  });

  test('ketukan kedua selama mengirim diabaikan', () async {
    final wadah = ProviderContainer.test();
    final form = wadah.read(formProvider.notifier);
    var terkirim = 0;
    Future<void> aksi() async => terkirim++;

    await Future.wait([form.kirim(aksi), form.kirim(aksi)]);

    expect(terkirim, 1);
  });
}
