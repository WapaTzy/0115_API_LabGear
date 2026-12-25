# 0115_API_LabGear — REST API Backend LabGear (Lab Informatika UMY)

Repository REST API & Skema Database Proyek Akhir **Pengembangan Aplikasi Mobile (PAM) 2026**.  
Repository Aplikasi Mobile: [WapaTzy/0115_LabGear](https://github.com/WapaTzy/0115_LabGear.git)

---

## 1. Identitas Mahasiswa & Proyek
- **Nama Mahasiswa:** `<Nama Lengkap Mahasiswa>`
- **NIM:** `20240140115`
- **Program Studi:** Teknologi Informasi — Universitas Muhammadiyah Yogyakarta (UMY)

---

## 2. Deskripsi & Arsitektur Backend

Backend **LabGear** dibangun menggunakan **Node.js + Express.js** dengan database **MySQL** untuk melayani seluruh transaksi data aplikasi Android LabGear pada **Laboratorium Teknik Informatika / Teknologi Informasi UMY** (Gedung Siti Walidah Lt. 2–3).

### Teknologi & Library
- **Runtime & Web Framework:** Node.js, Express.js (`cors`, `dotenv`)
- **Database:** MySQL (`mysql2/promise` dengan `dateStrings: true` dan transaksi stok atomik)
- **Keamanan & Autentikasi:** `jsonwebtoken` (Access Token `15m` & Refresh Token `7d`) + `bcryptjs`
- **Upload File:** `multer` (`multipart/form-data`, maks. 5 MB `.jpg/.png`) untuk bukti foto pengembalian barang

### Struktur 4 Entitas Database (`database/labgear_schema.sql`)
1. `users` — Akun Mahasiswa UMY (NIM, Email UMY, Fakultas, Prodi) & Laboran Pegawai Kampus (NIP/ID Pegawai)
2. `categories` — 6 Kelompok Lab Informatika UMY di Gedung Siti Walidah Lt. 2–3
3. `equipments` — Daftar peralatan praktikum TI UMY beserta kolom dinamis `specifications_json`
4. `loans` — Tiket peminjaman (`MENUNGGU_PERSETUJUAN` → `DIPINJAM` → `MENUNGGU_VERIFIKASI` → `SELESAI` / `DITOLAK`)

---

## 3. Daftar Endpoint REST API Utama

| Modul | Method & Endpoint | Fungsi |
|---|---|---|
| **Health** | `GET /api/health` | Cek status kesiapan server API |
| **Auth** | `POST /api/auth/register` | Registrasi Mahasiswa UMY (wajib Fakultas & Prodi) atau Laboran Pegawai |
| **Auth** | `POST /api/auth/login` | Login menggunakan Email atau NIM/NIP, mengembalikan JWT |
| **Auth** | `POST /api/auth/refresh` & `/logout` | Perbarui Access Token dan hapus Refresh Token sesi |
| **Users** | `GET/PUT /api/users/me` | Lihat & ubah profil pengguna yang sedang login |
| **Users** | `GET/POST/PUT/DELETE /api/users` | Manajemen akun pengguna oleh Laboran (CRUDS) |
| **Categories** | `GET/POST/PUT/DELETE /api/categories` | Manajemen kategori & lokasi gedung lab TI UMY (CRUDS) |
| **Equipments** | `GET/POST/PUT/DELETE /api/equipments` | Manajemen alat lab dengan pencarian, filter, dan JSON specs (CRUDS) |
| **Loans** | `GET/POST/PUT/DELETE /api/loans` | Pengajuan, pencarian, edit, dan pembatalan tiket peminjaman |
| **Loans** | `POST /api/loans/:id/return-proof` | Unggah foto bukti kondisi alat saat pengembalian oleh Mahasiswa |
| **Loans** | `PATCH /api/loans/:id/status` | Validasi serah terima & penyelesaian tiket (wajib foto bukti, stok atomik) |

---

## 4. Progress Mingguan (Weekly Progress)

Berikut adalah linimasa pengembangan REST API **0115_API_LabGear** dari Pertemuan 9 hingga Pertemuan 16 berdasarkan riwayat git commit:

### 📅 Pertemuan 9–11 (25 Desember 2026) — Setup Lingkungan, Skema Database & Koneksi MySQL
- **Inisialisasi & Skema Database:** Menyiapkan `.gitignore`, `package.json`, `.env.example`, serta file `database/labgear_schema.sql` berisi 4 tabel berelasi (`users`, `categories`, `equipments`, `loans`) dan konfigurasi pool `mysql2` pada `src/db.js` dengan `dateStrings: true`.

### 📅 Pertemuan 12–13 (26 Desember 2026) — Autentikasi JWT & Manajemen Pengguna
- **Keamanan & Akses Berbasis Peran:** Membangun middleware `authenticateToken` dan `requireRole` (`src/middleware/auth.js`), endpoint `register`, `login`, `refresh`, dan `logout` (`src/routes/auth.js`), serta endpoint CRUDS pengguna (`src/routes/users.js`) yang membedakan data Mahasiswa UMY (Fakultas & Prodi) dan Laboran (Pegawai Kampus) dengan konversi tipe boolean `is_active`.

### 📅 Pertemuan 14 (27 Desember 2026) — Katalog Lab Informatika UMY & Kategori
- **Inventaris Laboratorium TI UMY:** Mengimplementasikan endpoint CRUDS kategori laboratorium (`src/routes/categories.js`) lengkap dengan proteksi foreign key, serta endpoint peralatan (`src/routes/equipments.js`) yang mendukung pencarian, filter kategori/ketersediaan stok, dan penyimpanan `specifications_json` dinamis.

### 📅 Pertemuan 15–16 (28 Desember 2026) — Transaksi Peminjaman, Bukti Foto & Seed Data UMY
- **Transaksi Stok Atomik & Seed Data:** Mengimplementasikan endpoint peminjaman (`src/routes/loans.js`) dengan upload foto bukti pengembalian via `multer`, kewajiban status `MENUNGGU_VERIFIKASI` sebelum tiket diselesaikan menjadi `SELESAI` oleh Laboran, transaksi SQL `FOR UPDATE` untuk menjaga konsistensi stok, serta `src/seed.js` berisi 6 lab TI dan 12 peralatan praktikum Informatika UMY.

*(Catatan: Tambahkan short hash commit dari `git log --oneline` di belakang judul tiap poin jika diperlukan untuk pelaporan akhir).*

---

## 5. Cara Menjalankan di VS Code
1. Import file `database/labgear_schema.sql` ke MySQL (XAMPP / Laragon / MySQL Workbench).
2. Buka folder `backend/` di **VS Code**, lalu jalankan di terminal:
   ```powershell
   copy .env.example .env
   npm install
   npm run seed
   npm start
   ```
3. Server berjalan di `http://localhost:3000` (uji melalui `http://localhost:3000/api/health`).
