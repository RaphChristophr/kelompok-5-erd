-- 02 Data contoh (Lab sesi 22)
-- Minimal 3 baris per tabel, data simulasi saja: kode bertanda SIM, email example.com,
-- password_hash berisi teks placeholder (mis. 'HASH-SIMULASI-BUKAN-PASSWORD').
-- Siapkan juga satu data parent yang sengaja belum punya pasangan (dipakai laporan sesi 23):
--   * MRC-SIM-0003 (Toko Sembako SIM) punya produk tetapi belum punya order.
--   * Kategori 'Bumbu Dapur' di MRC-SIM-0003 belum punya produk.
--   * ORD-SIM-0008 dibatalkan sebelum dibayar sehingga tidak punya pembayaran.
--   * Pengajuan APP-SIM-0004..0006 belum/tidak menjadi merchant.
-- Stok di MRC_PRODUCTS sama dengan stock_after terakhir di MRC_STOCK_MOVEMENTS.
-- Stok hanya berkurang saat order PAID; order PENDING, EXPIRED, CANCELLED tidak menggerakkan stok.

-- =========================================================
-- 1. Pengguna backoffice dan calon pemilik (merchant_id diisi setelah merchant terbentuk)
-- =========================================================
INSERT INTO mrc_app_users (full_name, email, phone, password_hash, role)
  VALUES ('Admin SIM', 'admin.sim@example.com', '081200000001', 'HASH-SIMULASI-BUKAN-PASSWORD', 'ADMIN');
INSERT INTO mrc_app_users (full_name, email, phone, password_hash, role)
  VALUES ('Verifikator Satu SIM', 'verifikator1.sim@example.com', '081200000002', 'HASH-SIMULASI-BUKAN-PASSWORD', 'VERIFIKATOR');
INSERT INTO mrc_app_users (full_name, email, phone, password_hash, role)
  VALUES ('Verifikator Dua SIM', 'verifikator2.sim@example.com', '081200000003', 'HASH-SIMULASI-BUKAN-PASSWORD', 'VERIFIKATOR');
INSERT INTO mrc_app_users (full_name, email, phone, password_hash, role)
  VALUES ('Budi Pemilik SIM', 'pemilik1.sim@example.com', '081200000011', 'HASH-SIMULASI-BUKAN-PASSWORD', 'PEMILIK');
INSERT INTO mrc_app_users (full_name, email, phone, password_hash, role)
  VALUES ('Sari Pemilik SIM', 'pemilik2.sim@example.com', '081200000012', 'HASH-SIMULASI-BUKAN-PASSWORD', 'PEMILIK');
INSERT INTO mrc_app_users (full_name, email, phone, password_hash, role)
  VALUES ('Joko Pemilik SIM', 'pemilik3.sim@example.com', '081200000013', 'HASH-SIMULASI-BUKAN-PASSWORD', 'PEMILIK');
INSERT INTO mrc_app_users (full_name, email, phone, password_hash, role)
  VALUES ('Rina Pemilik SIM', 'pemilik4.sim@example.com', '081200000014', 'HASH-SIMULASI-BUKAN-PASSWORD', 'PEMILIK');
INSERT INTO mrc_app_users (full_name, email, phone, password_hash, role)
  VALUES ('Dewi Pemilik SIM', 'pemilik5.sim@example.com', '081200000015', 'HASH-SIMULASI-BUKAN-PASSWORD', 'PEMILIK');
INSERT INTO mrc_app_users (full_name, email, phone, password_hash, role)
  VALUES ('Agus Pemilik SIM', 'pemilik6.sim@example.com', '081200000016', 'HASH-SIMULASI-BUKAN-PASSWORD', 'PEMILIK');

-- =========================================================
-- 2. Pengajuan merchant: 3 disetujui, 1 menunggu, 1 diminta revisi, 1 ditolak
-- =========================================================
INSERT INTO mrc_merchant_applications (application_no, user_id, owner_name, nik, business_name, business_category,
    business_address, city, bank_account_no, status, reviewed_by, decision_reason, submitted_at, decided_at, created_at)
  VALUES ('APP-SIM-0001', (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik1.sim@example.com'),
    'Budi Pemilik SIM', '3171000000000001', 'Warung Kopi SIM', 'Kafe dan Minuman',
    'Jl. Simulasi No. 1', 'Jakarta', '1900000001', 'APPROVED',
    (SELECT user_id FROM mrc_app_users WHERE email = 'verifikator1.sim@example.com'), NULL,
    TIMESTAMP '2026-11-02 09:00:00', TIMESTAMP '2026-11-03 10:00:00', TIMESTAMP '2026-11-01 20:00:00');
INSERT INTO mrc_merchant_applications (application_no, user_id, owner_name, nik, business_name, business_category,
    business_address, city, bank_account_no, status, reviewed_by, decision_reason, submitted_at, decided_at, created_at)
  VALUES ('APP-SIM-0002', (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik2.sim@example.com'),
    'Sari Pemilik SIM', '3273000000000002', 'Toko Kue SIM', 'Makanan Ringan',
    'Jl. Simulasi No. 2', 'Bandung', '1900000002', 'APPROVED',
    (SELECT user_id FROM mrc_app_users WHERE email = 'verifikator2.sim@example.com'), NULL,
    TIMESTAMP '2026-11-03 08:30:00', TIMESTAMP '2026-11-04 11:00:00', TIMESTAMP '2026-11-03 08:00:00');
INSERT INTO mrc_merchant_applications (application_no, user_id, owner_name, nik, business_name, business_category,
    business_address, city, bank_account_no, status, reviewed_by, decision_reason, submitted_at, decided_at, created_at)
  VALUES ('APP-SIM-0003', (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik3.sim@example.com'),
    'Joko Pemilik SIM', '3578000000000003', 'Toko Sembako SIM', 'Kebutuhan Pokok',
    'Jl. Simulasi No. 3', 'Surabaya', '1900000003', 'APPROVED',
    (SELECT user_id FROM mrc_app_users WHERE email = 'verifikator1.sim@example.com'), NULL,
    TIMESTAMP '2026-11-05 10:00:00', TIMESTAMP '2026-11-06 09:00:00', TIMESTAMP '2026-11-05 09:30:00');
INSERT INTO mrc_merchant_applications (application_no, user_id, owner_name, nik, business_name, business_category,
    business_address, city, bank_account_no, status, reviewed_by, decision_reason, submitted_at, decided_at, created_at)
  VALUES ('APP-SIM-0004', (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik4.sim@example.com'),
    'Rina Pemilik SIM', '3171000000000004', 'Jus Buah SIM', 'Kafe dan Minuman',
    'Jl. Simulasi No. 4', 'Jakarta', '1900000004', 'SUBMITTED',
    NULL, NULL, TIMESTAMP '2026-11-28 14:00:00', NULL, TIMESTAMP '2026-11-28 13:00:00');
INSERT INTO mrc_merchant_applications (application_no, user_id, owner_name, nik, business_name, business_category,
    business_address, city, bank_account_no, status, reviewed_by, decision_reason, submitted_at, decided_at, created_at)
  VALUES ('APP-SIM-0005', (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik5.sim@example.com'),
    'Dewi Pemilik SIM', '3404000000000005', 'Batik Tulis SIM', 'Fashion',
    'Jl. Simulasi No. 5', 'Yogyakarta', '1900000005', 'NEED_REVISION',
    (SELECT user_id FROM mrc_app_users WHERE email = 'verifikator2.sim@example.com'), 'Foto KTP buram, mohon unggah ulang',
    TIMESTAMP '2026-11-20 09:00:00', TIMESTAMP '2026-11-21 13:00:00', TIMESTAMP '2026-11-20 08:00:00');
INSERT INTO mrc_merchant_applications (application_no, user_id, owner_name, nik, business_name, business_category,
    business_address, city, bank_account_no, status, reviewed_by, decision_reason, submitted_at, decided_at, created_at)
  VALUES ('APP-SIM-0006', (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik6.sim@example.com'),
    'Agus Pemilik SIM', '3171000000000006', 'Pulsa Agus SIM', 'Jasa Digital',
    'Jl. Simulasi No. 6', 'Jakarta', '1900000006', 'REJECTED',
    (SELECT user_id FROM mrc_app_users WHERE email = 'verifikator1.sim@example.com'), 'Nama rekening tidak sesuai dengan KTP',
    TIMESTAMP '2026-11-15 10:00:00', TIMESTAMP '2026-11-16 15:00:00', TIMESTAMP '2026-11-15 09:00:00');

-- =========================================================
-- 3. Berkas pengajuan
-- =========================================================
INSERT INTO mrc_application_documents (application_id, doc_type, file_url, uploaded_at)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0001'),
    'KTP', 'sim://docs/APP-SIM-0001/ktp.jpg', TIMESTAMP '2026-11-01 20:10:00');
INSERT INTO mrc_application_documents (application_id, doc_type, file_url, uploaded_at)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0001'),
    'SELFIE_KTP', 'sim://docs/APP-SIM-0001/selfie_ktp.jpg', TIMESTAMP '2026-11-01 20:12:00');
INSERT INTO mrc_application_documents (application_id, doc_type, file_url, uploaded_at)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0001'),
    'FOTO_USAHA', 'sim://docs/APP-SIM-0001/foto_usaha.jpg', TIMESTAMP '2026-11-01 20:15:00');
INSERT INTO mrc_application_documents (application_id, doc_type, file_url, uploaded_at)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0002'),
    'KTP', 'sim://docs/APP-SIM-0002/ktp.jpg', TIMESTAMP '2026-11-03 08:10:00');
INSERT INTO mrc_application_documents (application_id, doc_type, file_url, uploaded_at)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0002'),
    'NIB', 'sim://docs/APP-SIM-0002/nib.pdf', TIMESTAMP '2026-11-03 08:15:00');
INSERT INTO mrc_application_documents (application_id, doc_type, file_url, uploaded_at)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0003'),
    'KTP', 'sim://docs/APP-SIM-0003/ktp.jpg', TIMESTAMP '2026-11-05 09:40:00');
INSERT INTO mrc_application_documents (application_id, doc_type, file_url, uploaded_at)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0004'),
    'KTP', 'sim://docs/APP-SIM-0004/ktp.jpg', TIMESTAMP '2026-11-28 13:20:00');
INSERT INTO mrc_application_documents (application_id, doc_type, file_url, uploaded_at)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0005'),
    'KTP', 'sim://docs/APP-SIM-0005/ktp.jpg', TIMESTAMP '2026-11-20 08:20:00');
INSERT INTO mrc_application_documents (application_id, doc_type, file_url, uploaded_at)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0006'),
    'KTP', 'sim://docs/APP-SIM-0006/ktp.jpg', TIMESTAMP '2026-11-15 09:10:00');

-- =========================================================
-- 4. Audit log status pengajuan
-- =========================================================
INSERT INTO mrc_application_logs (application_id, from_status, to_status, actor_id, note, created_at)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0001'),
    'DRAFT', 'SUBMITTED', (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik1.sim@example.com'),
    'Pengajuan dikirim', TIMESTAMP '2026-11-02 09:00:00');
INSERT INTO mrc_application_logs (application_id, from_status, to_status, actor_id, note, created_at)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0001'),
    'SUBMITTED', 'IN_REVIEW', (SELECT user_id FROM mrc_app_users WHERE email = 'verifikator1.sim@example.com'),
    'Mulai diperiksa', TIMESTAMP '2026-11-03 09:00:00');
INSERT INTO mrc_application_logs (application_id, from_status, to_status, actor_id, note, created_at)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0001'),
    'IN_REVIEW', 'APPROVED', (SELECT user_id FROM mrc_app_users WHERE email = 'verifikator1.sim@example.com'),
    'Berkas lengkap, QRIS diaktifkan', TIMESTAMP '2026-11-03 10:00:00');
INSERT INTO mrc_application_logs (application_id, from_status, to_status, actor_id, note, created_at)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0002'),
    'DRAFT', 'SUBMITTED', (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik2.sim@example.com'),
    'Pengajuan dikirim', TIMESTAMP '2026-11-03 08:30:00');
INSERT INTO mrc_application_logs (application_id, from_status, to_status, actor_id, note, created_at)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0002'),
    'SUBMITTED', 'APPROVED', (SELECT user_id FROM mrc_app_users WHERE email = 'verifikator2.sim@example.com'),
    'Berkas lengkap, QRIS diaktifkan', TIMESTAMP '2026-11-04 11:00:00');
INSERT INTO mrc_application_logs (application_id, from_status, to_status, actor_id, note, created_at)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0003'),
    'SUBMITTED', 'APPROVED', (SELECT user_id FROM mrc_app_users WHERE email = 'verifikator1.sim@example.com'),
    'Berkas lengkap, QRIS diaktifkan', TIMESTAMP '2026-11-06 09:00:00');
INSERT INTO mrc_application_logs (application_id, from_status, to_status, actor_id, note, created_at)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0004'),
    'DRAFT', 'SUBMITTED', (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik4.sim@example.com'),
    'Pengajuan dikirim', TIMESTAMP '2026-11-28 14:00:00');
INSERT INTO mrc_application_logs (application_id, from_status, to_status, actor_id, note, created_at)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0005'),
    'IN_REVIEW', 'NEED_REVISION', (SELECT user_id FROM mrc_app_users WHERE email = 'verifikator2.sim@example.com'),
    'Foto KTP buram, mohon unggah ulang', TIMESTAMP '2026-11-21 13:00:00');
INSERT INTO mrc_application_logs (application_id, from_status, to_status, actor_id, note, created_at)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0006'),
    'IN_REVIEW', 'REJECTED', (SELECT user_id FROM mrc_app_users WHERE email = 'verifikator1.sim@example.com'),
    'Nama rekening tidak sesuai dengan KTP', TIMESTAMP '2026-11-16 15:00:00');

-- =========================================================
-- 5. Merchant aktif dari pengajuan yang disetujui, lalu tautkan pemilik dan tambah kasir
-- =========================================================
INSERT INTO mrc_merchants (application_id, owner_user_id, mid, nmid, merchant_name, city, qris_static, activated_at)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0001'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik1.sim@example.com'),
    'MRC-SIM-0001', 'ID1026110000001', 'Warung Kopi SIM', 'Jakarta',
    '00020101021126570011ID.SIM.QRIS0215MRCSIM000152045814530336058' || '02ID5915WARUNG KOPI SIM6007JAKARTA6304SIM1',
    TIMESTAMP '2026-11-03 10:00:00');
INSERT INTO mrc_merchants (application_id, owner_user_id, mid, nmid, merchant_name, city, qris_static, activated_at)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0002'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik2.sim@example.com'),
    'MRC-SIM-0002', 'ID1026110000002', 'Toko Kue SIM', 'Bandung',
    '00020101021126570011ID.SIM.QRIS0215MRCSIM000252045814530336058' || '02ID5912TOKO KUE SIM6007BANDUNG6304SIM2',
    TIMESTAMP '2026-11-04 11:00:00');
INSERT INTO mrc_merchants (application_id, owner_user_id, mid, nmid, merchant_name, city, qris_static, activated_at)
  VALUES ((SELECT application_id FROM mrc_merchant_applications WHERE application_no = 'APP-SIM-0003'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik3.sim@example.com'),
    'MRC-SIM-0003', 'ID1026110000003', 'Toko Sembako SIM', 'Surabaya',
    '00020101021126570011ID.SIM.QRIS0215MRCSIM000352045411530336058' || '02ID5916TOKO SEMBAKO SIM6008SURABAYA6304SIM3',
    TIMESTAMP '2026-11-06 09:00:00');

UPDATE mrc_app_users SET merchant_id = (SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0001')
  WHERE email = 'pemilik1.sim@example.com';
UPDATE mrc_app_users SET merchant_id = (SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0002')
  WHERE email = 'pemilik2.sim@example.com';
UPDATE mrc_app_users SET merchant_id = (SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0003')
  WHERE email = 'pemilik3.sim@example.com';

INSERT INTO mrc_app_users (merchant_id, full_name, email, phone, password_hash, role)
  VALUES ((SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0001'),
    'Andi Kasir SIM', 'kasir1.sim@example.com', '081200000021', 'HASH-SIMULASI-BUKAN-PASSWORD', 'KASIR');
INSERT INTO mrc_app_users (merchant_id, full_name, email, phone, password_hash, role)
  VALUES ((SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0002'),
    'Citra Kasir SIM', 'kasir2.sim@example.com', '081200000022', 'HASH-SIMULASI-BUKAN-PASSWORD', 'KASIR');
INSERT INTO mrc_app_users (merchant_id, full_name, email, phone, password_hash, role, is_active)
  VALUES ((SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0001'),
    'Eko Kasir SIM', 'kasir3.sim@example.com', '081200000023', 'HASH-SIMULASI-BUKAN-PASSWORD', 'KASIR', 0);

-- =========================================================
-- 6. Kategori dan produk
-- =========================================================
INSERT INTO mrc_categories (merchant_id, category_name)
  VALUES ((SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0001'), 'Minuman');
INSERT INTO mrc_categories (merchant_id, category_name)
  VALUES ((SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0001'), 'Makanan');
INSERT INTO mrc_categories (merchant_id, category_name)
  VALUES ((SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0002'), 'Kue Kering');
INSERT INTO mrc_categories (merchant_id, category_name)
  VALUES ((SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0002'), 'Kue Basah');
INSERT INTO mrc_categories (merchant_id, category_name)
  VALUES ((SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0003'), 'Bahan Pokok');
INSERT INTO mrc_categories (merchant_id, category_name)
  VALUES ((SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0003'), 'Bumbu Dapur');

INSERT INTO mrc_products (merchant_id, category_id, sku, product_name, price, stock, low_stock_threshold, created_at)
  VALUES ((SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0001'),
    (SELECT c.category_id FROM mrc_categories c JOIN mrc_merchants m ON m.merchant_id = c.merchant_id
      WHERE m.mid = 'MRC-SIM-0001' AND c.category_name = 'Minuman'),
    'KOPI-SIM-01', 'Kopi Susu Gula Aren', 18000, 50, 10, TIMESTAMP '2026-11-03 12:00:00');
INSERT INTO mrc_products (merchant_id, category_id, sku, product_name, price, stock, low_stock_threshold, created_at)
  VALUES ((SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0001'),
    (SELECT c.category_id FROM mrc_categories c JOIN mrc_merchants m ON m.merchant_id = c.merchant_id
      WHERE m.mid = 'MRC-SIM-0001' AND c.category_name = 'Minuman'),
    'KOPI-SIM-02', 'Americano', 15000, 42, 10, TIMESTAMP '2026-11-03 12:05:00');
INSERT INTO mrc_products (merchant_id, category_id, sku, product_name, price, stock, low_stock_threshold, created_at)
  VALUES ((SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0001'),
    (SELECT c.category_id FROM mrc_categories c JOIN mrc_merchants m ON m.merchant_id = c.merchant_id
      WHERE m.mid = 'MRC-SIM-0001' AND c.category_name = 'Makanan'),
    'MKN-SIM-01', 'Roti Bakar Cokelat', 20000, 3, 5, TIMESTAMP '2026-11-03 12:10:00');
INSERT INTO mrc_products (merchant_id, category_id, sku, product_name, price, stock, low_stock_threshold, created_at)
  VALUES ((SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0002'),
    (SELECT c.category_id FROM mrc_categories c JOIN mrc_merchants m ON m.merchant_id = c.merchant_id
      WHERE m.mid = 'MRC-SIM-0002' AND c.category_name = 'Kue Kering'),
    'KUE-SIM-01', 'Nastar Toples 500 g', 85000, 12, 5, TIMESTAMP '2026-11-04 13:00:00');
INSERT INTO mrc_products (merchant_id, category_id, sku, product_name, price, stock, low_stock_threshold, created_at)
  VALUES ((SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0002'),
    (SELECT c.category_id FROM mrc_categories c JOIN mrc_merchants m ON m.merchant_id = c.merchant_id
      WHERE m.mid = 'MRC-SIM-0002' AND c.category_name = 'Kue Basah'),
    'KUE-SIM-02', 'Bolu Pandan', 45000, 8, 3, TIMESTAMP '2026-11-04 13:05:00');
INSERT INTO mrc_products (merchant_id, category_id, sku, product_name, price, stock, low_stock_threshold, created_at)
  VALUES ((SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0003'),
    (SELECT c.category_id FROM mrc_categories c JOIN mrc_merchants m ON m.merchant_id = c.merchant_id
      WHERE m.mid = 'MRC-SIM-0003' AND c.category_name = 'Bahan Pokok'),
    'SBK-SIM-01', 'Beras Premium 5 kg', 75000, 20, 5, TIMESTAMP '2026-11-06 10:00:00');
INSERT INTO mrc_products (merchant_id, category_id, sku, product_name, price, stock, low_stock_threshold, created_at)
  VALUES ((SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0003'),
    (SELECT c.category_id FROM mrc_categories c JOIN mrc_merchants m ON m.merchant_id = c.merchant_id
      WHERE m.mid = 'MRC-SIM-0003' AND c.category_name = 'Bahan Pokok'),
    'SBK-SIM-02', 'Minyak Goreng 1 L', 18000, 30, 10, TIMESTAMP '2026-11-06 10:05:00');

-- =========================================================
-- 7. Penjualan: tunai, QRIS statis, QRIS dinamis, kedaluwarsa, void, refund, batal, menunggu
-- =========================================================
INSERT INTO mrc_orders (order_no, merchant_id, cashier_id, status, subtotal, discount, total, note, cancel_reason, paid_at, created_at)
  VALUES ('ORD-SIM-0001', (SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0001'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'kasir1.sim@example.com'),
    'PAID', 56000, 6000, 50000, 'Gula sedikit', NULL, TIMESTAMP '2026-11-10 08:15:00', TIMESTAMP '2026-11-10 08:14:00');
INSERT INTO mrc_orders (order_no, merchant_id, cashier_id, status, subtotal, discount, total, note, cancel_reason, paid_at, created_at)
  VALUES ('ORD-SIM-0002', (SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0001'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'kasir1.sim@example.com'),
    'PAID', 45000, 0, 45000, NULL, NULL, TIMESTAMP '2026-11-10 09:03:00', TIMESTAMP '2026-11-10 09:00:00');
INSERT INTO mrc_orders (order_no, merchant_id, cashier_id, status, subtotal, discount, total, note, cancel_reason, paid_at, created_at)
  VALUES ('ORD-SIM-0003', (SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0001'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'kasir1.sim@example.com'),
    'EXPIRED', 18000, 0, 18000, NULL, NULL, NULL, TIMESTAMP '2026-11-12 10:00:00');
INSERT INTO mrc_orders (order_no, merchant_id, cashier_id, status, subtotal, discount, total, note, cancel_reason, paid_at, created_at)
  VALUES ('ORD-SIM-0004', (SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0001'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik1.sim@example.com'),
    'VOID', 18000, 0, 18000, NULL, 'Salah input produk', TIMESTAMP '2026-11-12 11:00:00', TIMESTAMP '2026-11-12 10:59:00');
INSERT INTO mrc_orders (order_no, merchant_id, cashier_id, status, subtotal, discount, total, note, cancel_reason, paid_at, created_at)
  VALUES ('ORD-SIM-0005', (SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0002'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'kasir2.sim@example.com'),
    'PAID', 175000, 17500, 157500, 'Diskon pelanggan tetap 10%', NULL, TIMESTAMP '2026-11-15 14:02:00', TIMESTAMP '2026-11-15 14:00:00');
INSERT INTO mrc_orders (order_no, merchant_id, cashier_id, status, subtotal, discount, total, note, cancel_reason, paid_at, created_at)
  VALUES ('ORD-SIM-0006', (SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0002'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'kasir2.sim@example.com'),
    'REFUNDED', 85000, 0, 85000, NULL, 'Toples pecah, dana dikembalikan', TIMESTAMP '2026-11-16 15:05:00', TIMESTAMP '2026-11-16 15:00:00');
INSERT INTO mrc_orders (order_no, merchant_id, cashier_id, status, subtotal, discount, total, note, cancel_reason, paid_at, created_at)
  VALUES ('ORD-SIM-0007', (SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0001'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'kasir1.sim@example.com'),
    'PENDING', 15000, 0, 15000, 'Bungkus', NULL, NULL, TIMESTAMP '2026-11-30 09:00:00');
INSERT INTO mrc_orders (order_no, merchant_id, cashier_id, status, subtotal, discount, total, note, cancel_reason, paid_at, created_at)
  VALUES ('ORD-SIM-0008', (SELECT merchant_id FROM mrc_merchants WHERE mid = 'MRC-SIM-0002'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'kasir2.sim@example.com'),
    'CANCELLED', 45000, 0, 45000, NULL, 'Pembeli batal sebelum bayar', NULL, TIMESTAMP '2026-11-20 16:00:00');

INSERT INTO mrc_order_items (order_id, product_id, product_name, unit_price, qty, line_total)
  VALUES ((SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0001'),
    (SELECT product_id FROM mrc_products WHERE sku = 'KOPI-SIM-01'), 'Kopi Susu Gula Aren', 18000, 2, 36000);
INSERT INTO mrc_order_items (order_id, product_id, product_name, unit_price, qty, line_total)
  VALUES ((SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0001'),
    (SELECT product_id FROM mrc_products WHERE sku = 'MKN-SIM-01'), 'Roti Bakar Cokelat', 20000, 1, 20000);
INSERT INTO mrc_order_items (order_id, product_id, product_name, unit_price, qty, line_total)
  VALUES ((SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0002'),
    (SELECT product_id FROM mrc_products WHERE sku = 'KOPI-SIM-02'), 'Americano', 15000, 3, 45000);
INSERT INTO mrc_order_items (order_id, product_id, product_name, unit_price, qty, line_total)
  VALUES ((SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0003'),
    (SELECT product_id FROM mrc_products WHERE sku = 'KOPI-SIM-01'), 'Kopi Susu Gula Aren', 18000, 1, 18000);
INSERT INTO mrc_order_items (order_id, product_id, product_name, unit_price, qty, line_total)
  VALUES ((SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0004'),
    (SELECT product_id FROM mrc_products WHERE sku = 'KOPI-SIM-01'), 'Kopi Susu Gula Aren', 18000, 1, 18000);
INSERT INTO mrc_order_items (order_id, product_id, product_name, unit_price, qty, line_total)
  VALUES ((SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0005'),
    (SELECT product_id FROM mrc_products WHERE sku = 'KUE-SIM-01'), 'Nastar Toples 500 g', 85000, 1, 85000);
INSERT INTO mrc_order_items (order_id, product_id, product_name, unit_price, qty, line_total)
  VALUES ((SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0005'),
    (SELECT product_id FROM mrc_products WHERE sku = 'KUE-SIM-02'), 'Bolu Pandan', 45000, 2, 90000);
INSERT INTO mrc_order_items (order_id, product_id, product_name, unit_price, qty, line_total)
  VALUES ((SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0006'),
    (SELECT product_id FROM mrc_products WHERE sku = 'KUE-SIM-01'), 'Nastar Toples 500 g', 85000, 1, 85000);
INSERT INTO mrc_order_items (order_id, product_id, product_name, unit_price, qty, line_total)
  VALUES ((SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0007'),
    (SELECT product_id FROM mrc_products WHERE sku = 'KOPI-SIM-02'), 'Americano', 15000, 1, 15000);
INSERT INTO mrc_order_items (order_id, product_id, product_name, unit_price, qty, line_total)
  VALUES ((SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0008'),
    (SELECT product_id FROM mrc_products WHERE sku = 'KUE-SIM-02'), 'Bolu Pandan', 45000, 1, 45000);

-- Satu pembayaran per order; ORD-SIM-0008 sengaja tanpa pembayaran
INSERT INTO mrc_payments (order_id, method, amount, reference_no, status, qris_payload, cash_received, change_amount, expired_at, paid_at, created_at)
  VALUES ((SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0001'),
    'CASH', 50000, 'PAY-SIM-0001', 'PAID', NULL, 100000, 50000, NULL,
    TIMESTAMP '2026-11-10 08:15:00', TIMESTAMP '2026-11-10 08:15:00');
INSERT INTO mrc_payments (order_id, method, amount, reference_no, status, qris_payload, cash_received, change_amount, expired_at, paid_at, created_at)
  VALUES ((SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0002'),
    'QRIS_DINAMIS', 45000, 'PAY-SIM-0002', 'PAID', '000201010212SIM-DINAMIS-ORD-SIM-0002-45000', NULL, NULL,
    TIMESTAMP '2026-11-10 09:15:00', TIMESTAMP '2026-11-10 09:03:00', TIMESTAMP '2026-11-10 09:00:00');
INSERT INTO mrc_payments (order_id, method, amount, reference_no, status, qris_payload, cash_received, change_amount, expired_at, paid_at, created_at)
  VALUES ((SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0003'),
    'QRIS_DINAMIS', 18000, 'PAY-SIM-0003', 'EXPIRED', '000201010212SIM-DINAMIS-ORD-SIM-0003-18000', NULL, NULL,
    TIMESTAMP '2026-11-12 10:15:00', NULL, TIMESTAMP '2026-11-12 10:00:00');
INSERT INTO mrc_payments (order_id, method, amount, reference_no, status, qris_payload, cash_received, change_amount, expired_at, paid_at, created_at)
  VALUES ((SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0004'),
    'CASH', 18000, 'PAY-SIM-0004', 'PAID', NULL, 20000, 2000, NULL,
    TIMESTAMP '2026-11-12 11:00:00', TIMESTAMP '2026-11-12 11:00:00');
INSERT INTO mrc_payments (order_id, method, amount, reference_no, status, qris_payload, cash_received, change_amount, expired_at, paid_at, created_at)
  VALUES ((SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0005'),
    'QRIS_STATIS', 157500, 'PAY-SIM-0005', 'PAID', NULL, NULL, NULL, NULL,
    TIMESTAMP '2026-11-15 14:02:00', TIMESTAMP '2026-11-15 14:00:00');
INSERT INTO mrc_payments (order_id, method, amount, reference_no, status, qris_payload, cash_received, change_amount, expired_at, paid_at, created_at)
  VALUES ((SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0006'),
    'QRIS_DINAMIS', 85000, 'PAY-SIM-0006', 'PAID', '000201010212SIM-DINAMIS-ORD-SIM-0006-85000', NULL, NULL,
    TIMESTAMP '2026-11-16 15:15:00', TIMESTAMP '2026-11-16 15:05:00', TIMESTAMP '2026-11-16 15:00:00');
INSERT INTO mrc_payments (order_id, method, amount, reference_no, status, qris_payload, cash_received, change_amount, expired_at, paid_at, created_at)
  VALUES ((SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0007'),
    'QRIS_DINAMIS', 15000, 'PAY-SIM-0007', 'PENDING', '000201010212SIM-DINAMIS-ORD-SIM-0007-15000', NULL, NULL,
    TIMESTAMP '2026-11-30 09:15:00', NULL, TIMESTAMP '2026-11-30 09:00:00');

-- =========================================================
-- 8. Riwayat stok (urut waktu per produk, stock_after berantai)
-- =========================================================
-- KOPI-SIM-01: 0 -> 60 -> 58 -> 57 -> 58 -> 50
INSERT INTO mrc_stock_movements (product_id, order_id, actor_id, movement_type, qty_change, stock_after, note, created_at)
  VALUES ((SELECT product_id FROM mrc_products WHERE sku = 'KOPI-SIM-01'), NULL,
    (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik1.sim@example.com'),
    'IN', 60, 60, 'Stok awal', TIMESTAMP '2026-11-03 12:00:00');
INSERT INTO mrc_stock_movements (product_id, order_id, actor_id, movement_type, qty_change, stock_after, note, created_at)
  VALUES ((SELECT product_id FROM mrc_products WHERE sku = 'KOPI-SIM-01'),
    (SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0001'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'kasir1.sim@example.com'),
    'SALE', -2, 58, NULL, TIMESTAMP '2026-11-10 08:15:00');
INSERT INTO mrc_stock_movements (product_id, order_id, actor_id, movement_type, qty_change, stock_after, note, created_at)
  VALUES ((SELECT product_id FROM mrc_products WHERE sku = 'KOPI-SIM-01'),
    (SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0004'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik1.sim@example.com'),
    'SALE', -1, 57, NULL, TIMESTAMP '2026-11-12 11:00:00');
INSERT INTO mrc_stock_movements (product_id, order_id, actor_id, movement_type, qty_change, stock_after, note, created_at)
  VALUES ((SELECT product_id FROM mrc_products WHERE sku = 'KOPI-SIM-01'),
    (SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0004'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik1.sim@example.com'),
    'RETURN', 1, 58, 'Void: salah input produk', TIMESTAMP '2026-11-12 11:05:00');
INSERT INTO mrc_stock_movements (product_id, order_id, actor_id, movement_type, qty_change, stock_after, note, created_at)
  VALUES ((SELECT product_id FROM mrc_products WHERE sku = 'KOPI-SIM-01'), NULL,
    (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik1.sim@example.com'),
    'ADJUSTMENT', -8, 50, 'Stock opname: susu kedaluwarsa', TIMESTAMP '2026-11-25 21:00:00');
-- KOPI-SIM-02: 0 -> 45 -> 42
INSERT INTO mrc_stock_movements (product_id, order_id, actor_id, movement_type, qty_change, stock_after, note, created_at)
  VALUES ((SELECT product_id FROM mrc_products WHERE sku = 'KOPI-SIM-02'), NULL,
    (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik1.sim@example.com'),
    'IN', 45, 45, 'Stok awal', TIMESTAMP '2026-11-03 12:05:00');
INSERT INTO mrc_stock_movements (product_id, order_id, actor_id, movement_type, qty_change, stock_after, note, created_at)
  VALUES ((SELECT product_id FROM mrc_products WHERE sku = 'KOPI-SIM-02'),
    (SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0002'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'kasir1.sim@example.com'),
    'SALE', -3, 42, NULL, TIMESTAMP '2026-11-10 09:03:00');
-- MKN-SIM-01: 0 -> 4 -> 3 (di bawah batas 5, memicu peringatan stok menipis)
INSERT INTO mrc_stock_movements (product_id, order_id, actor_id, movement_type, qty_change, stock_after, note, created_at)
  VALUES ((SELECT product_id FROM mrc_products WHERE sku = 'MKN-SIM-01'), NULL,
    (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik1.sim@example.com'),
    'IN', 4, 4, 'Stok awal', TIMESTAMP '2026-11-03 12:10:00');
INSERT INTO mrc_stock_movements (product_id, order_id, actor_id, movement_type, qty_change, stock_after, note, created_at)
  VALUES ((SELECT product_id FROM mrc_products WHERE sku = 'MKN-SIM-01'),
    (SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0001'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'kasir1.sim@example.com'),
    'SALE', -1, 3, NULL, TIMESTAMP '2026-11-10 08:15:00');
-- KUE-SIM-01: 0 -> 15 -> 14 -> 13 -> 14 -> 12
INSERT INTO mrc_stock_movements (product_id, order_id, actor_id, movement_type, qty_change, stock_after, note, created_at)
  VALUES ((SELECT product_id FROM mrc_products WHERE sku = 'KUE-SIM-01'), NULL,
    (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik2.sim@example.com'),
    'IN', 15, 15, 'Stok awal', TIMESTAMP '2026-11-04 13:00:00');
INSERT INTO mrc_stock_movements (product_id, order_id, actor_id, movement_type, qty_change, stock_after, note, created_at)
  VALUES ((SELECT product_id FROM mrc_products WHERE sku = 'KUE-SIM-01'),
    (SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0005'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'kasir2.sim@example.com'),
    'SALE', -1, 14, NULL, TIMESTAMP '2026-11-15 14:02:00');
INSERT INTO mrc_stock_movements (product_id, order_id, actor_id, movement_type, qty_change, stock_after, note, created_at)
  VALUES ((SELECT product_id FROM mrc_products WHERE sku = 'KUE-SIM-01'),
    (SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0006'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'kasir2.sim@example.com'),
    'SALE', -1, 13, NULL, TIMESTAMP '2026-11-16 15:05:00');
INSERT INTO mrc_stock_movements (product_id, order_id, actor_id, movement_type, qty_change, stock_after, note, created_at)
  VALUES ((SELECT product_id FROM mrc_products WHERE sku = 'KUE-SIM-01'),
    (SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0006'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik2.sim@example.com'),
    'RETURN', 1, 14, 'Refund: toples pecah', TIMESTAMP '2026-11-16 17:00:00');
INSERT INTO mrc_stock_movements (product_id, order_id, actor_id, movement_type, qty_change, stock_after, note, created_at)
  VALUES ((SELECT product_id FROM mrc_products WHERE sku = 'KUE-SIM-01'), NULL,
    (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik2.sim@example.com'),
    'ADJUSTMENT', -2, 12, 'Toples retur rusak dibuang', TIMESTAMP '2026-11-17 09:00:00');
-- KUE-SIM-02: 0 -> 10 -> 8
INSERT INTO mrc_stock_movements (product_id, order_id, actor_id, movement_type, qty_change, stock_after, note, created_at)
  VALUES ((SELECT product_id FROM mrc_products WHERE sku = 'KUE-SIM-02'), NULL,
    (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik2.sim@example.com'),
    'IN', 10, 10, 'Stok awal', TIMESTAMP '2026-11-04 13:05:00');
INSERT INTO mrc_stock_movements (product_id, order_id, actor_id, movement_type, qty_change, stock_after, note, created_at)
  VALUES ((SELECT product_id FROM mrc_products WHERE sku = 'KUE-SIM-02'),
    (SELECT order_id FROM mrc_orders WHERE order_no = 'ORD-SIM-0005'),
    (SELECT user_id FROM mrc_app_users WHERE email = 'kasir2.sim@example.com'),
    'SALE', -2, 8, NULL, TIMESTAMP '2026-11-15 14:02:00');
-- SBK-SIM-01, SBK-SIM-02: hanya stok awal (merchant belum punya penjualan)
INSERT INTO mrc_stock_movements (product_id, order_id, actor_id, movement_type, qty_change, stock_after, note, created_at)
  VALUES ((SELECT product_id FROM mrc_products WHERE sku = 'SBK-SIM-01'), NULL,
    (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik3.sim@example.com'),
    'IN', 20, 20, 'Stok awal', TIMESTAMP '2026-11-06 10:00:00');
INSERT INTO mrc_stock_movements (product_id, order_id, actor_id, movement_type, qty_change, stock_after, note, created_at)
  VALUES ((SELECT product_id FROM mrc_products WHERE sku = 'SBK-SIM-02'), NULL,
    (SELECT user_id FROM mrc_app_users WHERE email = 'pemilik3.sim@example.com'),
    'IN', 30, 30, 'Stok awal', TIMESTAMP '2026-11-06 10:05:00');

COMMIT;