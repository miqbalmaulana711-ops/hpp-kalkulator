import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/bahan_model.dart';
import '../models/produk_model.dart';
import '../models/riwayat_model.dart';

/// Semua data disimpan lokal di HP (SharedPreferences, format JSON).
/// Tidak butuh internet sama sekali.
class StorageService {
  static const _keyBahan = 'daftar_bahan';
  static const _keyProduk = 'daftar_produk';
  static const _keyRiwayat = 'daftar_riwayat';

  // ---------- BAHAN ----------
  static Future<List<BahanModel>> getBahanList() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyBahan);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).map((e) => BahanModel.fromJson(e)).toList();
  }

  static Future<void> saveBahanList(List<BahanModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBahan, jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  // ---------- PRODUK ----------
  static Future<List<ProdukModel>> getProdukList() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyProduk);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).map((e) => ProdukModel.fromJson(e)).toList();
  }

  static Future<void> saveProdukList(List<ProdukModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyProduk, jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  // ---------- RIWAYAT ----------
  static Future<List<RiwayatModel>> getRiwayatList() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyRiwayat);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).map((e) => RiwayatModel.fromJson(e)).toList();
  }

  static Future<void> saveRiwayatList(List<RiwayatModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyRiwayat, jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  static Future<void> tambahRiwayat(RiwayatModel item) async {
    final list = await getRiwayatList();
    list.insert(0, item); // terbaru di atas
    await saveRiwayatList(list);
  }
}
