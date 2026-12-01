-- 07 Index untuk query utama + bukti plan (Lab sesi 23)
-- Index composite: kolom filter "=" dulu, kolom rentang (waktu) sesudahnya.
-- Query utama (mrc_query_utama): mrc_orders WHERE merchant_id = :merchant AND created_at dalam satu bulan.
-- Tanpa index, Oracle membaca seluruh 50.000+ baris MRC_ORDERS (TABLE ACCESS FULL) karena FK merchant_id tidak otomatis di-index.

DROP INDEX IF EXISTS mrc_idx_orders_merchant_created;
DROP INDEX IF EXISTS mrc_idx_stock_product_created;
DROP INDEX IF EXISTS mrc_idx_app_status_submitted;

-- Sebelum index
EXPLAIN PLAN SET STATEMENT_ID = 'MRC_SEBELUM' FOR SELECT * FROM mrc_query_utama;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'MRC_SEBELUM', 'BASIC +COST +ROWS'));

CREATE INDEX mrc_idx_orders_merchant_created ON mrc_orders (merchant_id, created_at);

-- Sesudah index: harapannya INDEX RANGE SCAN pada mrc_idx_orders_merchant_created
EXPLAIN PLAN SET STATEMENT_ID = 'MRC_SESUDAH' FOR SELECT * FROM mrc_query_utama;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'MRC_SESUDAH', 'BASIC +COST +ROWS'));

-- Index pendukung fitur lain
-- Riwayat stok per produk, urut waktu (Fitur MVP 4)
CREATE INDEX mrc_idx_stock_product_created ON mrc_stock_movements (product_id, created_at);
-- Antrean verifikasi backoffice: pengajuan SUBMITTED terlama dulu (Fitur MVP 3)
CREATE INDEX mrc_idx_app_status_submitted ON mrc_merchant_applications (status, submitted_at);

DELETE FROM plan_table WHERE statement_id IN ('MRC_SEBELUM', 'MRC_SESUDAH');
COMMIT;
