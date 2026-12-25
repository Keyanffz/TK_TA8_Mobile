# 0001. Model API ditulis tangan

- Status: accepted
- Tanggal: 2026-12-25

## Konteks
Web membuat tipe dari `api.json`. Cara yang sama dicoba untuk Dart dengan `swagger_parser` 2.5.0, dibatasi ke 20 alamat yang dipakai wali.

## Keputusan
Model ditulis tangan di `lib/domain/models/`, hanya field yang dipakai app, dengan `fromJson` biasa tanpa code generation.

## Alternatif yang ditolak
`swagger_parser`: menghasilkan 191 file (13.562 baris). 78 di antaranya pembungkus `{ success, message, data, meta }` per endpoint, balasan `/dashboard` menjadi gabungan tiga role yang harus ditebak dari bentuknya, dan request khusus staf ikut terbuat. Generator juga berhenti sebelum tiga skema `semester` di `api.json` diperbaiki (tipe `integer`, tetapi pilihannya ditulis sebagai teks "1" dan "2").

## Konsekuensi
- Perubahan kontrak di BE tidak ketahuan otomatis. Tiap model diuji dengan contoh JSON dari balasan BE lokal, dan perubahan A7 harus dicek ke app ini.
- Nilai enum baru dari backend tidak boleh membuat app gagal: setiap enum punya nilai cadangan.
