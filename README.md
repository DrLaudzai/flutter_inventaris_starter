# Inventaris Flutter Starter

Client Flutter untuk sistem Inventaris & Peminjaman berbasis Laravel.

## Konfigurasi API
- Default `API_BASE_URL` di `lib/core/api_client.dart` adalah `http://10.0.2.2:8000/api` (Android emulator).
- Ubah saat build:
  ```bash
  flutter run --dart-define=API_BASE_URL=https://domainmu.com/api
  ```

## Paket yang digunakan
- http, flutter_riverpod, shared_preferences
- mobile_scanner (scan QR), qr_flutter (render QR bila dibutuhkan)

## Rute Utama
- `/login` → Login
- `/dashboard` → Dashboard
- `/items` → Daftar Barang
- `/item-detail` → Detail Barang (navigate via arguments)
- `/qr-scan` → Scan QR
- `/loan-form` → Buat peminjaman

## Kontrak Endpoint Laravel (disarankan)
- `POST /api/login` → { token, user: {id, name, email} }
- `GET /api/items` → [ { id, kode, name, description, status, last_borrowed_at, borrower_name } ]
- `GET /api/items/by-kode/{kode}` → { id, kode, name, description, status, last_borrowed_at, borrower_name }
- `POST /api/loans` → body { item_id, borrower } → { id, item_id, borrower, status, borrowed_at, returned_at }

> Sesuaikan dengan API kamu. Bila field berbeda, map-kan di `models/`.

## Menjalankan
```
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api
```
