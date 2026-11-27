# HPP Pintar — Aplikasi Menghitung HPP Penjualan

Aplikasi kalkulator HPP (Harga Pokok Penjualan) dengan tampilan dashboard,
wizard tambah produk multi-langkah, dan halaman analitik dengan grafik.
Didesain dari nol (nama, warna, kode) — bukan hasil salin dari aplikasi
manapun, hanya terinspirasi kebutuhan fitur untuk usaha kecil/UMKM.

## Tema Visual

Warna dibuat **sangat berbeda** dari referensi (yang navy/biru gelap):
di sini pakai **Ungu Tua (`#5B21B6`) + Amber/Oranye (`#F59E0B`) + Putih**,
kesan modern dan energik.

## Fitur

### 1. Dashboard (halaman utama)
- Sapaan otomatis sesuai jam (Selamat Pagi/Siang/Sore/Malam)
- Kartu "Ringkasan Bisnis" — jumlah kalkulasi bulan ini, status aktif
- Mini statistik: jumlah Produk & jumlah Bahan
- Akses cepat 4 menu: Bahan, Produk, Hitung, Riwayat
- Daftar "Aktivitas Terakhir" (4 kalkulasi terbaru)

### 2. Bahan Baku
- Data master bahan baku (nama, harga per satuan, satuan)
- Statistik total bahan & total nilai bahan
- Cari, tambah, edit, hapus

### 3. Tambah Produk (Wizard 3 Langkah)
- **Langkah 1 — Info Dasar**: nama produk, kategori, target produksi & satuan
- **Langkah 2 — Bahan & Pemakaian**: pilih bahan dari katalog + jumlah pakai
- **Langkah 3 — Biaya & Margin**: biaya tambahan (tenaga kerja, gas, dll)
  + slider target margin (%) + pratinjau hasil otomatis

### 4. Daftar Produk
- Filter kategori (chip: Semua, Makanan, Minuman, dst)
- Kartu produk menampilkan Harga Final, Margin, Modal (HPP), Laba

### 5. Detail Produk
- Ringkasan keuangan lengkap: HPP, Harga Dasar, Harga Final, Profit, Margin
- Tambah biaya tambahan langsung dari sini
- Rincian bahan yang dipakai
- Hapus produk

### 6. Analitik
- Filter rentang waktu: 7/30/90 hari terakhir
- Kartu statistik: Total Revenue, Total Cost, Total Profit, Avg Margin
- Total jumlah perhitungan
- **Grafik tren profit** per hari (line chart, pakai package `fl_chart`)

### 7. Riwayat
- Log semua kalkulasi produk yang pernah disimpan, bisa dihapus per item

Semua data tersimpan **lokal di HP** (SharedPreferences) — tidak butuh internet.

## Rumus Perhitungan (untuk dijelaskan pas presentasi)

- **Biaya per bahan** = Harga per satuan × Jumlah dipakai
- **Modal Total** = Total Biaya Bahan + Total Biaya Tambahan
- **HPP per unit** = Modal Total ÷ Target Produksi
- **Harga Dasar** = HPP ÷ (1 − Target Margin%)
- **Harga Final** = Harga Dasar dibulatkan ke atas ke kelipatan Rp 100
- **Profit Bersih** = Harga Final − HPP
- **Margin Final (%)** = (Profit Bersih ÷ Harga Final) × 100%

## Cara Menjalankan di VS Code

1. Extract folder ini, buka LANGSUNG folder yang berisi `pubspec.yaml`
   di VS Code (`File > Open Folder`)
2. Buka terminal, jalankan:
   ```
   flutter pub get
   ```
3. Kalau belum ada folder `android/`/`windows/`, jalankan:
   ```
   flutter create .
   ```
4. Jalankan aplikasi:
   ```
   flutter run -d chrome
   ```
   atau ke HP/emulator Android dengan:
   ```
   flutter run
   ```

## Struktur Folder

```
lib/
  core/        -> warna & tema aplikasi
  models/      -> struktur data (Bahan, Produk, BiayaTambahan, Riwayat)
  services/    -> penyimpanan data lokal (SharedPreferences)
  screens/
    dashboard_screen.dart          -> halaman utama
    bahan_baku_screen.dart         -> katalog bahan
    produk_list_screen.dart        -> daftar produk + filter kategori
    tambah_produk_wizard_screen.dart -> wizard 3 langkah
    detail_produk_screen.dart      -> detail & edit produk
    pilih_bahan_screen.dart        -> dipakai di dalam wizard
    analitik_screen.dart           -> statistik + grafik
    riwayat_screen.dart            -> log kalkulasi
  widgets/     -> komponen UI yang dipakai berulang
  main.dart    -> pintu masuk aplikasi
```

## Catatan

- Package `fl_chart` dipakai untuk menggambar grafik tren profit —
  pastikan `flutter pub get` berhasil sebelum menjalankan aplikasi.
- Pembulatan harga final saat ini ke kelipatan Rp 100 terdekat ke atas.
  Kalau guru pembimbing mau aturan pembulatan lain, tinggal ubah di
  `lib/models/produk_model.dart` bagian getter `hargaFinal`.
