import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../core/app_colors.dart';
import '../models/bahan_model.dart';
import '../services/storage_service.dart';
import '../widgets/info_card.dart';

class BahanBakuScreen extends StatefulWidget {
  const BahanBakuScreen({super.key});

  @override
  State<BahanBakuScreen> createState() => _BahanBakuScreenState();
}

class _BahanBakuScreenState extends State<BahanBakuScreen> {
  List<BahanModel> _list = [];
  bool _loading = true;
  String _keyword = '';
  final _formatRupiah = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await StorageService.getBahanList();
    setState(() {
      _list = list;
      _loading = false;
    });
  }

  Future<void> _save() => StorageService.saveBahanList(_list);

  Future<void> _tambahEditBahan({BahanModel? existing}) async {
    final namaCtrl = TextEditingController(text: existing?.nama ?? '');
    final hargaCtrl = TextEditingController(text: existing != null ? existing.hargaPerSatuan.toStringAsFixed(0) : '');
    final satuanCtrl = TextEditingController(text: existing?.satuan ?? 'kg');

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(existing == null ? 'Tambah Bahan' : 'Edit Bahan', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
              const SizedBox(height: 16),
              TextField(controller: namaCtrl, decoration: const InputDecoration(labelText: 'Nama Bahan')),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: TextField(controller: hargaCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Harga per Satuan (Rp)'))),
                  const SizedBox(width: 10),
                  Expanded(child: TextField(controller: satuanCtrl, decoration: const InputDecoration(labelText: 'Satuan (kg, ml, pcs)'))),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (namaCtrl.text.trim().isEmpty || hargaCtrl.text.trim().isEmpty) return;
                    Navigator.pop(context, true);
                  },
                  child: const Text('Simpan'),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );

    if (ok == true) {
      final harga = double.tryParse(hargaCtrl.text.replaceAll(',', '.')) ?? 0;
      setState(() {
        if (existing != null) {
          existing.nama = namaCtrl.text.trim();
          existing.hargaPerSatuan = harga;
          existing.satuan = satuanCtrl.text.trim();
        } else {
          _list.add(BahanModel(id: const Uuid().v4(), nama: namaCtrl.text.trim(), hargaPerSatuan: harga, satuan: satuanCtrl.text.trim()));
        }
      });
      await _save();
    }
  }

  Future<void> _hapus(BahanModel b) async {
    setState(() => _list.removeWhere((x) => x.id == b.id));
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _keyword.isEmpty ? _list : _list.where((b) => b.nama.toLowerCase().contains(_keyword)).toList();
    final totalNilai = _list.fold(0.0, (sum, b) => sum + b.hargaPerSatuan);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Bahan Baku')),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _tambahEditBahan(), icon: const Icon(Icons.add), label: const Text('Tambah Bahan')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryPurple))
          : Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: StatMiniCard(icon: Icons.inventory_2_rounded, iconColor: AppColors.primaryPurple, label: 'Total Bahan', value: '${_list.length}')),
                      const SizedBox(width: 12),
                      Expanded(child: StatMiniCard(icon: Icons.account_balance_rounded, iconColor: AppColors.success, label: 'Total Nilai', value: _formatRupiah.format(totalNilai))),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    onChanged: (v) => setState(() => _keyword = v.toLowerCase()),
                    decoration: const InputDecoration(hintText: 'Cari bahan...', prefixIcon: Icon(Icons.search, color: AppColors.primaryPurple)),
                  ),
                  const SizedBox(height: 6),
                  Align(alignment: Alignment.centerLeft, child: Text('${filtered.length} bahan ditemukan', style: const TextStyle(color: AppColors.grey, fontSize: 12))),
                  const SizedBox(height: 8),
                  Expanded(
                    child: filtered.isEmpty
                        ? const Center(child: Text('Belum ada bahan. Tekan "Tambah Bahan".', style: TextStyle(color: AppColors.grey)))
                        : ListView.separated(
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final b = filtered[index];
                              return Dismissible(
                                key: Key(b.id),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 18),
                                  decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(12)),
                                  child: const Icon(Icons.delete_rounded, color: Colors.white),
                                ),
                                onDismissed: (_) => _hapus(b),
                                child: Material(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () => _tambahEditBahan(existing: b),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 42,
                                            height: 42,
                                            decoration: BoxDecoration(color: AppColors.amberSoftBg, borderRadius: BorderRadius.circular(12)),
                                            child: const Icon(Icons.grain_rounded, color: AppColors.accentAmber),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(b.nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                          ),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: [
                                              Text(_formatRupiah.format(b.hargaPerSatuan), style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryPurple)),
                                              Text('per ${b.satuan}', style: const TextStyle(color: AppColors.grey, fontSize: 11)),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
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