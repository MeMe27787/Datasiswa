import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:projek_4/home/siswa_page.dart';

void main() async {
  // supaya bisa async sebelum runApp
  WidgetsFlutterBinding.ensureInitialized();

  // inisialisasi Supabase
  await Supabase.initialize(
    url: 'https://yfwxpufsjtrhhjgzsqqx.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inlmd3hwdWZzanRyaGhqZ3pzcXF4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTc5Nzg5NzgsImV4cCI6MjA3MzU1NDk3OH0.FlZtCoee4iLNSaKBaKlN_kMoiJ7GNhFvzbeBXAtwdms')
    ;


  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Form Data Siswa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const SplashScreen(), // halaman pertama yang muncul
    );
  }
}