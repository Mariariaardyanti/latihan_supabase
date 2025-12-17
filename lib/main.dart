import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'home_page.dart';

// GANTI dengan Project URL Supabase kamu
const supabaseUrl = 'https://shqxebvqygwtvxeavpuz.supabase.co';

// GANTI dengan Anon Public Key Supabase kamu
const supabaseKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InNocXhlYnZxeWd3dHZ4ZWF2cHV6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjU5MzM5NDUsImV4cCI6MjA4MTUwOTk0NX0.8TGFwEJRXLdfDX_eqXUarBTAgbJ0NT2K-Xs7sUbURXc';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseKey,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Supabase Foto',
      debugShowCheckedModeBanner: false,
      home: MyHomePage(),
    );
  }
}
