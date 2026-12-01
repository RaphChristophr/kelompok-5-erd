-- 05 View laporan untuk dashboard dan backend (Lab sesi 23)
-- Nama view WAJIB persis: <awalan>_lap_ringkasan, <awalan>_lap_tanpa_pasangan, <awalan>_cek_validasi, <awalan>_query_utama.
-- Tambahan: mrc_lap_produk_bulanan untuk Fitur MVP 8 (penjualan per produk per bulan).
-- Omzet hanya menghitung order PAID; CANCELLED, VOID, REFUNDED, EXPIRED, PENDING dikecualikan (Fitur MVP 7).
-- Laporan dashboard memfilter data UJI (merchant MRC-UJI-*) supaya hasil SIM tidak berubah.

-- 1. Laporan ringkasan untuk dashboard: omzet per merchant per tanggal per metode bayar
CREATE OR REPLACE VIEW mrc_lap_ringkasan AS
SELECT m.mid,
       m.merchant_name,
       TRUNC(o.paid_at)  AS tanggal,
       p.method          AS metode_bayar,
       COUNT(*)          AS jumlah_transaksi,
       SUM(o.subtotal)   AS penjualan_kotor,
       SUM(o.discount)   AS total_diskon,
       SUM(o.total)      AS omzet
FROM mrc_orders o
JOIN mrc_payments p  ON p.order_id = o.order_id
JOIN mrc_merchants m ON m.merchant_id = o.merchant_id
WHERE o.status = 'PAID'
  AND m.mid NOT LIKE 'MRC-UJI-%'
GROUP BY m.mid, m.merchant_name, TRUNC(o.paid_at), p.method;

-- 1b. Penjualan per produk per bulan (nama dan harga dari snapshot order_items, sebelum diskon order)
CREATE OR REPLACE VIEW mrc_lap_produk_bulanan AS
SELECT m.mid,
       m.merchant_name,
       TO_CHAR(o.paid_at, 'YYYY-MM') AS bulan,
       i.product_id,
       i.product_name,
       COUNT(DISTINCT o.order_id)    AS jumlah_order,
       SUM(i.qty)                    AS qty_terjual,
       SUM(i.line_total)             AS penjualan_kotor
FROM mrc_order_items i
JOIN mrc_orders o    ON o.order_id = i.order_id
JOIN mrc_merchants m ON m.merchant_id = o.merchant_id
WHERE o.status = 'PAID'
  AND m.mid NOT LIKE 'MRC-UJI-%'
GROUP BY m.mid, m.merchant_name, TO_CHAR(o.paid_at, 'YYYY-MM'), i.product_id, i.product_name;

-- 2. Data tanpa pasangan (data SIM saja)
CREATE OR REPLACE VIEW mrc_lap_tanpa_pasangan AS
SELECT 'MERCHANT_TANPA_ORDER' AS jenis, m.merchant_name, m.mid AS kode,
       'Merchant aktif belum punya penjualan' AS keterangan
FROM mrc_merchants m
LEFT JOIN mrc_orders o ON o.merchant_id = m.merchant_id
WHERE o.order_id IS NULL
  AND m.mid NOT LIKE 'MRC-UJI-%'
UNION ALL
SELECT 'KATEGORI_TANPA_PRODUK', m.merchant_name, c.category_name,
       'Kategori belum dipakai produk mana pun'
FROM mrc_categories c
JOIN mrc_merchants m ON m.merchant_id = c.merchant_id
LEFT JOIN mrc_products p ON p.category_id = c.category_id
WHERE p.product_id IS NULL
UNION ALL
SELECT 'PRODUK_BELUM_TERJUAL', m.merchant_name, p.sku,
       'Produk belum pernah masuk order'
FROM mrc_products p
JOIN mrc_merchants m ON m.merchant_id = p.merchant_id
LEFT JOIN mrc_order_items i ON i.product_id = p.product_id
WHERE i.order_item_id IS NULL
  AND m.mid NOT LIKE 'MRC-UJI-%'
UNION ALL
SELECT 'ORDER_TANPA_PEMBAYARAN', m.merchant_name, o.order_no,
       'Order ' || o.status || ' tanpa pembayaran'
FROM mrc_orders o
JOIN mrc_merchants m ON m.merchant_id = o.merchant_id
LEFT JOIN mrc_payments p ON p.order_id = o.order_id
WHERE p.payment_id IS NULL
  AND o.order_no NOT LIKE 'ORD-UJI-%';

-- 3. Validasi aturan bisnis lintas tabel yang tidak bisa dijaga CHECK. Data sehat = 0 baris (termasuk data UJI).
CREATE OR REPLACE VIEW mrc_cek_validasi AS
SELECT 'STATUS_ORDER_VS_PEMBAYARAN' AS aturan, o.order_no AS kode,
       'Order ' || o.status || ', pembayaran ' || NVL(p.status, 'TIDAK ADA') AS keterangan
FROM mrc_orders o
LEFT JOIN mrc_payments p ON p.order_id = o.order_id
WHERE (o.status IN ('PAID', 'VOID', 'REFUNDED') AND (p.payment_id IS NULL OR p.status <> 'PAID'))
   OR (o.status IN ('PENDING', 'EXPIRED', 'CANCELLED') AND p.status = 'PAID')
UNION ALL
SELECT 'SUBTOTAL_VS_ITEM', o.order_no,
       'Subtotal ' || o.subtotal || ' <> jumlah item ' || NVL(i.jumlah, 0)
FROM mrc_orders o
LEFT JOIN (SELECT order_id, SUM(line_total) AS jumlah FROM mrc_order_items GROUP BY order_id) i
  ON i.order_id = o.order_id
WHERE o.subtotal <> NVL(i.jumlah, 0)
UNION ALL
SELECT 'NOMINAL_BAYAR_VS_TOTAL', o.order_no,
       'Dibayar ' || p.amount || ' <> total ' || o.total
FROM mrc_orders o
JOIN mrc_payments p ON p.order_id = o.order_id
WHERE p.amount <> o.total
UNION ALL
SELECT 'PRODUK_BEDA_MERCHANT', o.order_no,
       'Produk ' || pr.sku || ' bukan milik merchant order'
FROM mrc_order_items i
JOIN mrc_orders o    ON o.order_id = i.order_id
JOIN mrc_products pr ON pr.product_id = i.product_id
WHERE pr.merchant_id <> o.merchant_id
UNION ALL
SELECT 'KASIR_BEDA_MERCHANT', o.order_no,
       'Pencatat ' || u.email || ' bukan pegawai merchant order'
FROM mrc_orders o
JOIN mrc_app_users u ON u.user_id = o.cashier_id
WHERE u.merchant_id IS NULL OR u.merchant_id <> o.merchant_id
UNION ALL
SELECT 'QRIS_DINAMIS_BUKAN_15_MENIT', p.reference_no,
       'expired_at tidak sama dengan created_at + 15 menit'
FROM mrc_payments p
WHERE p.method = 'QRIS_DINAMIS'
  AND p.expired_at <> p.created_at + INTERVAL '15' MINUTE
UNION ALL
SELECT 'STOK_VS_RIWAYAT', pr.sku,
       'Stok ' || pr.stock || ' <> stock_after terakhir ' || s.stock_after
FROM mrc_products pr
JOIN (SELECT product_id, stock_after,
             ROW_NUMBER() OVER (PARTITION BY product_id ORDER BY created_at DESC, movement_id DESC) AS urutan
      FROM mrc_stock_movements) s
  ON s.product_id = pr.product_id AND s.urutan = 1
WHERE pr.stock <> s.stock_after
UNION ALL
SELECT 'MERCHANT_TANPA_PERSETUJUAN', m.mid,
       'Pengajuan ' || a.application_no || ' berstatus ' || a.status
FROM mrc_merchants m
JOIN mrc_merchant_applications a ON a.application_id = m.application_id
WHERE a.status <> 'APPROVED';

-- 4. Query utama aplikasi: riwayat penjualan satu merchant dalam satu bulan (layar kasir dan dashboard pemilik)
-- merchant_id = 1 adalah MRC-SIM-0001 (Warung Kopi SIM); di backend menjadi :merchant_id, :dari, :sampai.
CREATE OR REPLACE VIEW mrc_query_utama AS
SELECT o.order_id,
       o.order_no,
       o.created_at,
       o.status,
       o.total,
       p.method AS metode_bayar,
       p.status AS status_bayar
FROM mrc_orders o
LEFT JOIN mrc_payments p ON p.order_id = o.order_id
WHERE o.merchant_id = 1
  AND o.created_at >= TIMESTAMP '2026-11-01 00:00:00'
  AND o.created_at <  TIMESTAMP '2026-12-01 00:00:00';

-- Tampilkan hasilnya
SELECT * FROM mrc_lap_ringkasan ORDER BY mid, tanggal, metode_bayar;
SELECT * FROM mrc_lap_produk_bulanan ORDER BY mid, bulan, qty_terjual DESC;
SELECT * FROM mrc_lap_tanpa_pasangan ORDER BY jenis, kode;
SELECT COUNT(*) AS baris_bermasalah FROM mrc_cek_validasi;
SELECT * FROM mrc_query_utama ORDER BY created_at;
