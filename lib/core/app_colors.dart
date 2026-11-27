import 'package:flutter/material.dart';

/// Palet warna "HPP Pintar" — Biru Elegan + Hijau + Putih.
/// (Nama variabel dibiarkan sama seperti sebelumnya supaya tidak
/// perlu mengubah file lain yang memanggil warna-warna ini.)
class AppColors {
  AppColors._();

  // ===== BIRU ELEGAN (dominan) =====
  static const Color primaryPurple = Color(0xFF1E40AF);
  static const Color primaryPurpleDark = Color(0xFF0F2C6B);
  static const Color primaryPurpleLight = Color(0xFF3B82F6);
  static const Color purpleSoftBg = Color(0xFFE7EEFC);

  // ===== HIJAU (aksen) =====
  static const Color accentAmber = Color(0xFF059669);
  static const Color accentAmberLight = Color(0xFF34D399);
  static const Color amberSoftBg = Color(0xFFE3F9F0);

  // ===== NETRAL (PUTIH) =====
  static const Color background = Color(0xFFF7FAFC);
  static const Color white = Color(0xFFFFFFFF);
  static const Color grey = Color(0xFF7C8798);
  static const Color textDark = Color(0xFF1B2430);

  // Status
  static const Color success = Color(0xFF16A34A);
  static const Color danger = Color(0xFFDC2626);

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryPurpleDark, primaryPurple],
  );
}