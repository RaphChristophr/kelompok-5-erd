# Perubahan dari Starter

Lab 21 · catatan perubahan ERD group terhadap ERD starter ide dari instruktur. Satu baris per perubahan: tabel atau kolom yang ditambah, diubah, atau dihapus, dan alasannya (fitur MVP yang membutuhkan). ERD dan data dictionary harus sudah mengikuti setiap perubahan di sini.

| Perubahan | Alasan (fitur MVP) |
| --- | --- |
| Menggabungkan konsep Merchant POS (Starter Ide 1) dan Merchant Store (Starter Ide 2) menjadi satu sistem Merchant Kasir & Katalog dengan prefix tabel `MRC_`. | Mengintegrasikan pengelolaan merchant, katalog produk, kasir, pembayaran, dan stok dalam satu MVP yang berfokus pada operasional merchant. |
| Menghapus konsep multi-outlet (`POS_OUTLETS`) dan pengelolaan stok per outlet (`POS_OUTLET_STOCKS`). | MVP berfokus pada operasional satu merchant tanpa pengelolaan cabang dan stok per outlet. |
| Menghapus konsep shift kasir (`POS_SHIFTS`). | MVP tidak memerlukan pencatatan pembukaan, penutupan, dan saldo kas berdasarkan shift. |
| Menghapus konsep settlement QRIS (`POS_SETTLEMENTS`). | MVP hanya mencatat transaksi dan status pembayaran, tanpa pengelolaan batch settlement ke rekening merchant. |
| Menghapus konsep marketplace multi-seller, buyer, dan pesanan marketplace (`MKT_SELLERS`, `MKT_BUYERS`, `MKT_ORDERS`, `MKT_ORDER_ITEMS`). | MVP bukan marketplace yang mempertemukan banyak penjual dan pembeli, melainkan sistem kasir dan katalog untuk merchant. |
| Mengubah tabel pengguna menjadi `MRC_APP_USERS` dengan role `ADMIN`, `VERIFIKATOR`, `PEMILIK`, dan `KASIR`. | Mendukung akses admin, verifikasi pengajuan merchant, pemilik merchant, dan kasir dalam satu sistem. |
| Menambahkan `MRC_MERCHANT_APPLICATIONS`. | Mendukung pendaftaran merchant, pengumpulan data usaha, serta proses verifikasi dan persetujuan merchant. |
| Menambahkan `MRC_APPLICATION_DOCUMENTS`. | Mendukung unggah dan pengelolaan dokumen persyaratan merchant, termasuk dokumen yang perlu diperbaiki saat revisi. |
| Menambahkan `MRC_APPLICATION_LOGS`. | Mendukung histori perubahan status pengajuan dan audit aktivitas verifikator. |
| Mengubah entitas merchant menjadi `MRC_MERCHANTS` yang hanya terbentuk dari pengajuan yang disetujui, serta menyimpan MID, NMID, dan QRIS statis. | Mendukung aktivasi merchant setelah verifikasi serta identitas merchant dan QRIS statis. |
| Menambahkan `MRC_CATEGORIES`. | Mendukung pengelompokan katalog produk berdasarkan kategori milik merchant. |
| Mengubah pengelolaan produk menjadi `MRC_PRODUCTS`, dengan SKU, kategori, harga, stok, dan batas stok minimum. | Mendukung katalog produk, pengelolaan stok, serta peringatan stok menipis. |
| Mengubah transaksi menjadi `MRC_ORDERS` dan `MRC_ORDER_ITEMS`. | Mendukung transaksi kasir dengan pencatatan item, harga saat transaksi, diskon, total, catatan, serta status transaksi. |
| Mengubah pembayaran menjadi `MRC_PAYMENTS` dengan metode `CASH`, `QRIS_STATIS`, dan `QRIS_DINAMIS`. | Mendukung pembayaran tunai dan QRIS, termasuk QRIS dinamis dengan status pending dan expired. |
| Menambahkan `MRC_STOCK_MOVEMENTS`. | Mendukung histori perubahan stok akibat stok masuk, penjualan, pengembalian karena void/refund, dan penyesuaian stok. |
