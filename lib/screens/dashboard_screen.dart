import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/app_colors.dart';
import '../models/produk_model.dart';
import '../models/bahan_model.dart';
import '../models/riwayat_model.dart';
import '../services/storage_service.dart';
import '../widgets/info_card.dart';
import 'bahan_baku_screen.dart';
import 'produk_list_screen.dart';
import 'tambah_produk_wizard_screen.dart';
import 'analitik_screen.dart';
import 'riwayat_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<ProdukModel> _produkList = [];
  List<BahanModel> _bahanList = [];
  List<RiwayatModel> _riwayatList = [];
  bool _loading = true;
  final _formatRupiah = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final produk = await StorageService.getProdukList();
    final bahan = await StorageService.getBahanList();
    final riwayat = await StorageService.getRiwayatList();
    setState(() {
      _produkList = produk;
      _bahanList = bahan;
      _riwayatList = riwayat;
      _loading = false;
    });
  }

  String get _sapaan {
    final jam = DateTime.now().hour;
    if (jam < 10) return 'Selamat Pagi';
    if (jam < 15) return 'Selamat Siang';
    if (jam < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  @override
  Widget build(BuildContext context) {
    final tanggal = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(DateTime.now());
    final kalkulasiBulanIni = _riwayatList.where((r) => r.tanggal.month == DateTime.now().month && r.tanggal.year == DateTime.now().year).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryPurple))
          : RefreshIndicator(
              onRefresh: _load,
              color: AppColors.primaryPurple,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
                children: [
                  // Header sapaan
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('$_sapaan 👋', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                            const SizedBox(height: 2),
                            Text(tanggal, style: const TextStyle(color: AppColors.grey, fontSize: 12.5)),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AnalitikScreen())),
                        icon: const CircleAvatar(backgroundColor: AppColors.primaryPurple, child: Icon(Icons.bar_chart_rounded, color: Colors.white, size: 20)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Ringkasan Bisnis
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(gradient: AppColors.headerGradient, borderRadius: BorderRadius.circular(20)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Ringkasan Bisnis', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(20)),
                              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                                Icon(Icons.circle, size: 8, color: AppColors.accentAmberLight),
                                SizedBox(width: 5),
                                Text('Aktif', style: TextStyle(color: Colors.white, fontSize: 11.5)),
                              ]),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14), 
                        Text('$kalkulasiBulanIni', style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
                        const Text('kalkulasi bulan ini', style: TextStyle(color: Colors.white70, fontSize: 12.5)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Mini stat: produk & bahan
                  Row(
                    children: [
                      Expanded(child: StatMiniCard(icon: Icons.shopping_bag_rounded, iconColor: AppColors.primaryPurple, label: 'PRODUK', value: '${_produkList.length}')),
                      const SizedBox(width: 12),
                      Expanded(child: StatMiniCard(icon: Icons.inventory_2_rounded, iconColor: AppColors.accentAmber, label: 'BAHAN', value: '${_bahanList.length}')),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Quick access grid
                  Row(
                    children: [
                      Expanded(child: _quickIcon(Icons.rice_bowl_rounded, 'Bahan', AppColors.accentAmber, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BahanBakuScreen())).then((_) => _load()))),
                      Expanded(child: _quickIcon(Icons.inventory_rounded, 'Produk', AppColors.primaryPurple, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProdukListScreen())).then((_) => _load()))),
                      Expanded(child: _quickIcon(Icons.calculate_rounded, 'Hitung', AppColors.success, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TambahProdukWizardScreen())).then((_) => _load()))),
                      Expanded(child: _quickIcon(Icons.history_rounded, 'Riwayat', AppColors.danger, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RiwayatScreen())))),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // Aktivitas terakhir
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Aktivitas Terakhir', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.5, color: AppColors.textDark)),
                      TextButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RiwayatScreen())),
                        child: const Text('Lihat Semua', style: TextStyle(color: AppColors.primaryPurple, fontSize: 12.5)),
                      ),
                    ],
                  ),
                  if (_riwayatList.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: Text('Belum ada aktivitas.\nMulai hitung produk pertamamu!', textAlign: TextAlign.center, style: TextStyle(color: AppColors.grey))),
                    )
                  else
                    ..._riwayatList.take(4).map((r) => _aktivitasTile(r)),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TambahProdukWizardScreen())).then((_) => _load()),
        icon: const Icon(Icons.add),
        label: const Text('Hitung HPP'),
      ),
    );
  }

  Widget _quickIcon(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.textDark, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _aktivitasTile(RiwayatModel r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(r.namaProduk, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5)),
                MarginBadge(margin: r.marginPersen),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _kolomKecil('HPP', _formatRupiah.format(r.hpp)),
                _kolomKecil('HARGA FINAL', _formatRupiah.format(r.hargaFinal)),
                _kolomKecil('LABA BERSIH', _formatRupiah.format(r.profitBersih), warna: AppColors.success),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _kolomKecil(String label, String value, {Color? warna}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 9.5, color: AppColors.grey, letterSpacing: 0.3)),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: warna ?? AppColors.textDark)),
      ],
    );
  }
}
