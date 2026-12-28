SET NAMES utf8mb4;

CREATE DATABASE IF NOT EXISTS db_pencatatan_uang
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE db_pencatatan_uang;

DROP TABLE IF EXISTS target_setoran;
DROP TABLE IF EXISTS target_tabungan;
DROP TABLE IF EXISTS transaksi;
DROP TABLE IF EXISTS kategori;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(100) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  tema ENUM('terang', 'gelap') NOT NULL DEFAULT 'terang',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE kategori (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE transaksi (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id INT UNSIGNED NOT NULL,
  kategori_id INT UNSIGNED NOT NULL,
  keterangan VARCHAR(255) NOT NULL,
  nominal BIGINT UNSIGNED NOT NULL,
  jenis ENUM('pemasukan', 'pengeluaran') NOT NULL,
  tanggal DATE NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_transaksi_user_tanggal (user_id, tanggal),
  CONSTRAINT fk_transaksi_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_transaksi_kategori FOREIGN KEY (kategori_id) REFERENCES kategori(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE target_tabungan (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id INT UNSIGNED NOT NULL,
  nama_target VARCHAR(100) NOT NULL,
  nominal_target BIGINT UNSIGNED NOT NULL,
  sumber_dana ENUM('saldo_akun', 'dana_terpisah') NOT NULL DEFAULT 'dana_terpisah',
  tenggat DATE NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_target_user (user_id),
  CONSTRAINT fk_target_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE target_setoran (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  target_id INT UNSIGNED NOT NULL,
  user_id INT UNSIGNED NOT NULL,
  transaksi_id INT UNSIGNED NULL,
  nominal BIGINT UNSIGNED NOT NULL,
  sumber_dana ENUM('saldo_akun', 'dana_terpisah') NOT NULL,
  catatan VARCHAR(255) NULL,
  tanggal DATE NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_setoran_target_tanggal (target_id, tanggal),
  CONSTRAINT fk_setoran_target FOREIGN KEY (target_id) REFERENCES target_tabungan(id) ON DELETE CASCADE,
  CONSTRAINT fk_setoran_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_setoran_transaksi FOREIGN KEY (transaksi_id) REFERENCES transaksi(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


INSERT INTO kategori (id, nama) VALUES
  (1, 'Makan'),
  (2, 'Transportasi'),
  (3, 'Uang Saku'),
  (4, 'Kuliah'),
  (5, 'Lainnya');
ALTER TABLE kategori AUTO_INCREMENT = 6;

INSERT INTO users (id, nama, email, password_hash, tema) VALUES
  (1, 'Akun Demo', 'demo@example.com', '$2y$10$NZqT57U61aNfCUU8/Qr0q.zPFYePXCGK0Wsxtbfs5BjPVy0P/B4tu', 'terang');
ALTER TABLE users AUTO_INCREMENT = 2;

INSERT INTO transaksi (user_id, kategori_id, keterangan, nominal, jenis, tanggal) VALUES
  (1, 3, 'Uang saku bulanan',          500000, 'pemasukan',   '2026-12-01'),
  (1, 1, 'Nasi padang makan siang',     25000, 'pengeluaran', '2026-12-03'),
  (1, 2, 'Ojek online ke kampus',       18000, 'pengeluaran', '2026-12-05'),
  (1, 4, 'Buku referensi algoritma',    120000, 'pengeluaran', '2026-12-08'),
  (1, 5, 'Honor proyek desain poster',  250000, 'pemasukan',   '2026-12-12');

INSERT INTO target_tabungan (id, user_id, nama_target, nominal_target, sumber_dana, tenggat) VALUES
  (1, 1, 'Beli SSD Eksternal', 750000, 'dana_terpisah', '2027-01-31');
ALTER TABLE target_tabungan AUTO_INCREMENT = 2;

INSERT INTO target_setoran (target_id, user_id, transaksi_id, nominal, sumber_dana, catatan, tanggal) VALUES
  (1, 1, NULL, 150000, 'dana_terpisah', 'Sisihan uang saku awal', '2026-12-10'),
  (1, 1, NULL, 100000, 'dana_terpisah', 'Tambahan honor desain', '2026-12-18');
