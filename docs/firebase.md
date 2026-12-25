# Menyiapkan Firebase untuk notifikasi ke HP

Dikerjakan sekali oleh pemilik proyek, dengan akun Google yang akan terus dipakai sekolah. Dicocokkan ke dokumentasi Firebase pada 2026-12-25.

## 1. Buat proyek

1. Buka https://console.firebase.google.com, lalu buat proyek baru. Namanya bebas, misalnya `TK TA8`.
2. Google Analytics tidak dipakai app ini, jadi lewati atau matikan kalau ditawarkan.
3. Biarkan di paket gratis (Spark). Jangan menghubungkan akun penagihan, karena itu otomatis mengubah proyek ke paket berbayar. Cloud Messaging gratis di kedua paket.

## 2. Daftarkan app Android

1. Di halaman proyek, klik ikon Android atau **Add app**.
2. Isi **Android package name** dengan `cloud.tarbiyathulathfal8.app`. Huruf besar dan kecilnya berpengaruh, dan nama ini tidak bisa diganti setelah didaftarkan.
3. Klik **Register app**, lalu **Download google-services.json**.
4. Simpan berkasnya di `android/app/google-services.json` di repo ini. Sudah dikecualikan dari git: repo ini publik, dan Google tidak menyarankan berkas itu masuk repo terbuka.
5. Langkah **Add Firebase SDK** dilewati: klik **Next**, lalu **Continue to console**. SDK-nya sudah dipasang lewat paket Flutter.

## 3. Buat kunci untuk backend

1. Buka **Settings**, tab **Service accounts**.
2. Klik **Generate New Private Key**, lalu **Generate Key**.
3. Simpan berkas JSON-nya di laptop di luar semua repo, misalnya `~/kunci/firebase-tk.json`.

Berkas kedua ini rahasia. Siapa pun yang memegangnya bisa mengirim notifikasi ke semua HP wali. Jangan dikirim lewat chat, jangan masuk repo, dan jangan ditempel di catatan.

Cara memasangnya di server ada di `docs/docker.md` repo `TK_TA8_BE`, bagian "Menyalakan push aplikasi mobile".
