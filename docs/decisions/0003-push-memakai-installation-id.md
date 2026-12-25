# 0003. Push memakai Firebase Installation ID, bukan token FCM

- Status: accepted
- Tanggal: 2026-12-25

## Konteks

Paket `firebase_messaging` 17 menandai `getToken`, `deleteToken`, dan `onTokenRefresh` sebagai usang. Google menyarankan Firebase Installation ID (FID) dan menyebut field `token` di API pengiriman akan dihapus, tanpa tanggal. Backend yang sudah di-deploy mengirim ke field `token`.

## Keputusan

App mendaftar dengan `register()` dan mengirim FID ke `PUT /wali/perangkat`. Backend belum diubah, karena selama masa peralihan field `token` juga menerima FID.

## Alternatif yang ditolak

- Token FCM: APK yang sudah terpasang di HP wali harus diperbarui saat Google menghapusnya.
- Menunggu backend memakai field `fid` lebih dulu: menunda app tanpa manfaat.

## Konsekuensi

- Backend perlu mengganti field `token` menjadi `fid` di `PushFcmService` sebelum Google menghapusnya. Nama kolom dan field API `fcm_token` boleh tetap.
- FID tetap sama setelah wali keluar dan masuk lagi, jadi backend melepasnya dari login lama saat didaftarkan.
