# Daftar Task: KosFinder (Versi 1)

Dokumen ini memetakan seluruh pekerjaan implementasi untuk memenuhi [PRD.md](PRD.md) (`US01`–`US07` & NFR) serta [ARCHITECTURE.md](ARCHITECTURE.md) (`Screen` → `Provider` → `Repository` → `Supabase`).

---

## Fase 1: Setup Lingkungan, Package, & Skema Database
- [x] **T1.1** Tambahkan package `provider`, `supabase_flutter`, dan `flutter_dotenv` pada [pubspec.yaml](../pubspec.yaml).
- [x] **T1.2** Tambahkan `.env` ke [.gitignore](../.gitignore) dan sediakan template [.env.example](../.env.example) (`SUPABASE_URL`, `SUPABASE_ANON_KEY`).
- [x] **T1.3** Buat skema database dan kebijakan RLS `public.kos` pada [supabase/migrations/001_init.sql](../supabase/migrations/001_init.sql) (`SELECT` publik; `INSERT/UPDATE/DELETE` hanya pemilik terautentikasi).
- [x] **T1.4** Implementasikan `AppConfig` di `lib/config/app_config.dart` untuk memuat & memvalidasi variabel lingkungan secara gagal-cepat (*fail-fast*).

## Fase 2: Lapisan Model & Repository
- [x] **T2.1** Buat model `Kos` di `lib/models/kos.dart` lengkap dengan seluruh kolom tabel `public.kos` (`id`, `ownerId`, `name`, `area`, `monthlyPrice`, `facilities`, `isAvailable`, `description`, `createdAt`, `updatedAt`) dan konversi JSON.
- [x] **T2.2** Buat `KosRepository` (`lib/repositories/kos_repository.dart`) untuk query daftar publik, pencarian/filter, detail kos, daftar kos pemilik, tambah, ubah, dan hapus data kos, serta pemetaan galat jaringan/RLS ke pesan berbahasa Indonesia.
- [x] **T2.3** Buat `AuthRepository` (`lib/repositories/auth_repository.dart`) untuk register, login, logout, dan pembacaan sesi Pemilik Kos via Supabase Auth (`US04`).

## Fase 3: Lapisan State Management (`Provider`)
- [x] **T3.1** Buat `KosProvider` (`lib/providers/kos_provider.dart`) untuk state katalog publik (`US01`, `US02`), detail kos (`US03`), daftar/CRUD pemilik (`US05`–`US07`), serta penanganan status loading, kosong, dan galat luring tanpa crash.
- [x] **T3.2** Buat `AuthProvider` (`lib/providers/auth_provider.dart`) untuk mengelola sesi login/daftar/logout dan pesan galat autentikasi Pemilik Kos (`US04`).

## Fase 4: Layar Pencari Kos (Akses Publik Tanpa Login)
- [x] **T4.1** Buat `KosListScreen` (`lib/screens/kos_list_screen.dart`) sebagai beranda publik:
  - Menampilkan daftar kos tanpa login (`US01-AC1`).
  - Menangani daftar kosong (`"Belum ada kos tersedia"`, `US01-AC2`) dan gagal koneksi + tombol `"Coba Lagi"` (`US01-AC3`).
  - Pencarian nama/area, filter harga maksimal & fasilitas utama (`≤ 2` ketukan, `US02-AC1`), serta status hasil kosong + tombol `"Reset Filter"` (`US02-AC2`).
  - Akses navigasi ke `KosDetailScreen`, `AuthScreen`/`OwnerKosListScreen`, dan `AboutScreen`.
- [x] **T4.2** Buat `KosDetailScreen` (`lib/screens/kos_detail_screen.dart`) untuk menampilkan rincian kos (`name`, `monthlyPrice`, `area`, `facilities`, `isAvailable`, `description`) serta penanganan gagal muat + tombol `"Coba Lagi"` (`US03-AC1`, `US03-AC2`).
- [x] **T4.3** Buat `AboutScreen` (`lib/screens/about_screen.dart`) yang menampilkan identitas `2455011013 - Marvello Adwitya Nyahu`.

## Fase 5: Layar Pemilik Kos (Autentikasi & CRUD)
- [x] **T5.1** Buat `AuthScreen` (`lib/screens/auth_screen.dart`) untuk form login & daftar akun Pemilik Kos dengan validasi dasar dan pesan galat berbahasa Indonesia (`US04-AC1`, `US04-AC2`).
- [x] **T5.2** Buat `OwnerKosListScreen` (`lib/screens/owner_kos_list_screen.dart`) untuk menampilkan kos milik sendiri, tombol tambah, ubah, konfirmasi hapus (`US07-AC1`, `US07-AC2`), dan logout.
- [x] **T5.3** Buat `KosFormScreen` (`lib/screens/kos_form_screen.dart`) untuk tambah/ubah data kos milik sendiri dengan validasi kolom wajib dan menjaga isian tetap utuh saat simpan gagal (`US05-AC1`, `US05-AC2`, `US06-AC1`, `US06-AC2`).

## Fase 6: Integrasi Entrypoint & Pengujian Otomatis
- [x] **T6.1** Hubungkan `AppConfig`, `Supabase.initialize`, dan `MultiProvider` pada `lib/main.dart`.
- [x] **T6.2** Tambahkan unit test & widget test di `test/` yang mencakup validasi `AppConfig`, serialisasi `Kos`, state `KosProvider`/`AuthProvider` (termasuk skenario luring), serta alur layar utama `US01`–`US07`.
- [x] **T6.3** Jalankan `flutter analyze` (0 isu) dan `flutter test` (seluruh test lulus).

## Fase 7: Konfigurasi Supabase Nyata & Rilis APK (Aksi Pengguna)
- [ ] **T7.1** Salin `.env.example` menjadi `.env`, isi `SUPABASE_URL` & `SUPABASE_ANON_KEY`, lalu jalankan migrasi [001_init.sql](../supabase/migrations/001_init.sql) di proyek Supabase.
- [ ] **T7.2** Uji langsung di perangkat Android (termasuk verifikasi RLS lintas akun & skenario luring).
- [ ] **T7.3** Bangun APK rilis (`flutter build apk --release`) dan unggah ke GitHub Releases.
