-- ==========================================================
-- PRAKTIKUM BASIS DATA - MODUL 10 (JALUR UTAMA / AKADEMIK)
-- Topik : Trigger, Transaction, dan View
-- DB    : akad_modul9
-- ==========================================================

USE akad_modul9;

-- 1. Tabel log untuk mencatat aktivitas insert KRS
CREATE TABLE IF NOT EXISTS log_krs (
  id_log INT AUTO_INCREMENT PRIMARY KEY,
  keterangan VARCHAR(150),
  waktu TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Trigger AFTER INSERT pada tabel krs
DROP TRIGGER IF EXISTS trg_after_insert_krs;
DELIMITER //
CREATE TRIGGER trg_after_insert_krs
AFTER INSERT ON krs
FOR EACH ROW
BEGIN
  INSERT INTO log_krs (keterangan)
  VALUES (CONCAT('Input KRS baru ID=', NEW.id_krs, ' NIM=', NEW.nim));
END //
DELIMITER ;

-- Uji TRIGGER: insert data lalu cek log_krs
INSERT INTO krs (nim, semester) VALUES ('25430075', '2026/2027 Genap');
SELECT * FROM log_krs;

-- 3. Uji TRANSACTION: START TRANSACTION dan ROLLBACK
START TRANSACTION;
INSERT INTO krs (nim, semester) VALUES ('25430076', '2026/2027 Genap');
SELECT * FROM krs WHERE semester = '2026/2027 Genap';
ROLLBACK;
SELECT * FROM krs WHERE semester = '2026/2027 Genap';

-- 4. Uji VIEW: v_rekap_krs
CREATE OR REPLACE VIEW v_rekap_krs AS
SELECT id_krs, nim, semester
FROM krs;

SELECT * FROM v_rekap_krs;