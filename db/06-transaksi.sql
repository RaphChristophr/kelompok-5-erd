-- 06 Proses bisnis sebagai transaksi (Lab sesi 23)
-- Satu proses bisnis aplikasi group berisi minimal 2 perintah DML.
-- Tidak dipanggil 00-run-all.sql. Jalankan dengan F5 setelah 00-run-all.sql.
--
-- Proses bisnis: checkout di kasir (Fitur MVP 5). Dalam satu transaksi:
--   1) INSERT order  2) INSERT item  3) INSERT pembayaran  4) UPDATE stok produk  5) INSERT riwayat stok
-- Bila salah satu gagal, semuanya dibatalkan sehingga stok, order, dan pembayaran tidak pernah selisih.

WHENEVER SQLERROR CONTINUE

-- Skenario A: berhasil -> COMMIT
-- Kasir Andi (Warung Kopi SIM) menjual 2 Americano @15.000 tunai, uang diterima 50.000.

-- Sebelum
SELECT sku, product_name, stock FROM mrc_products WHERE sku = 'KOPI-SIM-02';
SELECT COUNT(*) AS jumlah_order FROM mrc_orders WHERE order_no = 'ORD-SIM-0101';

INSERT INTO mrc_orders (order_no, merchant_id, cashier_id, status, subtotal, discount, total, note, paid_at)
  VALUES ('ORD-SIM-0101', (SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0001'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'kasir1.sim@example.com'),
    'PAID', 30000, 0, 30000, 'Es, tanpa gula', SYSTIMESTAMP);

INSERT INTO mrc_order_items (order_id, product_id, product_name, unit_price, qty, line_total)
  SELECT o.order_id, p.product_id, p.product_name, p.price, 2, p.price * 2
  FROM mrc_orders o
  JOIN mrc_products p ON p.merchant_id = o.merchant_id AND p.sku = 'KOPI-SIM-02'
  WHERE o.order_no = 'ORD-SIM-0101';

INSERT INTO mrc_payments (order_id, method, amount, reference_no, status, cash_received, change_amount, paid_at)
  VALUES ((SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0101'),
    'CASH', 30000, 'PAY-SIM-0101', 'PAID', 50000, 20000, SYSTIMESTAMP);

UPDATE mrc_products SET stock = stock - 2
  WHERE sku = 'KOPI-SIM-02';

INSERT INTO mrc_stock_movements (product_id, order_id, actor_id, movement_type, qty_change, stock_after)
  VALUES ((SELECT product_id FROM mrc_products WHERE sku = 'KOPI-SIM-02'),
    (SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0101'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'kasir1.sim@example.com'),
    'SALE', -2, (SELECT stock FROM mrc_products WHERE sku = 'KOPI-SIM-02'));

COMMIT;

-- Sesudah: stok Americano 42 -> 40, order dan pembayaran tersimpan
SELECT sku, product_name, stock FROM mrc_products WHERE sku = 'KOPI-SIM-02';
SELECT o.order_no, o.status, o.total, p.method, p.cash_received, p.change_amount
FROM mrc_orders o JOIN mrc_payments p ON p.order_id = o.order_id
WHERE o.order_no = 'ORD-SIM-0101';
SELECT movement_type, qty_change, stock_after FROM mrc_stock_movements
WHERE order_id = (SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0101');

-- Skenario B: perintah UPDATE stok sengaja ditolak constraint -> ROLLBACK -> data kembali
-- Pembeli minta 5 Roti Bakar Cokelat padahal stok tinggal 3.

INSERT INTO mrc_orders (order_no, merchant_id, cashier_id, status, subtotal, discount, total, paid_at)
  VALUES ('ORD-SIM-0102', (SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0001'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'kasir1.sim@example.com'),
    'PAID', 100000, 0, 100000, SYSTIMESTAMP);

INSERT INTO mrc_order_items (order_id, product_id, product_name, unit_price, qty, line_total)
  SELECT o.order_id, p.product_id, p.product_name, p.price, 5, p.price * 5
  FROM mrc_orders o
  JOIN mrc_products p ON p.merchant_id = o.merchant_id AND p.sku = 'MKN-SIM-01'
  WHERE o.order_no = 'ORD-SIM-0102';

INSERT INTO mrc_payments (order_id, method, amount, reference_no, status, cash_received, change_amount, paid_at)
  VALUES ((SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0102'),
    'CASH', 100000, 'PAY-SIM-0102', 'PAID', 100000, 0, SYSTIMESTAMP);

UPDATE mrc_products SET stock = stock - 5
  WHERE sku = 'MKN-SIM-01';   -- expected ORA-02290 (ck_mrc_products_stock): stok 3 - 5 = -2

ROLLBACK;

-- Bukti data kembali: order ORD-SIM-0102 dan pembayarannya tidak ada, stok Roti Bakar tetap 3
SELECT COUNT(*) AS jumlah_order FROM mrc_orders WHERE order_no = 'ORD-SIM-0102';
SELECT COUNT(*) AS jumlah_pembayaran FROM mrc_payments WHERE reference_no = 'PAY-SIM-0102';
SELECT sku, product_name, stock FROM mrc_products WHERE sku = 'MKN-SIM-01';
SELECT COUNT(*) AS baris_bermasalah FROM mrc_cek_validasi;
