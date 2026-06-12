import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/theme/app_theme.dart';
import 'core/services/firebase_seeder.dart';
import 'providers/auth_provider.dart';
import 'providers/bundling_provider.dart';
import 'providers/meja_provider.dart';
import 'providers/reservasi_provider.dart';
import 'providers/payment_provider.dart';
import 'screens/splash/splash_screen.dart';

import 'package:intl/date_symbol_data_local.dart';

void main() async {
  // WAJIB: inisialisasi binding dulu sebelum akses storage/plugin apapun
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase
  await Firebase.initializeApp();

  await initializeDateFormatting('id_ID', null);

  // Seed data meja & bundling jika Firestore masih kosong
  await FirebaseSeeder.seedIfEmpty();

  // Status bar transparan supaya splash screen terlihat full
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // Paksa orientasi portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const DineDropApp());
}

class DineDropApp extends StatelessWidget {
  const DineDropApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => BundlingProvider()),
        ChangeNotifierProvider(create: (_) => MejaProvider()),
        ChangeNotifierProvider(create: (_) => ReservasiProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
      ],
      child: MaterialApp(
        title: 'DineDrop',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        // SplashScreen jadi entry point — dia yang handle cek token
        home: const SplashScreen(),
      ),
    );
  }
}
