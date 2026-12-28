import 'package:app/data/services/akun_google.dart';
import 'package:app/data/services/galat_api.dart';
import 'package:app/data/services/kamera_hp.dart';
import 'package:app/data/services/klien_api.dart';
import 'package:app/data/services/lokasi_hp.dart';
import 'package:app/data/services/pembuka_berkas.dart';
import 'package:app/data/services/pembuka_tautan.dart';
import 'package:app/data/services/penyimpanan.dart';
import 'package:app/data/services/push_hp.dart';
import 'package:app/domain/models/versi_app.dart';
import 'package:app/main.dart';
import 'package:app/ui/akun/versi_view_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'adaptor_palsu.dart';
import 'hp_palsu.dart';
import 'pembuka_palsu.dart';
import 'penyimpanan_palsu.dart';
import 'push_palsu.dart';

/// Aplikasi utuh dengan jaringan dan penyimpanan palsu, memakai aturan coba ulang yang asli.
Widget aplikasiUji(
  AdaptorPalsu adaptor,
  PenyimpananPalsu simpanan, {
  PembukaBerkas? pembuka,
  PembukaTautan tautan = const PembukaTautan(),
  PushPalsu? push,
  Future<String?> Function()? google,
  LokasiPalsu? lokasi,
  KameraPalsu? kamera,
}) => ProviderScope(
  retry: jedaCobaUlang,
  overrides: [
    klienApiProvider.overrideWithValue(
      KlienApi(
        Dio(BaseOptions(baseUrl: 'http://uji'))..httpClientAdapter = adaptor,
      ),
    ),
    penyimpananProvider.overrideWithValue(simpanan),
    pembukaBerkasProvider.overrideWithValue(pembuka ?? PembukaPalsu()),
    pembukaTautanProvider.overrideWithValue(tautan),
    akunGoogleProvider.overrideWithValue(
      AkunGoogle(google ?? () async => 'id-token-google'),
    ),
    lokasiHpProvider.overrideWithValue(lokasi ?? LokasiPalsu()),
    kameraHpProvider.overrideWithValue(kamera ?? KameraPalsu()),
    versiTerpasangProvider.overrideWithValue(
      const VersiApp(nama: '1.0.0', kode: 1),
    ),
    pushHpProvider.overrideWithValue(
      push ?? PushPalsu(keadaan: IzinPush.tidakTersedia),
    ),
  ],
  child: const AplikasiTk(),
);
