import 'package:app/data/services/penyimpanan.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Keystore yang rusak dianggap kosong dan tidak menghentikan app',
    () async {
      const kanal = MethodChannel(
        'plugins.it_nomads.com/flutter_secure_storage',
      );
      var dipanggil = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(kanal, (_) async {
            dipanggil++;
            throw PlatformException(code: 'KeyStoreException');
          });
      const penyimpanan = Penyimpanan(FlutterSecureStorage());

      expect(await penyimpanan.baca(KunciSimpan.token), isNull);
      await penyimpanan.tulis(KunciSimpan.token, 'rahasia');
      await penyimpanan.kosongkan();
      expect(dipanggil, 3);
    },
  );
}
