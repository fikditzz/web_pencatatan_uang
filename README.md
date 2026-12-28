# Web Pencatatan Uang Harian

Aplikasi web lokal untuk mencatat pemasukan dan pengeluaran harian per akun pengguna. Proyek akhir kolaborasi lintas kelas Front End dan Back End pada Weekly Class GDGoC UNM 2026/2027 (acuan: PRD v1.3).

* Front End: HTML semantik, CSS murni (Mobile First, variabel tema), JavaScript murni (`fetch`, SVG/Canvas, `<dialog>`, `textContent`)
* Back End: PHP murni dan PDO MySQL dengan *prepared statements* asli
* Database: MySQL/MariaDB `utf8mb4` (`db_pencatatan_uang`)

Tanpa framework Back End (Laravel, CodeIgniter, Symfony), layanan pengganti (Firebase, Supabase), library eksternal Front End, maupun `localStorage` atau `sessionStorage` untuk data transaksi dan tema.

## Tim (Kelompok 5)

| Peran | Nama | GitHub |
| ----- | ----- | ----- |
| Back End | Muhammad Fikram | `fikditzz` |
| Front End | Rabbani Muhammad Ghaisan | `luckynut147_` |

## Fitur

Fitur inti (`F-01` s.d. `F-06`) wajib stabil sebelum fitur nilai tambah (`F-07` s.d. `F-14`) dikerjakan.

* `F-01` Ringkasan keuangan: total pemasukan, total pengeluaran, dan sisa saldo dari seluruh transaksi akun (tidak terpengaruh filter)
* `F-02` Tambah transaksi: keterangan, nominal positif, jenis, kategori, dan tanggal
* `F-03` Riwayat transaksi: urut `tanggal DESC, id DESC`, responsif pada viewport 375px dan minimal 768px
* `F-04` Ubah transaksi: mode edit dengan tombol batal
* `F-05` Hapus transaksi: konfirmasi lewat `<dialog>` native
* `F-06` Umpan balik pengguna: banner status sukses/gagal dari field `message` respons JSON
* `F-07` Autentikasi dan otorisasi: registrasi, login, logout dengan sesi PHP native (`HttpOnly`, `SameSite=Lax`, `session_regenerate_id`)
* `F-08` Kategori global: `Makan`, `Transportasi`, `Uang Saku`, `Kuliah`, `Lainnya`
* `F-09` Filter dan pencarian: filter `jenis`, `kategori_id`, rentang tanggal, dan pencarian `q` di server
* `F-10` Grafik batang perbandingan pemasukan dan pengeluaran (Canvas/SVG murni)
* `F-11` Toast notifikasi (`aria-live`) dan dialog hapus native
* `F-12` Tema terang/gelap di `index.html` lewat `data-theme`, disimpan di kolom `users.tema` (`login.html` selalu tema terang tanpa saklar)
* `F-13` Target pengumpulan uang (Celengan): buat, ubah, dan hapus target tabungan dengan pilihan sumber dana **`saldo_akun`** (otomatis mencatat `pengeluaran` di `transaksi` sehingga mengurangi saldo `F-01`) atau **`dana_terpisah`** (tidak memengaruhi `F-01`)
* `F-14` Riwayat setoran dan estimasi nabung harian: catat setiap setoran ke `target_setoran`, hitung persentase progres, sisa target, sisa hari menuju tenggat, dan rekomendasi nabung per hari (`ceil(sisa / sisa_hari)`)

## Struktur Folder

```
web_pencatatan_uang/
├── index.html                  # Halaman utama aplikasi (butuh login saat F-07 aktif)
├── login.html                  # Form masuk dan daftar (selalu tema terang)
├── README.md
├── .gitignore
├── database/
│   └── pencatatan_uang.sql     # Skema 5 tabel (users, kategori, transaksi, target_tabungan, target_setoran) + seed demo
├── assets/
│   ├── css/style.css
│   ├── js/app.js
│   ├── js/auth.js
│   └── images/
└── backend/
    ├── config/
    │   ├── koneksi.php         # Koneksi PDO MySQL (utf8mb4)
    │   └── helper.php          # Sesi, header JSON, pembaca php://input, validasi
    └── api/                    # Endpoint E-01 s.d. E-15 (dikerjakan Minggu 2-4)
```

Status Minggu 1 (22–28 Des 2026): skema SQL 5 tabel (`users`, `kategori`, `transaksi`, `target_tabungan`, `target_setoran`), `koneksi.php`, dan `helper.php` sudah selesai. Endpoint di `backend/api/` dan antarmuka Front End menyusul bertahap pada minggu berikutnya.

## Kontrak API (PRD v1.3)

Semua endpoint memakai header `Content-Type: application/json; charset=UTF-8`. Endpoint tulis (`E-04` s.d. `E-10` dan `E-12` s.d. `E-15`) hanya menerima `POST` dengan body JSON (`php://input`). Metode yang salah mengembalikan `405`.

| Kode | Metode dan Endpoint | Akses | Ringkasan |
| ----- | ----- | ----- | ----- |
| `E-01` | `GET backend/api/sesi.php` | Publik | Selalu HTTP `200`: `{"login": false}` atau `{"login": true, "nama", "tema"}` |
| `E-02` | `GET backend/api/kategori.php` | Login | Daftar kategori global |
| `E-03` | `GET backend/api/read.php` | Login | Riwayat terfilter (`jenis`, `kategori_id`, `tanggal_awal`, `tanggal_akhir`, `q`) + ringkasan akun |
| `E-04` | `POST backend/api/register.php` | Publik | Registrasi akun (`201`, email duplikat `409`) |
| `E-05` | `POST backend/api/login.php` | Publik | Login dan regenerasi ID sesi (`401` identik untuk email/sandi salah) |
| `E-06` | `POST backend/api/logout.php` | Login | Hancurkan sesi dan kedaluwarsakan cookie |
| `E-07` | `POST backend/api/create.php` | Login | Tambah transaksi (`201`) |
| `E-08` | `POST backend/api/update.php` | Login | Ubah transaksi milik pengguna (`404` bila bukan miliknya) |
| `E-09` | `POST backend/api/delete.php` | Login | Hapus transaksi milik pengguna (`404` bila bukan miliknya) |
| `E-10` | `POST backend/api/tema.php` | Login | Simpan preferensi tema (`terang` / `gelap`) ke `users.tema` |
| `E-11` | `GET backend/api/target_read.php` | Login | Daftar target tabungan, progres, estimasi harian, dan riwayat setoran |
| `E-12` | `POST backend/api/target_create.php` | Login | Buat target tabungan baru (`sumber_dana`: `saldo_akun` atau `dana_terpisah`) |
| `E-13` | `POST backend/api/target_update.php` | Login | Ubah target tabungan milik pengguna (`404` bila bukan miliknya) |
| `E-14` | `POST backend/api/target_delete.php` | Login | Hapus target beserta riwayat setorannya (`ON DELETE CASCADE`) |
| `E-15` | `POST backend/api/target_setor.php` | Login | Tambah setoran target (bila `saldo_akun`, ikut insert `pengeluaran` ke `transaksi` dalam 1 transaksi DB) |

## Menjalankan di Lokal (Laragon)

1. Simpan atau salin folder proyek ke `C:\laragon\www\web_pencatatan_uang`.
2. Buka Laragon lalu klik **Start All** (Apache dan MySQL aktif).
3. Buka HeidiSQL atau phpMyAdmin dari tombol **Database**, lalu impor `database/pencatatan_uang.sql`.
4. Sesuaikan kredensial lokal di `backend/config/koneksi.php` bila berbeda dari default Laragon (`127.0.0.1`, port `3306`, user `root`, password kosong).
5. Akses aplikasi lewat `http://localhost/web_pencatatan_uang/`.

Akun demo untuk pengujian lokal:

* Email: `demo@example.com`
* Password: `PasswordDemo123`

## Alur Kerja Git

* Repo: `https://github.com/fikditzz/web_pencatatan_uang.git` (Public)
* Gunakan branch terpisah per fitur (`be/...` untuk Back End dan database, `fe/...` untuk HTML/CSS/JS) lalu gabungkan ke `main` lewat Pull Request.
* Jangan mengunggah kredensial server produksi atau file rahasia ke repository.