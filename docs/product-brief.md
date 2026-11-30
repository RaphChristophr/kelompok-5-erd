# Product Brief · wondr Merchant Kasir & Katalog

Ringkasan ide produk kelompok untuk ALP Database Sprint, pelengkap project brief CP1. Nama ide adalah konsep fitur fiktif untuk latihan, bukan produk resmi BNI. Semua data simulasi. Salin yang dipakai ke README repo bagian **Masalah dan pengguna**.

| Ringkasan | Isi |
| --- | --- |
| Tema | E-commerce: Sistem Manajemen & Analisis Transaksi Merchant |
| Produk BNI yang dikembangkan | wondr Merchant (QRIS) |
| Jenis ide | Fitur baru di produk BNI yang sudah ada |
| Awalan tabel | `MRC_` |
| Role | `ADMIN`, `VERIFIKATOR`, `PEMILIK`, `KASIR` |

## Fitur usulan

| Aspek | Isi |
| --- | --- |
| Produk induk | wondr Merchant, layanan BNI untuk pemilik usaha |
| Yang sudah ada | Diluncurkan 21 Agu 2026: registrasi merchant, buka rekening, buat QRIS, pantau transaksi real time, notifikasi, settlement otomatis sampai 5 kali sehari ([BNI](https://www.bni.co.id/id-id/beranda/kabar-bni/berita/articleid/28563/bni-perkuat-layanan-digital-bisnis-lewat-bnidirect-bisnis-dan-wondr-merchant), [TopBusiness](https://www.topbusiness.id/134863/bni-integrasikan-transaksi-dan-pembiayaan-pelaku-usaha-lewat-bnidirect-dan-wondr-merchant.html)) |
| Celah | Katalog produk, stok, dan kasir tidak disebut dalam publikasi peluncuran. Merchant menerima QRIS di satu tempat, tetapi mencatat barang terjual, stok, dan penjualan tunai di tempat lain |
| Fitur usulan | Katalog, stok, dan kasir (POS) di wondr Merchant: checkout QRIS yang langsung mengurangi stok, dan laporan penjualan per produk. Didukung alur pengajuan merchant dengan verifikasi di backoffice |
| Nilai untuk BNI | Transaksi QRIS dan jumlah merchant aktif berpotensi naik, dana penjualan QRIS masuk ke rekening BNI merchant, data penjualan bisa menjadi bahan penilaian pembiayaan |

**Kenapa BNI perlu ini:** bank lain sudah melengkapi aplikasi merchant dengan pencatatan penjualan, katalog, dan stok ([Katadata, 26 Sep 2026](https://katadata.co.id/finansial/keuangan/6ab728399f95b/livin-merchant-kemudahan-jalankan-usaha-dalam-satu-aplikasi)). Tanpa fitur ini, merchant BNI perlu aplikasi lain untuk mengelola usahanya dan wondr Merchant hanya dipakai untuk menerima pembayaran.

## Masalah dan pengguna

Pemilik UMKM dengan satu outlet mencatat penjualan, stok, dan pembayaran secara terpisah. Stok sering selisih dengan catatan, pembayaran yang belum selesai terlewat, penjualan tunai dan QRIS sulit direkap, dan pemilik tidak tahu produk mana yang paling laku.

| Pengguna | Kebutuhan | Aplikasi |
| --- | --- | --- |
| Pemilik | Mengajukan diri sebagai merchant, mengelola katalog, stok, dan kasir, melihat penjualan | Mobile + Web |
| Kasir | Mencatat penjualan, menerima pembayaran tunai atau QRIS | Mobile |
| Verifikator | Memeriksa berkas pengajuan, lalu menyetujui, meminta revisi, atau menolak | Web (backoffice) |
| Admin | Mengelola akun admin, verifikator, dan master data | Web |

Pembeli tidak login. Pembayaran QRIS dari sisi pembeli disimulasikan lewat klien terpisah.

## Fitur MVP

1. Login dengan password dan role `ADMIN`, `VERIFIKATOR`, `PEMILIK`, `KASIR`.
2. Pengajuan merchant: data pemilik dan usaha, unggah berkas, status dan linimasa.
3. Verifikasi di backoffice: setujui, revisi, atau tolak dengan alasan, serta audit log. Persetujuan mengaktifkan QRIS (MID dan NMID).
4. Katalog produk: kategori, harga, stok, riwayat stok, dan peringatan stok menipis.
5. Penjualan di kasir: tunai atau QRIS, dengan isi penjualan, catatan, dan diskon. Stok berkurang dalam satu transaksi.
6. QRIS statis dan dinamis. QRIS dinamis berlaku 15 menit, dengan status `PENDING`, `PAID`, `EXPIRED`.
7. Pembatalan, void, dan refund (dikecualikan dari omzet).
8. Dashboard omzet per tanggal dan metode bayar, serta penjualan per produk per bulan.
