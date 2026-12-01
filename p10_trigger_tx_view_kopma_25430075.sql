-- ==========================================================
-- PRAKTIKUM BASIS DATA - MODUL 10 (VERSI KOPMA)
-- Topik : Trigger, Transaction, dan View
-- Catatan: Sesuaikan nama tabel/kolom [sesuaikan_...] jika berbeda
-- ==========================================================

CREATE DATABASE IF NOT EXISTS kopma_modul10;
USE kopma_modul10;

-- Contoh tabel inti sederhana (hapus bagian ini jika memakai tabel Kopma yang sudah ada)
CREATE TABLE IF NOT EXISTS [sesuaikan_tabel_transaksi] (
  id_transaksi INT AUTO_INCREMENT PRIMARY KEY,
  kode_anggota VARCHAR(20),
  nominal DECIMAL(12,2),
  status_transaksi VARCHAR(20) DEFAULT 'AKTIF',
  tanggal_input TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 1. Tabel log untuk mencatat aktivitas insert transaksi Kopma
CREATE TABLE IF NOT EXISTS log_transaksi_kopma (
  id_log INT AUTO_INCREMENT PRIMARY KEY,
  keterangan VARCHAR(150),
  waktu TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Trigger AFTER INSERT
DROP TRIGGER IF EXISTS trg_after_insert_transaksi_kopma;
DELIMITER //
CREATE TRIGGER trg_after_insert_transaksi_kopma
AFTER INSERT ON [sesuaikan_tabel_transaksi]
FOR EACH ROW
BEGIN
  INSERT INTO log_transaksi_kopma (keterangan)
  VALUES (CONCAT('Input transaksi baru ID=', NEW.id_transaksi, ' Anggota=', NEW.kode_anggota));
END //
DELIMITER ;

-- Uji TRIGGER
INSERT INTO [sesuaikan_tabel_transaksi] (kode_anggota, nominal, status_transaksi)
VALUES ('KPM-001', 50000.00, 'SELESAI');
SELECT * FROM log_transaksi_kopma;

-- 3. Uji TRANSACTION (START TRANSACTION dan ROLLBACK)
START TRANSACTION;
INSERT INTO [sesuaikan_tabel_transaksi] (kode_anggota, nominal, status_transaksi)
VALUES ('KPM-002', 75000.00, 'DRAFT');
SELECT * FROM [sesuaikan_tabel_transaksi] WHERE kode_anggota = 'KPM-002';
ROLLBACK;
SELECT * FROM [sesuaikan_tabel_transaksi] WHERE kode_anggota = 'KPM-002';

-- 4. Uji VIEW
CREATE OR REPLACE VIEW v_rekap_transaksi_kopma AS
SELECT id_transaksi, kode_anggota, nominal, status_transaksi
FROM [sesuaikan_tabel_transaksi];

SELECT * FROM v_rekap_transaksi_kopma;