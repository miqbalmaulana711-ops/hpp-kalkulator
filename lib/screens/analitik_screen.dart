import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../core/app_colors.dart';
import '../models/riwayat_model.dart';
import '../services/storage_service.dart';
import '../widgets/info_card.dart';

class AnalitikScreen extends StatefulWidget {
  const AnalitikScreen({super.key});

  @override
  State<AnalitikScreen> createState() => _AnalitikScreenState();
}

class _AnalitikScreenState extends State<AnalitikScreen> {
  List<RiwayatModel> _semua = [];
  bool _loading = true;
  int _rentangHari = 30;
  final _formatRupiah = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await StorageService.getRiwayatList();
    setState(() {
      _semua = list;
      _loading = false;
    });
  }

  List<RiwayatModel> get _terfilter {
    final batas = DateTime.now().subtract(Duration(days: _rentangHari));
    return _semua.where((r) => r.tanggal.isAfter(batas)).toList();
  }

  Map<DateTime, double> get _profitPerHari {
    final map = <DateTime, double>{};
    for (final r in _terfilter) {
      final tgl = DateTime(r.tanggal.year, r.tanggal.month, r.tanggal.day);
      map[tgl] = (map[tgl] ?? 0) + r.profitBersih;
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final data = _terfilter;
    final totalRevenue = data.fold(0.0, (s, r) => s + r.hargaFinal);
    final totalCost = data.fold(0.0, (s, r) => s + r.hpp);
    final totalProfit = data.fold(0.0, (s, r) => s + r.profitBersih);
    final avgMargin = data.isEmpty ? 0.0 : data.fold(0.0, (s, r) => s + r.marginPersen) / data.length;

    final profitMap = _profitPerHari;
    final sortedDates = profitMap.keys.toList()..sort();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Analitik'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: DropdownButton<int>(
              value: _rentangHari,
              underline: const SizedBox(),
              items: const [
                DropdownMenuItem(value: 7, child: Text('7 Hari Terakhir')),
                DropdownMenuItem(value: 30, child: Text('30 Hari Terakhir')),
                DropdownMenuItem(value: 90, child: Text('90 Hari Terakhir')),
              ],
              onChanged: (v) => setState(() => _rentangHari = v ?? 30),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryPurple))
          : ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Row(
                  children: [
                    Expanded(child: StatMiniCard(icon: Icons.trending_up_rounded, iconColor: AppColors.success, label: 'Total Revenue', value: _formatRupiah.format(totalRevenue))),
                    const SizedBox(width: 12),
                    Expanded(child: StatMiniCard(icon: Icons.shopping_cart_rounded, iconColor: AppColors.accentAmber, label: 'Total Cost', value: _formatRupiah.format(totalCost))),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: StatMiniCard(icon: Icons.attach_money_rounded, iconColor: AppColors.primaryPurple, label: 'Total Profit', value: _formatRupiah.format(totalProfit))),
                    const SizedBox(width: 12),
                    Expanded(child: StatMiniCard(icon: Icons.percent_rounded, iconColor: AppColors.success, label: 'Avg Margin', value: '${avgMargin.toStringAsFixed(1)}%')),
                  ],
                ),
                const SizedBox(height: 12),
                InfoCard(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: AppColors.purpleSoftBg, borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.calculate_rounded, color: AppColors.primaryPurple, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(child: Text('Total Perhitungan', style: TextStyle(fontWeight: FontWeight.w600))),
                      Text('${data.length}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primaryPurple)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Tren Profit', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15.5)),
                const SizedBox(height: 10),
                InfoCard(
                  child: sortedDates.isEmpty
                      ? const SizedBox(height: 180, child: Center(child: Text('Belum ada data untuk periode ini.', style: TextStyle(color: AppColors.grey))))
                      : SizedBox(
                          height: 220,
                          child: LineChart(
                            LineChartData(
                              gridData: const FlGridData(show: true, drawVerticalLine: false),
                              titlesData: FlTitlesData(
                                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) {
                                      final idx = value.toInt();
                                      if (idx < 0 || idx >= sortedDates.length) return const SizedBox();
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(DateFormat('d/M').format(sortedDates[idx]), style: const TextStyle(fontSize: 10, color: AppColors.grey)),
                                      );
                                    },
                                    reservedSize: 26,
                                  ),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 46,
                                    getTitlesWidget: (value, meta) => Text(NumberFormat.compact(locale: 'id_ID').format(value), style: const TextStyle(fontSize: 9, color: AppColors.grey)),
                                  ),
                                ),
                              ),
                              borderData: FlBorderData(show: false),
                              lineBarsData: [
                                LineChartBarData(
                                  spots: List.generate(sortedDates.length, (i) => FlSpot(i.toDouble(), profitMap[sortedDates[i]] ?? 0)),
                                  isCurved: true,
                                  color: AppColors.primaryPurple,
                                  barWidth: 3,
                                  dotData: const FlDotData(show: true),
                                  belowBarData: BarAreaData(show: true, color: AppColors.primaryPurple.withOpacity(0.12)),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}
