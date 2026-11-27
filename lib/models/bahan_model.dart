/// Data master bahan baku. Harga langsung per satuan terkecil
/// (misal Rp per gram, Rp per ml) supaya gampang dipakai berulang.
class BahanModel {
  final String id;
  String nama;
  double hargaPerSatuan;
  String satuan; // gram, ml, pcs,  dll

  BahanModel({
    required this.id,
    required this.nama,
    required this.hargaPerSatuan,
    required this.satuan,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'hargaPerSatuan': hargaPerSatuan,
        'satuan': satuan,
      };

  factory BahanModel.fromJson(Map<String, dynamic> json) => BahanModel(
        id: json['id'],
        nama: json['nama'],
        hargaPerSatuan: (json['hargaPerSatuan'] as num).toDouble(),
        satuan: json['satuan'] ?? '',
      );
}
