const namaSekolah = 'TK Tarbiyatul Athfal 8';

/// Bawaannya API lokal supaya build tanpa pengaturan tidak menyentuh data production.
const alamatApi = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://localhost:8000/api/v1',
);

/// Tempat nomor versi dan APK terbaru. Halamannya tidak pernah dibuka dari app.
const alamatWeb = String.fromEnvironment(
  'WEB_URL',
  defaultValue: 'http://localhost:3000',
);

/// Client ID web untuk login Google, sama dengan yang dipakai web dan `GOOGLE_CLIENT_ID` di backend. Bukan rahasia.
const idKlienGoogle = String.fromEnvironment(
  'GOOGLE_CLIENT_ID',
  defaultValue: '121745583027-nqbhn4vjpqd4b2bff9tcj2oql3hjigus.apps.googleusercontent.com',
);
