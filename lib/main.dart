import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/di/app_dependencies.dart';

// Membaca variabel environment yang dikirim saat build/run via --dart-define-from-file=env.json
const String _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const String _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  // Memastikan binding Flutter siap sebelum menjalankan operasi async
  WidgetsFlutterBinding.ensureInitialized();

  // Validasi awal: tampilkan layar peringatan jika env.json belum dimuat
  if (_supabaseUrl.isEmpty || _supabaseAnonKey.isEmpty) {
    runApp(const _MissingConfigApp());
    return;
  }

  // Inisialisasi format tanggal bahasa Indonesia (id_ID) dan koneksi Supabase
  await initializeDateFormatting('id_ID');
  await Supabase.initialize(
    url: _supabaseUrl,
    // publishableKey menerima anon public key (eyJhbGci...) maupun sb_publishable_...
    publishableKey: _supabaseAnonKey,
  );

  runApp(AsaWicaraApp(dependencies: AppDependencies.create()));
}

/// Layar fallback khusus mode pengembangan jika konfigurasi env.json terlewat.
class _MissingConfigApp extends StatelessWidget {
  const _MissingConfigApp();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: Text(
              'Konfigurasi Supabase belum terbaca.\n'
              'Jalankan aplikasi dengan:\n'
              'flutter run --dart-define-from-file=env.json',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18),
            ),
          ),
        ),
      ),
    );
  }
}
