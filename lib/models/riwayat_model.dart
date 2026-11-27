/// Catatan riwayat setiap kali sebuah produk selesai dihitung/disimpan.
/// Dipakai untuk menampilkan "Aktivitas Terakhir" di dashboard dan
/// data mentah untuk halaman Analitik.
class RiwayatModel {
  final String id;
  final String produkId;
  final String namaProduk;
  final DateTime tanggal;
  final double hpp;
  final double hargaFinal;
  final double profitBersih;
  final double marginPersen;

  RiwayatModel({
    required this.id,
    required this.produkId,
    required this.namaProduk,
    required this.tanggal,
    required this.hpp,
    required this.hargaFinal,
    required this.profitBersih,
    required this.marginPersen,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'produkId': produkId,
        'namaProduk': namaProduk,
        'tanggal': tanggal.toIso8601String(),
        'hpp': hpp,
        'hargaFinal': hargaFinal,
        'profitBersih': profitBersih,
        'marginPersen': marginPersen,
      };

  factory RiwayatModel.fromJson(Map<String, dynamic> json) => RiwayatModel(
        id: json['id'],
        produkId: json['produkId'],
        namaProduk: json['namaProduk'],
        tanggal: DateTime.parse(json['tanggal']),
        hpp: (json['hpp'] as num).toDouble(),
        hargaFinal: (json['hargaFinal'] as num).toDouble(),
        profitBersih: (json['profitBersih'] as num).toDouble(),
        marginPersen: (json['marginPersen'] as num).toDouble(),
      );
}
