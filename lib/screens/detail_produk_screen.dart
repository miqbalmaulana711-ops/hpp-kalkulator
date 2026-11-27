import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/app_colors.dart';
import '../models/produk_model.dart';
import '../services/storage_service.dart';
import '../widgets/info_card.dart';

class DetailProdukScreen extends StatefulWidget {
  final ProdukModel produk;
  const DetailProdukScreen({super.key, required this.produk});

  @override
  State<DetailProdukScreen> createState() => _DetailProdukScreenState();
}

class _DetailProdukScreenState extends State<DetailProdukScreen> {
  final _formatRupiah = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  Future<void> _persist() async {
    final list = await StorageService.getProdukList();
    final idx = list.indexWhere((p) => p.id == widget.produk.id);
    if (idx >= 0) list[idx] = widget.produk;
    await StorageService.saveProdukList(list);
  }

  Future<void> _tambahBiaya() async {
    final namaCtrl = TextEditingController();
    final jumlahCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Biaya'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: namaCtrl, decoration: const InputDecoration(labelText: 'Nama Biaya')),
            const SizedBox(height: 10),
            TextField(controller: jumlahCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Jumlah (Rp)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Tambah')),
        ],
      ),
    );

    if (ok == true && namaCtrl.text.trim().isNotEmpty) {
      final jumlah = double.tryParse(jumlahCtrl.text.replaceAll(',', '.')) ?? 0;
      setState(() => widget.produk.biayaTambahan.add(BiayaTambahan(nama: namaCtrl.text.trim(), jumlah: jumlah)));
      await _persist();
    }
  }

  Future<void> _hapusProduk() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus produk?'),
        content: Text('"${widget.produk.nama}" akan dihapus permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus', style: TextStyle(color: AppColors.danger))),
        ],
      ),
    );

    if (konfirmasi == true) {
      final list = await StorageService.getProdukList();
      list.removeWhere((p) => p.id == widget.produk.id);
      await StorageService.saveProdukList(list);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.produk;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Produk'),
        actions: [IconButton(onPressed: _hapusProduk, icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(gradient: AppColors.headerGradient, borderRadius: BorderRadius.circular(18)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.nama, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                Text(p.kategori, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 14),
                Row(children: [
                  const Icon(Icons.inventory_2_outlined, color: Colors.white70, size: 16),
                  const SizedBox(width: 6),
                  Text('${p.targetProduksi.toStringAsFixed(0)} ${p.satuanProduksi}', style: const TextStyle(color: Colors.white, fontSize: 13)),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text('RINGKASAN KEUANGAN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: AppColors.grey)),
          const SizedBox(height: 8),
          InfoCard(
            child: Column(
              children: [
                RingkasanRow(label: 'HPP per Unit', value: _formatRupiah.format(p.hppPerUnit), bold: true),
                RingkasanRow(label: 'Harga Jual (Dasar)', value: _formatRupiah.format(p.hargaDasar)),
                RingkasanRow(label: 'Harga Final per Unit', value: _formatRupiah.format(p.hargaFinal), bold: true, valueColor: AppColors.primaryPurple),
                const Divider(height: 22),
                RingkasanRow(label: 'Profit Bersih', value: _formatRupiah.format(p.profitBersihPerUnit), bold: true, valueColor: AppColors.success),
                RingkasanRow(label: 'Margin Final', value: '${p.marginFinalPersen.toStringAsFixed(1)}%'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('BIAYA TAMBAHAN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: AppColors.grey)),
              TextButton.icon(onPressed: _tambahBiaya, icon: const Icon(Icons.add, size: 16), label: const Text('Tambah')),
            ],
          ),
          if (p.biayaTambahan.isEmpty)
            const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Text('Belum ada biaya tambahan.', style: TextStyle(color: AppColors.grey, fontSize: 12.5)))
          else
            InfoCard(
              child: Column(children: p.biayaTambahan.map((b) => RingkasanRow(label: b.nama, value: _formatRupiah.format(b.jumlah))).toList()),
            ),
          const SizedBox(height: 18),
          const Text('RINCIAN BAHAN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: AppColors.grey)),
          const SizedBox(height: 8),
          InfoCard(
            child: Column(
              children: p.daftarPemakaian.map((item) => RingkasanRow(
                    label: '${item.namaBahan} (${item.jumlahPemakaian.toStringAsFixed(item.jumlahPemakaian % 1 == 0 ? 0 : 1)} ${item.satuan})',
                    value: _formatRupiah.format(item.biaya),
                  )).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
