import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/app_colors.dart';
import '../models/bahan_model.dart';
import '../services/storage_service.dart';

class PilihBahanScreen extends StatefulWidget {
  const PilihBahanScreen({super.key});

  @override
  State<PilihBahanScreen> createState() => _PilihBahanScreenState();
}

class _PilihBahanScreenState extends State<PilihBahanScreen> {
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

  @override
  Widget build(BuildContext context) {
    final filtered = _keyword.isEmpty ? _list : _list.where((b) => b.nama.toLowerCase().contains(_keyword)).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Pilih Bahan')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryPurple))
          : Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  TextField(
                    onChanged: (v) => setState(() => _keyword = v.toLowerCase()),
                    decoration: const InputDecoration(hintText: 'Cari bahan...', prefixIcon: Icon(Icons.search, color: AppColors.primaryPurple)),
                  ),
                  const SizedBox(height: 12),
                  if (_list.isEmpty)
                    const Expanded(
                      child: Center(child: Text('Katalog bahan masih kosong.\nTambahkan dulu di menu "Bahan".', textAlign: TextAlign.center, style: TextStyle(color: AppColors.grey))),
                    )
                  else
                    Expanded(
                      child: ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final b = filtered[index];
                          return Material(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => Navigator.pop(context, b),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(b.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                                          Text('${_formatRupiah.format(b.hargaPerSatuan)} / ${b.satuan}', style: const TextStyle(color: AppColors.grey, fontSize: 12)),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.add_circle_rounded, color: AppColors.primaryPurple),
                                  ],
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
