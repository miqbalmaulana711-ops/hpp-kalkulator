import 'package:flutter/material.dart';
import 'dashboard_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  // Tombol Masuk
  void _masuk(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const DashboardScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,

        // Background biru seperti desain
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF24377F),
              Color(0xFF3049B8),
            ],
          ),
        ),

        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  // ==========================================
                  // LINGKARAN KANAN ATAS
                  // ==========================================
                  Positioned(
                    top: -95,
                    right: -80,
                    child: Container(
                      width: 260,
                      height: 260,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.06),
                      ),
                    ),
                  ),

                  // ==========================================
                  // LINGKARAN KIRI BAWAH
                  // ==========================================
                  Positioned(
                    left: -110,
                    bottom: 80,
                    child: Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.06),
                      ),
                    ),
                  ),

                  // ==========================================
                  // KONTEN UTAMA
                  // ==========================================
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 430,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                        ),
                        child: Column(
                          children: [
                            const Spacer(flex: 3),

                            // ==================================
                            // LOGO RUMAH
                            // ==================================
                            Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.16),
                                borderRadius: BorderRadius.circular(26),
                              ),
                              child: const Center(
                                child: CustomPaint(
                                  size: Size(48, 48),
                                  painter: HouseLogoPainter(),
                                ),
                              ),
                            ),

                            const SizedBox(height: 8),

                            // ==================================
                            // JUDUL
                            // ==================================
                            const Text(
                              'HPP Kalkulator',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                              ),
                            ),

                            const SizedBox(height: 2),

                            // ==================================
                            // SUBTITLE
                            // ==================================
                            const Text(
                              'Kelola bahan & hitung harga jual bisnismu',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFFD1D8F1),
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                              ),
                            ),

                            const Spacer(flex: 4),

                            // ==================================
                            // TOMBOL MASUK
                            // ==================================
                            SizedBox(
                              width: double.infinity,
                              height: 55,
                              child: ElevatedButton(
                                onPressed: () => _masuk(context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: const Color(0xFF263A86),
                                  elevation: 0,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(17),
                                  ),
                                ),
                                child: const Text(
                                  'Masuk →',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 18),

                            // ==================================
                            // VERSI
                            // ==================================
                            const Text(
                              'v1.0.0',
                              style: TextStyle(
                                color: Color(0xFF9CA9D6),
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                              ),
                            ),

                            const SizedBox(height: 10),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// ==========================================================
// LOGO RUMAH
// Dibuat langsung dengan Flutter, jadi tidak membutuhkan PNG.
// ==========================================================

class HouseLogoPainter extends CustomPainter {
  const HouseLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;

    final path = Path();

    // Atap rumah
    path.moveTo(7, 22);
    path.lineTo(24, 9);
    path.lineTo(41, 22);

    // Sisi kiri rumah
    path.moveTo(10, 20);
    path.lineTo(10, 40);

    // Sisi kanan rumah
    path.moveTo(38, 20);
    path.lineTo(38, 40);

    // Dasar rumah
    path.moveTo(7, 40);
    path.lineTo(41, 40);

    canvas.drawPath(path, paint);

    // Pintu
    final doorPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2;

    canvas.drawLine(
      const Offset(20, 40),
      const Offset(20, 28),
      doorPaint,
    );

    canvas.drawLine(
      const Offset(20, 28),
      const Offset(28, 28),
      doorPaint,
    );

    canvas.drawLine(
      const Offset(28, 28),
      const Offset(28, 40),
      doorPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}