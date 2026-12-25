import 'dart:async';

import 'package:app/data/services/push_hp.dart';

/// HP tiruan. [jawaban] adalah pilihan wali saat Android menanyakan izinnya.
class PushPalsu implements PushHp {
  PushPalsu({
    this.keadaan = IzinPush.nyala,
    this.jawaban = IzinPush.nyala,
    this.alamatHp = 'fid-hp',
    this.ketukanAwal,
  });

  IzinPush keadaan;
  IzinPush jawaban;

  /// Null meniru HP yang tidak bisa menghubungi Google.
  String? alamatHp;
  final KetukanPush? ketukanAwal;
  int ditanya = 0;
  int dilupakan = 0;

  final _alamat = StreamController<String>.broadcast();
  final datang = StreamController<void>.broadcast();
  final diketuk = StreamController<KetukanPush>.broadcast();

  @override
  Future<IzinPush> izin() async => keadaan;

  @override
  Future<IzinPush> mintaIzin() async {
    ditanya++;
    return keadaan = jawaban;
  }

  @override
  Stream<String> get alamat => _alamat.stream;

  @override
  Future<void> daftar() async {
    final alamat = alamatHp;
    if (alamat != null) _alamat.add(alamat);
  }

  @override
  Stream<void> get datangSaatTerbuka => datang.stream;

  @override
  Stream<KetukanPush> get ketukan async* {
    if (ketukanAwal case final awal?) yield awal;
    yield* diketuk.stream;
  }

  @override
  Future<void> lupakan() async => dilupakan++;
}
