# TK_TA8_Mobile

Aplikasi Android untuk wali murid dan guru TK Tarbiyatul Athfal 8. Klien dari API di repo `TK_TA8_BE`.

Butuh Flutter 3.50.4, Android SDK 36, JDK 21, dan `android/app/google-services.json` (tidak ada di git, lihat `docs/firebase.md`).

```
adb reverse tcp:8000 tcp:8000
flutter run
```

Aturan kerja ada di `AGENTS.md`, rencana di `docs/prd/aplikasi-mobile-v1.md`. Font Gabarito dan Atkinson Hyperlegible Next berlisensi SIL Open Font License, naskahnya di `assets/font/`.
