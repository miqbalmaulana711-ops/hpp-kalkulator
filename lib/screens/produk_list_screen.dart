import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/app_colors.dart';
import '../models/produk_model.dart';
import '../services/storage_service.dart';
import '../widgets/info_card.dart';
import 'detail_produk_screen.dart';
import 'tambah_produk_wizard_screen.dart';

class ProdukListScreen extends StatefulWidget {
  const ProdukListScreen({super.key});

  @override
  State<ProdukListScreen> createState() => _ProdukListScreenState();
}

class _ProdukListScreenState extends State<ProdukListScreen> {
  List<ProdukModel> _list = [];
  bool _loading = true;
  String _kategoriFilter = 'Semua';
  final _formatRupiah = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await StorageService.getProdukList();
    setState(() {
      _list = list;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final kategoriList = ['Semua', ..._list.map((p) => p.kategori).toSet()];
    final filtered = _kategoriFilter == 'Semua' ? _list : _list.where((p) => p.kategori == _kategoriFilter).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Produk')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TambahProdukWizardScreen())).then((_) => _load()),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Produk'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryPurple))
          : Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: kategoriList.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final k = kategoriList[index];
                        final selected = k == _kategoriFilter;
                        return ChoiceChip(
                          label: Text(k, style: TextStyle(fontSize: 12.5, color: selected ? Colors.white : AppColors.textDark)),
                          selected: selected,
                          selectedColor: AppColors.primaryPurple,
                          backgroundColor: AppColors.white,
                          onSelected: (_) => setState(() => _kategoriFilter = k),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: filtered.isEmpty
                        ? const Center(child: Text('Belum ada produk.\nTekan "Tambah Produk" untuk mulai.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.grey)))
                        : ListView.separated(
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final p = filtered[index];
                              return InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailProdukScreen(produk: p))).then((_) => _load()),
                                child: InfoCard(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(Icons.restaurant_rounded, size: 16, color: AppColors.accentAmber),
                                          const SizedBox(width: 6),
                                          Expanded(child: Text(p.nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(_formatRupiah.format(p.hargaFinal), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                                              const Text('Harga Final', style: TextStyle(fontSize: 10.5, color: AppColors.grey)),
                                            ],
                                          ),
                                          MarginBadge(margin: p.marginFinalPersen),
                                        ],
                                      ),
                                      const Divider(height: 22),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('Modal (HPP): ${_formatRupiah.format(p.hppPerUnit)}', style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                                          Text('Laba: ${_formatRupiah.format(p.profitBersihPerUnit)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.success)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
