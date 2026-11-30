-- 03 Test invalid input (Lab sesi 22)
-- Minimal 3 perintah yang HARUS ditolak database. Tulis kode ORA dan nama constraint yang seharusnya muncul.
-- Tidak dipanggil 00-run-all.sql. Jalankan terpisah dengan F5 setelah 00-run-all.sql.
-- Setiap perintah memakai data dari 02-seed.sql dan sengaja melanggar tepat satu constraint,
-- sehingga constraint yang muncul di pesan error pasti yang dimaksud.

WHENEVER SQLERROR CONTINUE

-- =========================================================
-- A. Pengguna dan pengajuan merchant
-- =========================================================

-- 1. Email akun tidak boleh dipakai dua kali. Expected: ORA-00001 (uq_mrc_app_users_email)
INSERT INTO mrc_app_users (full_name, email, phone, password_hash, role)
  VALUES ('Admin Ganda SIM', 'admin.sim@example.com', '081299999999', 'HASH-SIMULASI-BUKAN-PASSWORD', 'ADMIN');

-- 2. Kasir wajib terikat ke satu merchant. Expected: ORA-02290 (ck_mrc_app_users_merchant)
UPDATE mrc_app_users SET merchant_id = NULL
  WHERE email = 'kasir1.sim@example.com';

-- 3. NIK harus tepat 16 digit angka. Expected: ORA-02290 (ck_mrc_merchant_applications_nik)
UPDATE mrc_merchant_applications SET nik = '12345ABC'
  WHERE application_no = 'APP-SIM-0004';

-- 4. Verifikator tidak boleh menolak tanpa alasan. Expected: ORA-02290 (ck_mrc_merchant_applications_decision)
UPDATE mrc_merchant_applications
  SET status = 'REJECTED',
      reviewed_by = (SELECT user_id FROM mrc_app_users WHERE email = 'verifikator1.sim@example.com'),
      decided_at = SYSTIMESTAMP
  WHERE application_no = 'APP-SIM-0004';

-- 5. Satu pengajuan hanya punya satu berkas per jenis. Expected: ORA-00001 (uq_mrc_application_documents_type)
INSERT INTO mrc_application_documents (application_id, doc_type, file_url)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0001'),
    'KTP', 'sim://docs/APP-SIM-0001/ktp-ganda.jpg');

-- =========================================================
-- B. Katalog dan stok
-- =========================================================

-- 6. Harga produk tidak boleh negatif. Expected: ORA-02290 (ck_mrc_products_price)
UPDATE mrc_products SET price = -1000
  WHERE sku = 'KOPI-SIM-01';

-- 7. Stok tidak boleh minus (menjual melebihi stok). Expected: ORA-02290 (ck_mrc_products_stock)
UPDATE mrc_products SET stock = stock - 100
  WHERE sku = 'MKN-SIM-01';

-- 8. SKU unik dalam satu merchant. Expected: ORA-00001 (uq_mrc_products_sku)
INSERT INTO mrc_products (merchant_id, sku, product_name, price)
  VALUES ((SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0001'),
    'KOPI-SIM-01', 'Kopi Susu Duplikat', 10000);

-- 9. Riwayat SALE harus mengurangi stok, bukan menambah. Expected: ORA-02290 (ck_mrc_stock_movements_dir)
INSERT INTO mrc_stock_movements (product_id, order_id, actor_id, movement_type, qty_change, stock_after)
  VALUES ((SELECT product_id FROM mrc_products WHERE sku = 'KUE-SIM-02'),
    (SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0005'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'kasir2.sim@example.com'),
    'SALE', 2, 10);

-- 10. Kategori yang masih dipakai produk tidak boleh dihapus. Expected: ORA-02292 (fk_mrc_products_category)
DELETE FROM mrc_categories
  WHERE category_name = 'Kue Basah'
    AND merchant_id = (SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0002');

-- =========================================================
-- C. Penjualan dan pembayaran
-- =========================================================

-- 11. Order harus milik merchant yang ada. Expected: ORA-02291 (fk_mrc_orders_merchant)
INSERT INTO mrc_orders (order_no, merchant_id, cashier_id, subtotal, total)
  VALUES ('ORD-SIM-9001', 999999,
    (SELECT user_id FROM mrc_app_users WHERE email = 'kasir1.sim@example.com'), 10000, 10000);

-- 12. Diskon tidak boleh melebihi subtotal (total ikut disesuaikan agar hanya aturan diskon yang dilanggar).
--     Expected: ORA-02290 (ck_mrc_orders_discount)
UPDATE mrc_orders SET discount = 60000, total = -4000
  WHERE order_no = 'ORD-SIM-0001';

-- 13. Total harus sama dengan subtotal - diskon. Expected: ORA-02290 (ck_mrc_orders_total)
UPDATE mrc_orders SET total = 40000
  WHERE order_no = 'ORD-SIM-0002';

-- 14. Void wajib mencantumkan alasan. Expected: ORA-02290 (ck_mrc_orders_cancel)
UPDATE mrc_orders SET status = 'VOID'
  WHERE order_no = 'ORD-SIM-0002';

-- 15. Total baris = harga satuan x qty. Expected: ORA-02290 (ck_mrc_order_items_line)
UPDATE mrc_order_items SET line_total = 1
  WHERE order_id = (SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0002');

-- 16. Uang tunai yang diterima tidak boleh kurang dari tagihan. Expected: ORA-02290 (ck_mrc_payments_cash)
UPDATE mrc_payments SET cash_received = 40000, change_amount = -10000
  WHERE reference_no = 'PAY-SIM-0001';

-- 17. Satu order hanya punya satu pembayaran. Expected: ORA-00001 (uq_mrc_payments_order)
INSERT INTO mrc_payments (order_id, method, amount, reference_no, status)
  VALUES ((SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0001'),
    'QRIS_STATIS', 50000, 'PAY-SIM-9001', 'PAID');

-- 18. QRIS dinamis wajib punya batas waktu 15 menit. Expected: ORA-02290 (ck_mrc_payments_dinamis)
INSERT INTO mrc_payments (order_id, method, amount, reference_no, status, qris_payload)
  VALUES ((SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0008'),
    'QRIS_DINAMIS', 45000, 'PAY-SIM-9002', 'PENDING', '000201010212SIM-DINAMIS-ORD-SIM-0008-45000');

ROLLBACK;