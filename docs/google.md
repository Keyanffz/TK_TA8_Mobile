# Login Google untuk guru dan Kepala Sekolah

App memakai client ID web yang sudah ada, tetapi Google hanya melayani app Android yang nama paket dan sidik kuncinya terdaftar di proyek yang sama. Dikerjakan sekali oleh Key, tanpa file yang perlu diunduh.

1. Buka https://console.cloud.google.com dan pilih proyek yang dipakai login Google di web (nomor proyeknya `121745583027`), bukan proyek Firebase.
2. Buka Google Auth Platform, lalu Clients, lalu Create client.
3. Pilih Android, isi nama paket `cloud.tarbiyathulathfal8.app`, lalu sidik SHA-1 kunci rilis:

   `29:93:87:D1:58:AA:BE:BF:67:A9:A6:F1:5B:04:1B:6A:F4:B2:CD:6C`

4. Ulangi langkah 2 dan 3 untuk kunci debug laptop, supaya bisa dicoba dengan `flutter run`. Sidiknya:

   ```bash
   keytool -list -v -keystore ~/.android/debug.keystore -storepass android -alias androiddebugkey | grep SHA1
   ```

Jangan mendaftarkan sidik ini di Firebase. Pasangan nama paket dan sidik hanya boleh ada di satu proyek Google.
