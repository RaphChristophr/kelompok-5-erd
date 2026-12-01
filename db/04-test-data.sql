-- 04 Test data untuk optimasi (Lab sesi 23)
-- Tabel transaksi utama group minimal 5.000 baris (disarankan 50.000) dengan penanda UJI.
-- PENTING: sebar ke banyak parent test (±500 akun/pembeli/kurir untuk test). Hasil test contoh: 6.000 baris di 10 parent
-- membuat optimizer tetap memilih full scan sehingga index tidak terpakai; 50.000 baris di 500 parent -> INDEX RANGE SCAN.
-- Pakai parent test terpisah (kode UJI) supaya laporan data SIM tidak berubah. Semua constraint tetap berlaku.
--
-- Tabel transaksi utama: MRC_ORDERS (50.000 baris di 500 merchant UJI), lengkap dengan MRC_ORDER_ITEMS dan MRC_PAYMENTS
-- supaya MRC_CEK_VALIDASI tetap 0 baris. Penanda UJI: email *.uji@example.com, APP-UJI-, MRC-UJI-, ORD-UJI-, PAY-UJI-.
-- Rentang waktu order UJI: 2025-01-01 s.d. 2026-03-31.

-- 1. Parent test: 500 pemilik -> 500 pengajuan APPROVED -> 500 merchant, masing-masing satu produk
INSERT INTO mrc_app_users (full_name, email, phone, password_hash, role)
SELECT 'Pemilik UJI ' || LPAD(LEVEL, 4, '0'),
       'pemilik' || LPAD(LEVEL, 4, '0') || '.uji@example.com',
       '0899' || LPAD(LEVEL, 8, '0'),
       'HASH-SIMULASI-BUKAN-PASSWORD',
       'PEMILIK'
FROM dual CONNECT BY LEVEL <= 500;

INSERT INTO mrc_merchant_applications (application_no, user_id, owner_name, nik, business_name, business_category,
    business_address, city, bank_account_no, status, reviewed_by, submitted_at, decided_at, created_at)
SELECT 'APP-UJI-' || SUBSTR(u.email, 8, 4),
       u.user_id,
       u.full_name,
       '9' || LPAD(SUBSTR(u.email, 8, 4), 15, '0'),
       'Usaha UJI ' || SUBSTR(u.email, 8, 4),
       'Kafe dan Minuman',
       'Jl. Uji No. ' || TO_NUMBER(SUBSTR(u.email, 8, 4)),
       CASE MOD(TO_NUMBER(SUBSTR(u.email, 8, 4)), 4)
         WHEN 0 THEN 'Jakarta' WHEN 1 THEN 'Bandung' WHEN 2 THEN 'Surabaya' ELSE 'Medan' END,
       '29' || LPAD(SUBSTR(u.email, 8, 4), 8, '0'),
       'APPROVED',
       v.user_id,
       TIMESTAMP '2024-12-01 09:00:00',
       TIMESTAMP '2024-12-02 09:00:00',
       TIMESTAMP '2024-12-01 08:00:00'
FROM mrc_app_users u
CROSS JOIN (SELECT user_id FROM mrc_app_users WHERE email = 'verifikator1.sim@example.com') v
WHERE u.email LIKE 'pemilik%.uji@example.com';

INSERT INTO mrc_merchants (application_id, owner_user_id, mid, nmid, merchant_name, city, qris_static, activated_at)
SELECT a.application_id,
       a.user_id,
       'MRC-UJI-' || SUBSTR(a.application_no, 9),
       'ID9' || LPAD(SUBSTR(a.application_no, 9), 12, '0'),
       a.business_name,
       a.city,
       'SIM-QRIS-STATIS-UJI-' || SUBSTR(a.application_no, 9),
       a.decided_at
FROM mrc_merchant_applications a
WHERE a.application_no LIKE 'APP-UJI-%';

UPDATE mrc_app_users u
  SET merchant_id = (SELECT m.merchant_id FROM mrc_merchants m WHERE m.owner_user_id = u.user_id)
  WHERE u.email LIKE 'pemilik%.uji@example.com';

INSERT INTO mrc_products (merchant_id, sku, product_name, price, stock, low_stock_threshold, created_at)
SELECT m.merchant_id,
       'UJI-PRD-01',
       'Produk UJI ' || SUBSTR(m.mid, 9),
       10000 + MOD(TO_NUMBER(SUBSTR(m.mid, 9)), 10) * 5000,
       1000000,
       10,
       m.activated_at
FROM mrc_merchants m
WHERE m.mid LIKE 'MRC-UJI-%';

-- 2. Baris test di tabel transaksi utama
-- Status dan diskon diambil dari TRUNC(lvl / 500) agar bervariasi di dalam satu merchant
-- (MOD(lvl, 500) menentukan merchant, jadi MOD(lvl, 20) akan selalu sama untuk merchant yang sama).
INSERT INTO mrc_orders (order_no, merchant_id, cashier_id, status, subtotal, discount, total, cancel_reason, paid_at, created_at)
SELECT 'ORD-UJI-' || LPAD(s.lvl, 6, '0'),
       s.merchant_id,
       s.owner_user_id,
       s.status,
       s.subtotal,
       s.discount,
       s.subtotal - s.discount,
       CASE WHEN s.status IN ('CANCELLED', 'VOID', 'REFUNDED') THEN 'Data uji pembatalan' END,
       CASE WHEN s.status IN ('PAID', 'VOID', 'REFUNDED') THEN s.created_at + INTERVAL '2' MINUTE END,
       s.created_at
FROM (
  SELECT n.lvl,
         m.merchant_id,
         m.owner_user_id,
         p.price * (MOD(n.lvl, 3) + 1) AS subtotal,
         CASE WHEN MOD(TRUNC(n.lvl / 500), 10) = 0 THEN p.price * (MOD(n.lvl, 3) + 1) / 10 ELSE 0 END AS discount,
         CASE MOD(TRUNC(n.lvl / 500), 20)
           WHEN 0 THEN 'EXPIRED' WHEN 1 THEN 'CANCELLED' WHEN 2 THEN 'VOID' WHEN 3 THEN 'REFUNDED'
           ELSE 'PAID' END AS status,
         TIMESTAMP '2025-01-01 08:00:00'
           + NUMTODSINTERVAL(MOD(n.lvl * 37, 455), 'DAY')
           + NUMTODSINTERVAL(MOD(n.lvl, 600), 'MINUTE') AS created_at
  FROM (SELECT LEVEL AS lvl FROM dual CONNECT BY LEVEL <= 50000) n
  JOIN mrc_merchants m ON m.mid = 'MRC-UJI-' || LPAD(MOD(n.lvl, 500) + 1, 4, '0')
  JOIN mrc_products p ON p.merchant_id = m.merchant_id
) s;

INSERT INTO mrc_order_items (order_id, product_id, product_name, unit_price, qty, line_total)
SELECT o.order_id, p.product_id, p.product_name, p.price, o.subtotal / p.price, o.subtotal
FROM mrc_orders o
JOIN mrc_products p ON p.merchant_id = o.merchant_id
WHERE o.order_no LIKE 'ORD-UJI-%';

-- Order CANCELLED dibatalkan sebelum bayar sehingga tidak punya pembayaran; order EXPIRED selalu QRIS dinamis
INSERT INTO mrc_payments (order_id, method, amount, reference_no, status, qris_payload,
    cash_received, change_amount, expired_at, paid_at, created_at)
SELECT o.order_id,
       x.method,
       o.total,
       'PAY-UJI-' || SUBSTR(o.order_no, 9),
       CASE WHEN o.status = 'EXPIRED' THEN 'EXPIRED' ELSE 'PAID' END,
       CASE WHEN x.method = 'QRIS_DINAMIS' THEN 'SIM-QRIS-DINAMIS-' || o.order_no END,
       CASE WHEN x.method = 'CASH' THEN CEIL(o.total / 50000) * 50000 END,
       CASE WHEN x.method = 'CASH' THEN CEIL(o.total / 50000) * 50000 - o.total END,
       CASE WHEN x.method = 'QRIS_DINAMIS' THEN o.created_at + INTERVAL '15' MINUTE END,
       o.paid_at,
       o.created_at
FROM mrc_orders o
CROSS APPLY (
  SELECT CASE
           WHEN o.status = 'EXPIRED' THEN 'QRIS_DINAMIS'
           ELSE CASE MOD(o.order_id, 3) WHEN 0 THEN 'CASH' WHEN 1 THEN 'QRIS_STATIS' ELSE 'QRIS_DINAMIS' END
         END AS method
  FROM dual
) x
WHERE o.order_no LIKE 'ORD-UJI-%'
  AND o.status <> 'CANCELLED';

COMMIT;

-- 3. Statistik
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'MRC_APP_USERS');
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'MRC_MERCHANTS');
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'MRC_PRODUCTS');
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'MRC_ORDERS');
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'MRC_ORDER_ITEMS');
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'MRC_PAYMENTS');
END;
/

SELECT 'MRC_ORDERS' AS tabel, COUNT(*) AS baris_uji FROM mrc_orders WHERE order_no LIKE 'ORD-UJI-%'
UNION ALL SELECT 'MRC_ORDER_ITEMS', COUNT(*) FROM mrc_order_items i
  JOIN mrc_orders o ON o.order_id = i.order_id WHERE o.order_no LIKE 'ORD-UJI-%'
UNION ALL SELECT 'MRC_PAYMENTS', COUNT(*) FROM mrc_payments WHERE reference_no LIKE 'PAY-UJI-%';
