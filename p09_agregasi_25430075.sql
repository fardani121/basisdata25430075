-- Berkas: p09_agregasi_25430075.sql
-- Proyek: Spada UM Metro (akad_075) - NIM 25430075
-- Topik: Modul 9 - 5 Laporan Ringkasan dengan Agregat & GROUP BY

USE akad_075;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- Laporan 1 (KI-01): Rekap jumlah mahasiswa per program studi dengan total keseluruhan (WITH ROLLUP)
-- Pertanyaan: Berapa jumlah mahasiswa terdaftar di tiap prodi dan total seluruh prodi?
-- Hasil yang diharapkan: >= 3 kelompok prodi + 1 baris total (NULL pada prodi)
SELECT prodi_mahasiswa,
       COUNT(*) AS jumlah_mahasiswa
FROM mahasiswa
GROUP BY prodi_mahasiswa WITH ROLLUP;

-- Laporan 2 (KI-02): Rekap total SKS yang diambil per mahasiswa (dengan filter HAVING)
-- Pertanyaan: Siapa saja mahasiswa yang mengambil total SKS >= 6?
-- Hasil yang diharapkan: daftar mahasiswa beserta jumlah mata kuliah dan total SKS
SELECT m.nim_mahasiswa,
       m.nama_mahasiswa,
       COUNT(k.id_mata_kuliah) AS jumlah_mk,
       SUM(mk.sks_mata_kuliah) AS total_sks
FROM mahasiswa m
JOIN krs k ON k.id_mahasiswa = m.id_mahasiswa
JOIN mata_kuliah mk ON mk.id_mata_kuliah = k.id_mata_kuliah
GROUP BY m.id_mahasiswa, m.nim_mahasiswa, m.nama_mahasiswa
HAVING SUM(mk.sks_mata_kuliah) >= 6
ORDER BY total_sks DESC;

-- Laporan 3 (KI-03): Statistik nilai (MIN, AVG, MAX) dan jumlah peserta per mata kuliah
-- Pertanyaan: Bagaimana sebaran nilai terendah, rata-rata, dan tertinggi tiap mata kuliah?
-- Hasil yang diharapkan: minimal 3 mata kuliah dengan nilai MIN, AVG, dan MAX
SELECT mk.kode_mata_kuliah,
       mk.nama_mata_kuliah,
       COUNT(k.id_mahasiswa) AS jumlah_peserta,
       MIN(k.nilai_angka_krs) AS nilai_terendah,
       ROUND(AVG(k.nilai_angka_krs), 2) AS rata_rata_nilai,
       MAX(k.nilai_angka_krs) AS nilai_tertinggi
FROM mata_kuliah mk
JOIN krs k ON k.id_mata_kuliah = mk.id_mata_kuliah
WHERE k.nilai_angka_krs IS NOT NULL
GROUP BY mk.id_mata_kuliah, mk.kode_mata_kuliah, mk.nama_mata_kuliah
ORDER BY rata_rata_nilai DESC;

-- Laporan 4 (KI-04): Mata kuliah dengan rata-rata nilai di bawah 75 (HAVING)
-- Pertanyaan: Mata kuliah apa saja yang rata-rata nilainya di bawah 75 sehingga perlu perhatian?
-- Hasil yang diharapkan: mata kuliah dengan rata-rata nilai < 75
SELECT mk.kode_mata_kuliah,
       mk.nama_mata_kuliah,
       COUNT(k.id_mahasiswa) AS jumlah_peserta,
       ROUND(AVG(k.nilai_angka_krs), 2) AS rata_rata_nilai
FROM mata_kuliah mk
JOIN krs k ON k.id_mata_kuliah = mk.id_mata_kuliah
WHERE k.nilai_angka_krs IS NOT NULL
GROUP BY mk.id_mata_kuliah, mk.kode_mata_kuliah, mk.nama_mata_kuliah
HAVING AVG(k.nilai_angka_krs) < 75
ORDER BY rata_rata_nilai ASC;

-- Laporan 5 (KI-05): Rekap jumlah pendaftar per semester/angkatan
-- Pertanyaan: Berapa jumlah entri KRS per tahun/semester akademik?
-- Hasil yang diharapkan: minimal 3 kelompok periode/semester
SELECT semester_krs,
       COUNT(*) AS total_krs,
       COUNT(DISTINCT id_mahasiswa) AS mahasiswa_aktif
FROM krs
GROUP BY semester_krs
ORDER BY semester_krs;