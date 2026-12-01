-- Berkas: p09_agregasi_kopma_25430075.sql
-- Topik: Modul 9 - Fungsi Agregat dan GROUP BY (Kasus Kopma)
-- Catatan: Jalankan kopma_data_lanjutan.sql terlebih dahulu pada basis data kopma_075.

USE kopma_075;

-- D.1 Aktifkan mode ketat pengelompokan dan cek ringkasan data lanjutan
-- Hasil yang diharapkan: 75 nota, dari 2026-09-02 sampai 2026-10-31
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

SELECT COUNT(*) AS nota,
       MIN(tgl_penjualan) AS awal,
       MAX(tgl_penjualan) AS akhir
FROM penjualan;

-- D.2 Total satu nota
-- Hasil yang diharapkan: total nilai detail untuk nota PJ-2609-0001
SELECT p.no_nota_penjualan,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS jumlah
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0001'
GROUP BY p.id_penjualan, p.no_nota_penjualan;

-- [Uji Titik Analisis 1 - sengaja memicu ERROR 1055 saat dijalankan]
-- SELECT p.no_nota_penjualan,
--        SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS jumlah
-- FROM penjualan p
-- JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
-- WHERE p.no_nota_penjualan = 'PJ-2609-0001'
-- GROUP BY p.id_penjualan;

-- D.3a KI-01: Laporan omzet harian (1-7 September 2026) dengan WITH ROLLUP
-- Hasil yang diharapkan: rincian per hari dan baris total (10 nota, 200000.00)
SELECT DATE(p.tgl_penjualan) AS tanggal,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01'
  AND p.tgl_penjualan < '2026-09-08'
GROUP BY DATE(p.tgl_penjualan) WITH ROLLUP;

-- D.3b KI-01: Laporan omzet bulanan
-- Hasil yang diharapkan: September 39 nota (691000.00), Oktober 36 nota (507500.00)
SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m')
ORDER BY bulan;

-- [Perbandingan Titik Analisis 2: COUNT(DISTINCT p.id_penjualan) vs COUNT(*)]
SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       COUNT(DISTINCT p.id_penjualan) AS jumlah_nota,
       COUNT(*) AS jumlah_baris_detail
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01'
  AND p.tgl_penjualan < '2026-10-01'
GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m');

-- D.4a HAVING: Kasir yang melayani lebih dari 20 nota
SELECT pt.kode_petugas,
       pt.nama_petugas,
       COUNT(*) AS nota
FROM penjualan p
JOIN petugas pt ON pt.id_petugas = p.id_petugas
GROUP BY pt.id_petugas, pt.kode_petugas, pt.nama_petugas
HAVING COUNT(*) > 20;

-- D.4b HAVING: Barang yang total qty terjualnya kurang dari 10
SELECT b.kode_barang,
       b.nama_barang,
       COALESCE(SUM(d.qty_detail_penjualan), 0) AS total_qty
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING COALESCE(SUM(d.qty_detail_penjualan), 0) < 10;

-- [Titik Analisis 3: Rata-rata belanja per nota untuk anggota saja]
SELECT ROUND(AVG(t.total_nota), 2) AS rata_belanja_anggota
FROM (
    SELECT p.id_penjualan,
           SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total_nota
    FROM penjualan p
    JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
    WHERE p.id_anggota IS NOT NULL
    GROUP BY p.id_penjualan
) AS t;

-- E.1 Latihan: Total nota dengan diskon 5% untuk anggota aktif (AB-02)
-- Tampilkan nota dengan kembalian > Rp4.000
SELECT p.no_nota_penjualan,
       COALESCE(a.nama_anggota, 'Umum') AS pembeli,
       COALESCE(a.status_anggota, '-') AS status_anggota,
       ROUND(
           SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) *
           CASE WHEN a.id_anggota IS NOT NULL AND a.status_anggota = 'aktif'
                THEN 0.95 ELSE 1.00 END,
           2
       ) AS total_akhir,
       p.bayar_penjualan,
       ROUND(
           p.bayar_penjualan - (
               SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) *
               CASE WHEN a.id_anggota IS NOT NULL AND a.status_anggota = 'aktif'
                    THEN 0.95 ELSE 1.00 END
           ),
           2
       ) AS kembalian
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
LEFT JOIN anggota a ON a.id_anggota = p.id_anggota
GROUP BY p.id_penjualan, p.no_nota_penjualan, a.id_anggota, a.nama_anggota, a.status_anggota, p.bayar_penjualan
HAVING kembalian > 4000
ORDER BY kembalian DESC;

-- E.2 Latihan: Omzet per kategori barang per bulan dengan WITH ROLLUP
SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       b.kategori_barang,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
JOIN barang b ON b.id_barang = d.id_barang
GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m'), b.kategori_barang WITH ROLLUP;