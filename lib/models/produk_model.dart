/// Satu baris pemakaian bahan di dalam sebuah produk.
class PemakaianBahan {
  String bahanId;
  String namaBahan;
  double hargaPerSatuan; // snapshot dari katalog saat ditambahkan
  double jumlahPemakaian;
  String satuan;

  PemakaianBahan({
    required this.bahanId,
    required this.namaBahan,
    required this.hargaPerSatuan,
    required this.jumlahPemakaian,
    required this.satuan,
  });

  double get biaya => hargaPerSatuan * jumlahPemakaian;

  Map<String, dynamic> toJson() => {
        'bahanId': bahanId,
        'namaBahan': namaBahan,
        'hargaPerSatuan': hargaPerSatuan,
        'jumlahPemakaian': jumlahPemakaian,
        'satuan': satuan,
      };

  factory PemakaianBahan.fromJson(Map<String, dynamic> json) => PemakaianBahan(
        bahanId: json['bahanId'],
        namaBahan: json['namaBahan'],
        hargaPerSatuan: (json['hargaPerSatuan'] as num).toDouble(),
        jumlahPemakaian: (json['jumlahPemakaian'] as num).toDouble(),
        satuan: json['satuan'] ?? '',
      );
}

/// Biaya tambahan di luar bahan baku (tenaga kerja, kemasan, gas, listrik, dll).
class BiayaTambahan {
  String nama;
  double jumlah;

  BiayaTambahan({required this.nama, required this.jumlah});

  Map<String, dynamic> toJson() => {'nama': nama, 'jumlah': jumlah};

  factory BiayaTambahan.fromJson(Map<String, dynamic> json) =>
      BiayaTambahan(nama: json['nama'], jumlah: (json['jumlah'] as num).toDouble());
}

/// Satu produk yang dihitung HPP dan harga jualnya.
class ProdukModel {
  final String id;
  String nama;
  String kategori; // Makanan, Minuman, Lainnya
  double targetProduksi;
  String satuanProduksi; // pcs, box, dll
  List<PemakaianBahan> daftarPemakaian;
  List<BiayaTambahan> biayaTambahan;
  double marginTarget; // persen, misal 25 = 25%
  double? hargaFinalManual; // kalau user override harga final
  DateTime dibuatPada;
  bool aktif;

  ProdukModel({
    required this.id,
    required this.nama,
    this.kategori = 'Makanan',
    this.targetProduksi = 1,
    this.satuanProduksi = 'pcs',
    List<PemakaianBahan>? daftarPemakaian,
    List<BiayaTambahan>? biayaTambahan,
    this.marginTarget = 25,
    this.hargaFinalManual,
    DateTime? dibuatPada,
    this.aktif = true,
  })  : daftarPemakaian = daftarPemakaian ?? [],
        biayaTambahan = biayaTambahan ?? [],
        dibuatPada = dibuatPada ?? DateTime.now();

  double get totalBiayaBahan => daftarPemakaian.fold(0.0, (sum, e) => sum + e.biaya);
  double get totalBiayaTambahan => biayaTambahan.fold(0.0, (sum, e) => sum + e.jumlah);
  double get modalTotal => totalBiayaBahan + totalBiayaTambahan;

  /// HPP per unit = modal total dibagi target produksi
  double get hppPerUnit => targetProduksi == 0 ? 0 : modalTotal / targetProduksi;

  /// Harga dasar hasil perhitungan margin: HPP / (1 - margin%)
  double get hargaDasar {
    final marginDesimal = marginTarget / 100;
    if (marginDesimal >= 1) return hppPerUnit; // hindari pembagian negatif/nol
    return hppPerUnit / (1 - marginDesimal);
  }

  /// Harga final = dibulatkan ke atas ke kelipatan 100 terdekat,
  /// kecuali user sudah override manual.
  double get hargaFinal {
    if (hargaFinalManual != null) return hargaFinalManual!;
    return (hargaDasar / 100).ceil() * 100;
  }

  double get selisihPembulatan => hargaFinal - hargaDasar;

  double get profitBersihPerUnit => hargaFinal - hppPerUnit;

  double get marginFinalPersen => hargaFinal == 0 ? 0 : (profitBersihPerUnit / hargaFinal) * 100;

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'kategori': kategori,
        'targetProduksi': targetProduksi,
        'satuanProduksi': satuanProduksi,
        'daftarPemakaian': daftarPemakaian.map((e) => e.toJson()).toList(),
        'biayaTambahan': biayaTambahan.map((e) => e.toJson()).toList(),
        'marginTarget': marginTarget,
        'hargaFinalManual': hargaFinalManual,
        'dibuatPada': dibuatPada.toIso8601String(),
        'aktif': aktif,
      };

  factory ProdukModel.fromJson(Map<String, dynamic> json) => ProdukModel(
        id: json['id'],
        nama: json['nama'],
        kategori: json['kategori'] ?? 'Makanan',
        targetProduksi: (json['targetProduksi'] as num).toDouble(),
        satuanProduksi: json['satuanProduksi'] ?? 'pcs',
        daftarPemakaian: (json['daftarPemakaian'] as List).map((e) => PemakaianBahan.fromJson(e)).toList(),
        biayaTambahan: (json['biayaTambahan'] as List? ?? []).map((e) => BiayaTambahan.fromJson(e)).toList(),
        marginTarget: (json['marginTarget'] as num).toDouble(),
        hargaFinalManual: json['hargaFinalManual'] != null ? (json['hargaFinalManual'] as num).toDouble() : null,
        dibuatPada: DateTime.parse(json['dibuatPada']),
        aktif: json['aktif'] ?? true,
      );
}
