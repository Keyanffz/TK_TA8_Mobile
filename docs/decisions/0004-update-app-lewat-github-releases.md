# 0004. Update app dari GitHub Releases, dipasang dari dalam app

- Status: accepted
- Tanggal: 2026-12-28

## Konteks

App belum ada di Play Store, jadi tidak ada yang memberi tahu wali kalau versi baru keluar. Key ingin nomor versi dan tombol update di dalam app, tanpa wali memasang ulang.

## Keputusan

- APK dan `versi.json` diterbitkan di GitHub Releases repo ini. App dan web membukanya lewat `/aplikasi/tk-ta8.apk` dan `/aplikasi/versi.json` di situs sekolah, yang mengalihkan ke rilis terbaru.
- App mengunduh APK sendiri lalu membuka layar pembaruan Android. Ini butuh izin `REQUEST_INSTALL_PACKAGES` (disetujui Key 2026-12-28).
- Sebelum layar itu dibuka, `MainActivity.kt` memeriksa nama paket dan tanda tangan APK. Android sendiri hanya membandingkan tanda tangan kalau nama paketnya sama, jadi APK bernama paket lain akan ditawarkan sebagai aplikasi baru.

## Alternatif yang ditolak

- Alamat GitHub langsung di app: tidak bisa dipindah tanpa memperbarui semua HP.
- API GitHub untuk nomor versi: dibatasi 60 permintaan per jam per IP, dan satu IP operator seluler dipakai banyak orang.
- APK di repo web atau di VPS: menambah 36 MB per versi ke git, atau butuh konfigurasi Nginx.
- Membuka browser untuk mengunduh: tanpa izin baru, tetapi wali harus mencari dan membuka file unduhannya sendiri.

## Konsekuensi

- Update pertama di tiap HP meminta wali mengizinkan TK TA 8 memasang aplikasi, sekali saja.
- Play Store melarang app memperbarui dirinya sendiri. Kalau pindah ke sana, buang izin itu dan tombolnya.
- Akun GitHub Key ikut menjaga keamanan app, jadi verifikasi dua langkahnya harus menyala.
- Unduhan berhenti kalau Android mematikan app di latar belakang, lalu wali menekan Update Aplikasi lagi.
