import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'pages/home_page.dart';
import 'auth/auth_page.dart';

void main() async {
  // 1. Pastikan binding Flutter selesai diinisialisasi
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // 2. Inisialisasi Firebase dengan proteksi try-catch
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    debugPrint("Firebase berhasil terkoneksi!");
  } catch (e) {
    debugPrint("Gagal inisialisasi Firebase: $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Pertemuan',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      // Ganti home langsung ke HomePage() dengan AuthGate,
      // agar aplikasi mengecek status login terlebih dahulu.
      home: const AuthGate(),
    );
  }
}

// ==========================================
// GERBANG AUTENTIKASI
// Menentukan halaman awal: LoginPage (AuthPage)
// jika belum login, atau HomePage jika sudah login.
// ==========================================
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Sedang mengecek status login (misal saat pertama kali app dibuka)
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Jika ada data user -> sudah login -> ke Dashboard
        if (snapshot.hasData) {
          return const HomePage();
        }

        // Jika tidak ada data user -> belum login -> ke halaman Login
        return const AuthPage();
      },
    );
  }
}