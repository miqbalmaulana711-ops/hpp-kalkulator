import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../core/app_colors.dart';
import '../models/produk_model.dart';
import '../models/bahan_model.dart';
import '../models/riwayat_model.dart';
import '../services/storage_service.dart';
import '../widgets/info_card.dart';
import 'pilih_bahan_screen.dart';

const List<String> kKategoriProduk = ['Makanan', 'Minuman', 'Lainnya'];
const List<String> kSatuanProduksi = ['pcs', 'box', 'porsi', 'loyang', 'botol'];

class TambahProdukWizardScreen extends StatefulWidget {
  const TambahProdukWizardScreen({super.key});

  @override
  State<TambahProdukWizardScreen> createState() => _TambahProdukWizardScreenState();
}

class _TambahProdukWizardScreenState extends State<TambahProdukWizardScreen> {
  int _step = 0; // 0=Info Dasar, 1=Bahan, 2=Biaya & Margin
  final _formatRupiah = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  // Step 1 - info dasar
  final _namaCtrl = TextEditingController();
  String _kategori = kKategoriProduk.first;
  final _targetCtrl = TextEditingController(text: '1');
  String _satuan = kSatuanProduksi.first;

  // Step 2 - bahan
  final List<PemakaianBahan> _daftarPemakaian = [];

  // Step 3 - biaya tambahan & margin
  final List<BiayaTambahan> _biayaTambahan = [];
  double _marginTarget = 25;

  double get _totalBiayaBahan => _daftarPemakaian.fold(0.0, (s, e) => s + e.biaya);
  double get _totalBiayaTambahan => _biayaTambahan.fold(0.0, (s, e) => s + e.jumlah);
  double get _modalTotal => _totalBiayaBahan + _totalBiayaTambahan;
  double get _target => double.tryParse(_targetCtrl.text) ?? 1;
  double get _hppPerUnit => _target == 0 ? 0 : _modalTotal / _target;
  double get _hargaDasar {
    final m = _marginTarget / 100;
    if (m >= 1) return _hppPerUnit;
    return _hppPerUnit / (1 - m);
  }

  double get _hargaFinal => (_hargaDasar / 100).ceil() * 100;
  double get _profit => _hargaFinal - _hppPerUnit;

  void _lanjut() {
    if (_step == 0 && _namaCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama produk wajib diisi')));
      return;
    }
    if (_step < 2) {
      setState(() => _step++);
    } else {
      _simpanProduk();
    }
  }

  void _kembali() {
    if (_step > 0) {
      setState(() => _step--);
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _tambahBahan() async {
    final bahan = await Navigator.push<BahanModel>(context, MaterialPageRoute(builder: (_) => const PilihBahanScreen()));
    if (bahan == null) return;

    final jumlahCtrl = TextEditingController();
    final jumlah = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Pemakaian ${bahan.nama}'),
        content: TextField(
          controller: jumlahCtrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(labelText: 'Jumlah dipakai (${bahan.satuan})'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(context, double.tryParse(jumlahCtrl.text.replaceAll(',', '.'))), child: const Text('Tambah')),
        ],
      ),
    );

    if (jumlah != null && jumlah > 0) {
      setState(() {
        _daftarPemakaian.add(PemakaianBahan(bahanId: bahan.id, namaBahan: bahan.nama, hargaPerSatuan: bahan.hargaPerSatuan, jumlahPemakaian: jumlah, satuan: bahan.satuan));
      });
    }
  }

  Future<void> _tambahBiaya() async {
    final namaCtrl = TextEditingController();
    final jumlahCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Biaya Tambahan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: namaCtrl, decoration: const InputDecoration(labelText: 'Nama Biaya (misal: Gas, Tenaga Kerja)')),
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
      setState(() => _biayaTambahan.add(BiayaTambahan(nama: namaCtrl.text.trim(), jumlah: jumlah)));
    }
  }

  Future<void> _simpanProduk() async {
    final produk = ProdukModel(
      id: const Uuid().v4(),
      nama: _namaCtrl.text.trim(),
      kategori: _kategori,
      targetProduksi: _target,
      satuanProduksi: _satuan,
      daftarPemakaian: _daftarPemakaian,
      biayaTambahan: _biayaTambahan,
      marginTarget: _marginTarget,
    );

    final list = await StorageService.getProdukList();
    list.add(produk);
    await StorageService.saveProdukList(list);

    await StorageService.tambahRiwayat(RiwayatModel(
      id: const Uuid().v4(),
      produkId: produk.id,
      namaProduk: produk.nama,
      tanggal: DateTime.now(),
      hpp: produk.hppPerUnit,
      hargaFinal: produk.hargaFinal,
      profitBersih: produk.profitBersihPerUnit,
      marginPersen: produk.marginFinalPersen,
    ));

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    const judulLangkah = ['Info Dasar', 'Bahan & Pemakaian', 'Biaya & Margin'];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: _kembali),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(judulLangkah[_step], style: const TextStyle(fontSize: 16)),
            Text('Langkah ${_step + 1}/3', style: const TextStyle(fontSize: 11, color: AppColors.grey, fontWeight: FontWeight.normal)),
          ],
        ),
      ),
      body: Column(
        children: [
          LinearProgressIndicator(value: (_step + 1) / 3, color: AppColors.primaryPurple, backgroundColor: AppColors.purpleSoftBg, minHeight: 4),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: _step == 0
                  ? _buildStepInfoDasar()
                  : _step == 1
                      ? _buildStepBahan()
                      : _buildStepBiayaMargin(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(18),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _lanjut,
            icon: Icon(_step == 2 ? Icons.check_rounded : Icons.arrow_forward_rounded),
            label: Text(_step == 2 ? 'Simpan Produk' : 'Lanjut'),
          ),
        ),
      ),
    );
  }

  Widget _buildStepInfoDasar() {
    return ListView(
      children: [
        const Text('Nama Produk', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 8),
        TextField(controller: _namaCtrl, decoration: const InputDecoration(hintText: 'Misal: Bolu Kukus')),
        const SizedBox(height: 18),
        const Text('Kategori', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: kKategoriProduk.map((k) => ChoiceChip(
                label: Text(k),
                selected: _kategori == k,
                selectedColor: AppColors.primaryPurple,
                labelStyle: TextStyle(color: _kategori == k ? Colors.white : AppColors.textDark),
                onSelected: (_) => setState(() => _kategori = k),
              )).toList(),
        ),
        const SizedBox(height: 18),
        const Text('Target Produksi', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: TextField(controller: _targetCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Jumlah'))),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _satuan,
                items: kSatuanProduksi.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setState(() => _satuan = v ?? _satuan),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStepBahan() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _daftarPemakaian.isEmpty
              ? const Center(child: Text('Belum ada bahan.\nTekan tombol di bawah untuk menambah.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.grey)))
              : ListView.separated(
                  itemCount: _daftarPemakaian.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = _daftarPemakaian[index];
                    return InfoCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.namaBahan, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                                Text('${item.jumlahPemakaian.toStringAsFixed(item.jumlahPemakaian % 1 == 0 ? 0 : 1)} ${item.satuan}', style: const TextStyle(color: AppColors.grey, fontSize: 12)),
                              ],
                            ),
                          ),
                          Text(_formatRupiah.format(item.biaya), style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryPurple)),
                          IconButton(icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.danger), onPressed: () => setState(() => _daftarPemakaian.removeAt(index))),
                        ],
                      ),
                    );
                  },
                ),
        ),
        const SizedBox(height: 10),
        SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: _tambahBahan, icon: const Icon(Icons.add), label: const Text('Tambah Bahan'))),
        const SizedBox(height: 10),
        InfoCard(child: RingkasanRow(label: 'Total Biaya Bahan', value: _formatRupiah.format(_totalBiayaBahan), bold: true)),
      ],
    );
  }

  Widget _buildStepBiayaMargin() {
    return ListView(
      children: [
        const Text('Biaya Tambahan', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 8),
        ..._biayaTambahan.map((b) => InfoCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Expanded(child: Text(b.nama, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5))),
                  Text(_formatRupiah.format(b.jumlah), style: const TextStyle(fontWeight: FontWeight.bold)),
                  IconButton(icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.danger), onPressed: () => setState(() => _biayaTambahan.remove(b))),
                ],
              ),
            )),
        const SizedBox(height: 6),
        OutlinedButton.icon(onPressed: _tambahBiaya, icon: const Icon(Icons.add), label: const Text('Tambah Biaya')),
        const SizedBox(height: 20),
        const Text('Target Margin (%)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 8),
        Slider(
          value: _marginTarget,
          min: 0,
          max: 80,
          divisions: 80,
          activeColor: AppColors.primaryPurple,
          label: '${_marginTarget.toStringAsFixed(0)}%',
          onChanged: (v) => setState(() => _marginTarget = v),
        ),
        Align(alignment: Alignment.centerRight, child: Text('${_marginTarget.toStringAsFixed(0)}%', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryPurple))),
        const SizedBox(height: 16),
        const Text('PRATINJAU HASIL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: AppColors.grey)),
        const SizedBox(height: 8),
        InfoCard(
          child: Column(
            children: [
              RingkasanRow(label: 'Modal Total', value: _formatRupiah.format(_modalTotal)),
              RingkasanRow(label: 'HPP per $_satuan', value: _formatRupiah.format(_hppPerUnit), bold: true, valueColor: AppColors.primaryPurple),
              RingkasanRow(label: 'Harga Final', value: _formatRupiah.format(_hargaFinal), bold: true),
              const Divider(height: 20),
              RingkasanRow(label: 'Profit Bersih', value: _formatRupiah.format(_profit), bold: true, valueColor: AppColors.success),
            ],
          ),
        ),
      ],
    );
  }
}
