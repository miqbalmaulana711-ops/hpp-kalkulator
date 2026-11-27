import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/app_theme.dart';
import 'screens/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);

  runApp(const HppPintarApp());
}

class HppPintarApp extends StatelessWidget {
  const HppPintarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HPP Pintar',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,

      // WAJIB mulai dari LOGIN
      home: const LoginScreen(),
    );
  }
}