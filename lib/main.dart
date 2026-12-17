import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
// Import LoginScreen dan SecureStorageService untuk cek sesi awal
import 'screens/login_screen.dart';
import 'services/secure_storage_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Secure Storage & HTTP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // Cek keberadaan token saat aplikasi dimulai (LoginScreen atau HomeScreen)
      home: const _AuthCheck(),
    );
  }
}

// Widget untuk memeriksa status token sekali saat aplikasi pertama kali dibuka
class _AuthCheck extends StatefulWidget {
  const _AuthCheck();

  @override
  State<_AuthCheck> createState() => _AuthCheckState();
}

class _AuthCheckState extends State<_AuthCheck> {
  // Future disimpan di state agar tidak dipanggil ulang saat widget rebuild
  late final Future<bool> _hasTokenFuture = SecureStorageService().hasToken();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _hasTokenFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.data == true) {
          return const HomeScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
