import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/pengguna.dart';
import '../services/klien_api.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(klienApiProvider)),
);

class AuthRepository {
  const AuthRepository(this._klien);

  final KlienApi _klien;

  Future<({String token, Pengguna pengguna})> masuk({
    required String nis,
    required String password,
  }) => _klien.post(
    '/auth/wali/login',
    (data) => (
      token: (data as Map<String, dynamic>)['token'] as String,
      pengguna: _pengguna(data['user']),
    ),
    isi: {'username': nis, 'password': password, 'perangkat': 'mobile'},
  );

  Future<Pengguna> saya() => _klien.get('/auth/me', _pengguna);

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

  static Pengguna _pengguna(dynamic data) =>
      Pengguna.fromJson(data as Map<String, dynamic>);
}
