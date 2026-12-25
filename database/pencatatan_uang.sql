SET NAMES utf8mb4;

CREATE DATABASE IF NOT EXISTS db_pencatatan_uang
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE db_pencatatan_uang;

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
