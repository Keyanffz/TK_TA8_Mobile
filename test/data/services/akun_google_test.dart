import 'package:app/data/services/akun_google.dart';
import 'package:app/data/services/galat_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';

void main() {
  test('ID token diteruskan apa adanya', () async {
    expect(await AkunGoogle(() async => 'token').pilih(), 'token');
  });

  for (final (kode, pesan) in [
    (GoogleSignInExceptionCode.canceled, 'Anda belum masuk.'),
    (
      GoogleSignInExceptionCode.clientConfigurationError,
      'belum dapat digunakan',
    ),
    (GoogleSignInExceptionCode.unknownError, 'Pengaturan HP'),
    (GoogleSignInExceptionCode.interrupted, 'Pengaturan HP'),
  ]) {
    test('${kode.name} menjadi GalatApi dengan langkahnya', () {
      expect(
        AkunGoogle(() => throw GoogleSignInException(code: kode)).pilih(),
        throwsA(
          isA<GalatApi>().having((g) => g.pesan, 'pesan', contains(pesan)),
        ),
      );
    });
  }

  test('tanpa ID token dianggap tidak bisa', () {
    expect(AkunGoogle(() async => null).pilih(), throwsA(isA<GalatApi>()));
  });
}
