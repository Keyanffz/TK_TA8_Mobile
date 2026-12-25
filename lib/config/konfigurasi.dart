const namaSekolah = 'TK Tarbiyatul Athfal 8';

/// Bawaannya API lokal supaya build tanpa pengaturan tidak menyentuh data production.
const alamatApi = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://localhost:8000/api/v1',
);
