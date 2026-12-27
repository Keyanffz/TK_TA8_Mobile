import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/pengguna.dart';
import '../services/klien_api.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(klienApiProvider)),
);

class AuthRepository {
  const AuthRepository(this._klien);

  final KlienApi _klien;

  /// Satu isian untuk semua orang: yang berisi @ email Kepala Sekolah, selain itu NIS anak.
  Future<({String token, Akun akun})> masuk({
    required String nama,
    required String password,
  }) {
    final email = nama.contains('@');
    return _klien.post(
      email ? '/auth/staff/login' : '/auth/wali/login',
      _hasilMasuk,
      isi: {
        email ? 'email' : 'username': nama,
        'password': password,
        'perangkat': 'mobile',
      },
    );
  }

  /// Untuk guru dan Kepala Sekolah. Wali tidak punya akun Google di backend.
  Future<({String token, Akun akun})> masukGoogle(String idToken) =>
      _klien.post(
        '/auth/staff/google',
        _hasilMasuk,
        isi: {'credential': idToken, 'perangkat': 'mobile'},
      );

  Future<Akun> saya() => _klien.get('/auth/me', _akun);

  Future<void> gantiPassword({
    required String lama,
    required String baru,
    required String ulangi,
  }) => _klien.put(
    '/auth/password',
    (_) {},
    isi: {
      'current_password': lama,
      'password': baru,
      'password_confirmation': ulangi,
    },
  );

  Future<Pengguna> simpanProfil({
    required String nama,
    required String noHp,
    required String alamat,
    required String pekerjaan,
    required String? nik,
  }) => _klien.put(
    '/wali/profil',
    _pengguna,
    isi: {
      'nama': nama,
      'no_hp': noHp,
      'alamat': alamat,
      'pekerjaan': pekerjaan,
      'nik': nik,
    },
  );

  Future<void> keluar() => _klien.post('/auth/logout', (_) {});

  static ({String token, Akun akun}) _hasilMasuk(dynamic data) => (
    token: (data as Map<String, dynamic>)['token'] as String,
    akun: _akun(data['user']),
  );

  static Akun _akun(dynamic data) =>
      Akun.fromJson(data as Map<String, dynamic>);

  static Pengguna _pengguna(dynamic data) =>
      Pengguna.fromJson(data as Map<String, dynamic>);
}
