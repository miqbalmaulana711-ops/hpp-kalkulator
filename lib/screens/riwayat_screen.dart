import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/app_colors.dart';
import '../models/riwayat_model.dart';
import '../services/storage_service.dart';
import '../widgets/info_card.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  List<RiwayatModel> _list = [];
  bool _loading = true;
  final _formatRupiah = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  final _formatTanggal = DateFormat('d MMM yyyy, HH:mm', 'id_ID');

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await StorageService.getRiwayatList();
    setState(() {
      _list = list;
      _loading = false;
    });
  }

  Future<void> _hapusSatu(RiwayatModel r) async {
    setState(() => _list.removeWhere((x) => x.id == r.id));
    await StorageService.saveRiwayatList(_list);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Riwayat')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryPurple))
          : _list.isEmpty
              ? const Center(child: Text('Belum ada riwayat kalkulasi.', style: TextStyle(color: AppColors.grey)))
              : ListView.separated(
                  padding: const EdgeInsets.all(18),
                  itemCount: _list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final r = _list[index];
                    return Dismissible(
                      key: Key(r.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 18),
                        decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(14)),
                        child: const Icon(Icons.delete_rounded, color: Colors.white),
                      ),
                      onDismissed: (_) => _hapusSatu(r),
                      child: InfoCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(child: Text(r.namaProduk, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5))),
                                MarginBadge(margin: r.marginPersen),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(_formatTanggal.format(r.tanggal), style: const TextStyle(color: AppColors.grey, fontSize: 11.5)),
                            const Divider(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _kolom('HPP', _formatRupiah.format(r.hpp)),
                                _kolom('HARGA FINAL', _formatRupiah.format(r.hargaFinal)),
                                _kolom('LABA', _formatRupiah.format(r.profitBersih), warna: AppColors.success),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _kolom(String label, String value, {Color? warna}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 9.5, color: AppColors.grey)),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: warna ?? AppColors.textDark)),
      ],
    );
  }
}