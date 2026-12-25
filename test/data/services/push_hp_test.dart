import 'dart:async';

import 'package:app/data/services/push_hp.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';

class _FcmPalsu extends Fake implements FirebaseMessaging {
  final urutan = <String>[];
  final penghapusan = Completer<void>();
  Object? galat;

  @override
  Future<RemoteMessage?> getInitialMessage() async =>
      const RemoteMessage(data: {'id': 'a1', 'url': '/dashboard/tagihan/181'});

  @override
  Future<void> register({
    String? vapidKey,
    String? serviceWorkerScriptPath,
  }) async {
    if (galat case final galat?) throw galat;
    urutan.add('daftar');
  }

  @override
  Future<void> unregister() async {
    await penghapusan.future;
    urutan.add('hapus');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ketukan yang membuka app hanya diberikan sekali', () async {
    final push = PushHp(() async => _FcmPalsu());
    final diterima = <KetukanPush>[];

    for (var i = 0; i < 2; i++) {
      final langganan = push.ketukan.listen(diterima.add, onError: (_) {});
      await pumpEventQueue();
      unawaited(langganan.cancel());
    }

    expect(diterima, [(id: 'a1', url: '/dashboard/tagihan/181')]);
  });

  test('pendaftaran menunggu penghapusan wali sebelumnya selesai', () async {
    final fcm = _FcmPalsu();
    final push = PushHp(() async => fcm);

    unawaited(push.lupakan());
    final daftar = push.daftar();
    await pumpEventQueue();
    expect(fcm.urutan, isEmpty);

    fcm.penghapusan.complete();
    await daftar;
    expect(fcm.urutan, ['hapus', 'daftar']);
  });

  test(
    'Google tidak terjangkau atau Firebase tidak ada: tidak melempar',
    () async {
      final fcm = _FcmPalsu()
        ..galat = FirebaseException(plugin: 'messaging', code: 'unknown');
      await PushHp(() async => fcm).daftar();
      expect(fcm.urutan, isEmpty);

      final tanpa = PushHp(() async => null);
      await tanpa.daftar();
      expect(await tanpa.izin(), IzinPush.tidakTersedia);
      expect(await tanpa.ketukan.isEmpty, isTrue);
      await tanpa.lupakan();
    },
  );
}
