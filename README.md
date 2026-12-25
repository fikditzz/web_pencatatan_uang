# Web Pencatatan Uang Harian

Buku kas pribadi berbasis web untuk mencatat pemasukan dan pengeluaran harian. Proyek ini dibuat untuk **Weekly Class GDGoC UNM 2026/2027** sesuai PRD **Web Pencatatan Uang Harian v1.2**.

- **Frontend:** HTML semantik, CSS murni (Mobile First, variabel tema), JavaScript murni (`fetch`, SVG, `<dialog>`, `textContent`) — tanpa framework atau library eksternal.
- **Backend:** PHP murni + PDO MySQL (prepared statements, sesi aman, `password_hash`/`password_verify`).
- **Database:** MySQL/MariaDB `utf8mb4`, database `db_pencatatan_uang`.

---

## 1. Fitur

| Kode | Fitur | Ringkasan |
| --- | --- | --- |
| F-01 | Ringkasan keuangan | Total pemasukan, total pengeluaran, dan sisa saldo (boleh negatif) selalu dihitung dari seluruh transaksi akun, tidak terpengaruh filter. |
| F-02 | Tambah transaksi | Form keterangan, nominal, jenis, kategori, tanggal. |
| F-03 | Riwayat transaksi | Urut `tanggal DESC, id DESC`; tabel di layar ≥768px, kartu di ponsel. |
| F-04 | Ubah transaksi | Tombol Edit mengisi form dan mengaktifkan mode edit; terdapat tombol Batal Edit. |
| F-05 | Hapus transaksi | Konfirmasi lewat `<dialog>` native (Batal / Ya, Hapus). |
| F-06 | Banner umpan balik | Menampilkan pesan sukses/gagal dari field `message` respons JSON, termasuk kegagalan jaringan. |
| F-07 | Autentikasi & sesi | Registrasi, login (`session_regenerate_id`), logout; cookie `HttpOnly` + `SameSite=Lax`; seluruh kueri transaksi memakai `$_SESSION['user_id']`. |
| F-08 | Kategori global | Makan, Transportasi, Uang Saku, Kuliah, Lainnya. |
| F-09 | Filter & pencarian server | Filter jenis, kategori, rentang tanggal, dan kata kunci `q` (wildcard `%` dan `_` di-escape); pencarian memakai debounce 300 ms. |
| F-10 | Grafik batang | Perbandingan total pemasukan vs pengeluaran dari objek `ringkasan`, digambar dengan SVG murni. |
| F-11 | Dialog hapus & toast | Toast di area `aria-live="polite"` (pojok kanan bawah) melengkapi banner. |
| F-12 | Tema terang/gelap | Atribut `data-theme`, preferensi disimpan ke `users.tema` lewat `POST tema.php` dan dimuat dari `GET sesi.php` (bukan `localStorage`). |

---

## 2. Struktur Folder

```text
web_pencatatan_uang/
├── index.html                  # Aplikasi utama (butuh login)
├── login.html                  # Halaman masuk & daftar
├── README.md
├── database/
│   └── pencatatan_uang.sql     # Skema utf8mb4 + seed kategori, akun demo, 5 transaksi
├── assets/
│   ├── css/style.css           # CSS murni Mobile First + variabel tema
│   ├── js/app.js               # Logika index.html (CRUD, filter, grafik, dialog, toast, tema)
│   ├── js/auth.js              # Logika login.html (masuk, daftar, redirect sesi)
│   └── images/favicon.svg      # Ikon situs lokal
└── backend/
    ├── config/koneksi.php      # Koneksi PDO utf8mb4
    ├── config/helper.php       # Sesi aman, header JSON, validasi, penanganan error
    └── api/
        ├── sesi.php            # GET  cek sesi aktif
        ├── kategori.php        # GET  daftar kategori global
        ├── read.php            # GET  riwayat terfilter + ringkasan
        ├── register.php        # POST registrasi akun
        ├── login.php           # POST login
        ├── logout.php          # POST logout
        ├── create.php          # POST tambah transaksi
        ├── update.php          # POST ubah transaksi
        ├── delete.php          # POST hapus transaksi
        └── tema.php            # POST simpan preferensi tema
```

---

## 3. Cara Menjalankan Lokal

Aplikasi **hanya** diakses lewat `http://localhost/web_pencatatan_uang/` (satu origin dengan backend, sehingga tidak perlu CORS dan Live Server tidak dipakai).

### Prasyarat
- PHP 8.x dengan ekstensi `pdo_mysql`, `mbstring`, `openssl` (Laragon, XAMPP, atau PHP CLI).
- MySQL / MariaDB berjalan di `127.0.0.1:3306`.

### Langkah
1. Salin folder proyek ke document root web server dengan nama `web_pencatatan_uang`:
   - Laragon: `C:\laragon\www\web_pencatatan_uang`
   - XAMPP: `C:\xampp\htdocs\web_pencatatan_uang`
2. Nyalakan Apache/Nginx dan MySQL (Laragon/XAMPP).
3. Impor database (file SQL dapat diimpor ulang kapan saja):

   ```powershell
   # Laragon (fallback XAMPP: C:\xampp\mysql\bin\mysql.exe)
   C:\laragon\bin\mysql\mysql-*\bin\mysql.exe -u root -e "source D:/GDGoC/Backend/web_pencatatan_uang/database/pencatatan_uang.sql"
   ```

   Atau lewat phpMyAdmin: buat/impor file `database/pencatatan_uang.sql`.
4. Sesuaikan kredensial di `backend/config/koneksi.php` bila perlu (default: host `127.0.0.1`, database `db_pencatatan_uang`, user `root`, kata sandi kosong).
5. Buka `http://localhost/web_pencatatan_uang/login.html` lalu masuk, atau langsung `http://localhost/web_pencatatan_uang/`.

### Akun Demo (khusus pengujian lokal)
| Email | Kata sandi |
| --- | --- |
| `demo@example.com` | `PasswordDemo123` |

Kata sandi polos di atas hanya untuk pengujian lokal; di database tersimpan sebagai hash bcrypt hasil `password_hash()`. Database juga berisi 5 transaksi contoh milik akun demo: pemasukan Rp750.000, pengeluaran Rp163.000, sisa saldo Rp587.000.

---

## 4. Skema Database Singkat

Database `db_pencatatan_uang` (`utf8mb4`, `utf8mb4_unicode_ci`), engine InnoDB:

- **users**: `id`, `nama` (100), `email` (150, UNIQUE), `password_hash` (255), `tema` ENUM('terang','gelap') default `terang`, `created_at`.
- **kategori**: `id`, `nama` (50, UNIQUE). Seed: Makan, Transportasi, Uang Saku, Kuliah, Lainnya.
- **transaksi**: `id`, `user_id` (FK users, cascade), `kategori_id` (FK kategori, restrict), `keterangan` (255), `nominal` BIGINT UNSIGNED, `jenis` ENUM('pemasukan','pengeluaran'), `tanggal` DATE, `created_at`, `updated_at`; indeks `(user_id, tanggal)`.

---

## 5. Kontrak API JSON

Aturan umum:
- Semua respons bertipe `application/json; charset=UTF-8`, memakai `display_errors=0`, tanpa tag penutup `?>`.
- Endpoint tulis hanya menerima `POST` dengan `Content-Type: application/json` dan body JSON dibaca lewat `php://input`. Opsi `PUT`/`DELETE` tidak didukung.
- Kode status: `400` input/Content-Type tidak valid, `401` belum login/kredensial salah, `404` data tidak ditemukan atau milik akun lain, `405` metode salah (disertai header `Allow`), `409` email sudah terdaftar, `500` kesalahan internal (pesan generik, detail dicatat ke `error_log`).
- Semua kueri memakai prepared statement dan `user_id` selalu diambil dari `$_SESSION['user_id']`.
- Angka pada respons berupa integer murni; format Rupiah dilakukan di JavaScript dengan `Intl.NumberFormat('id-ID')`.

| Endpoint | Metode | Akses | Parameter / Body | Sukses | Galat |
| --- | --- | --- | --- | --- | --- |
| `backend/api/sesi.php` | GET | Wajib login | — | `200 { status, data: { nama, tema } }` | 401, 405, 500 |
| `backend/api/kategori.php` | GET | Wajib login | — | `200 { status, data: [{ id, nama }] }` urut id ASC | 401, 405, 500 |
| `backend/api/read.php` | GET | Wajib login | Query opsional: `jenis`, `kategori_id`, `tanggal_awal`, `tanggal_akhir`, `q` | `200 { status, ringkasan, data }` | 400, 401, 405, 500 |
| `backend/api/register.php` | POST | Publik | `{ nama, email, password }` | `201 { status, message }` | 400, 405, 409, 500 |
| `backend/api/login.php` | POST | Publik | `{ email, password }` | `200 { status, message, data: { nama, tema } }` | 400, 401, 405, 500 |
| `backend/api/logout.php` | POST | Wajib login | `{}` | `200 { status, message }` | 400, 401, 405, 500 |
| `backend/api/create.php` | POST | Wajib login | `{ keterangan, nominal, jenis, tanggal, kategori_id }` | `201 { status, message, data: { id } }` | 400, 401, 404, 405, 500 |
| `backend/api/update.php` | POST | Wajib login | `{ id, keterangan, nominal, jenis, tanggal, kategori_id }` | `200 { status, message }` | 400, 401, 404, 405, 500 |
| `backend/api/delete.php` | POST | Wajib login | `{ id }` | `200 { status, message }` | 400, 401, 404, 405, 500 |
| `backend/api/tema.php` | POST | Wajib login | `{ tema: "terang" \| "gelap" }` | `200 { status, message, data: { tema } }` | 400, 401, 405, 500 |

### Contoh `read.php`

```http
GET /web_pencatatan_uang/backend/api/read.php?jenis=pengeluaran&kategori_id=1&q=nasi
```

```json
{
  "status": "success",
  "ringkasan": { "total_pemasukan": 750000, "total_pengeluaran": 163000, "sisa_saldo": 587000 },
  "data": [
    {
      "id": 12,
      "keterangan": "Nasi goreng",
      "nominal": 20000,
      "jenis": "pengeluaran",
      "tanggal": "2026-12-24",
      "kategori_id": 1,
      "kategori_nama": "Makan"
    }
  ]
}
```

Catatan `read.php`:
- Urutan `ORDER BY t.tanggal DESC, t.id DESC`.
- `ringkasan` selalu dihitung dari seluruh transaksi milik pengguna (tidak terpengaruh filter) memakai dua kueri `SUM` terpisah dengan `COALESCE(SUM(nominal), 0)`, lalu `sisa_saldo = total_pemasukan - total_pengeluaran` di PHP sehingga saldo negatif aman.
- `q` mencari pada `keterangan` dengan `LIKE` yang meng-escape `%` dan `_` (memakai `ESCAPE '|'`).
- `tanggal_awal` tidak boleh setelah `tanggal_akhir` (400).

### Pesan penting
- Login gagal (email tidak ada maupun sandi salah): `401` dengan pesan identik **"Email atau kata sandi salah."**
- Email sudah terdaftar saat registrasi: `409` **"Email sudah terdaftar. Silakan gunakan email lain."**
- Login sukses: **"Login berhasil."**; logout: **"Logout berhasil."**; registrasi: **"Registrasi berhasil. Silakan masuk."**

---

## 6. Catatan Keamanan

- Kata sandi di-hash dengan `password_hash()` dan diverifikasi dengan `password_verify()`; hash dummy dipakai saat email tidak ditemukan agar waktu respons kurang lebih setara.
- Sesi memakai cookie `HttpOnly` dan `SameSite=Lax` (nama cookie `PENCATATAN_UANG_SESI`, path `/`), `session_regenerate_id(true)` saat login, dan sesi dihancurkan saat logout.
- Seluruh input backend divalidasi (panjang teks, format email, rentang integer, format tanggal `YYYY-MM-DD`, daftar `jenis` dan `tema`).
- Semua data pengguna dirender dengan `textContent` di frontend (bukan `innerHTML`) untuk mencegah XSS.
- Wildcard `%` dan `_` pada pencarian di-escape sehingga tidak dapat dipakai untuk memperluas hasil di luar maksud pengguna.
- Detail error internal hanya masuk ke `error_log()`; klien menerima pesan generik.

---

## 7. Catatan Pengembangan

- Tema awal halaman `login.html` (sebelum masuk) bersifat sementara di memori karena `localStorage`/`sessionStorage` dilarang; setelah login, preferensi tema disimpan ke akun lewat `tema.php`.
- Setelah login sukses, pengguna diarahkan ke `index.html#masuk` dan mendapat sapaan sekali; setelah logout ke `login.html#keluar`; bila sesi berakhir (401) ke `login.html#sesi-habis`.
- Seluruh `fetch()` memakai path relatif dan `credentials: 'same-origin'`.
- Proyek tidak memakai library eksternal apa pun (tanpa Bootstrap, Tailwind, jQuery, Chart.js, atau framework PHP/JS).
