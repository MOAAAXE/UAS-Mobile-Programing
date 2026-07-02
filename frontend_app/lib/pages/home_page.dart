import 'dart:ui'; // Penting untuk efek Blur
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_1/auth/auth_page.dart';

// ==========================================
// IMPORT HALAMAN & SERVICE PINJAMAN BUKU
// ==========================================
import '../Pinjamanbukuform.dart' as p11;
import '../profile_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final String namaTampilan = _ambilNamaTampilan(user);

    return Scaffold(
      extendBodyBehindAppBar: true, // Agar gradasi background sampai ke status bar
      appBar: AppBar(
        title: const Text(
          'DASHBOARD',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.5),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          _buildPopupMenu(context),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF6A11CB),
        icon: const Icon(Icons.add),
        label: const Text('Ajukan Peminjaman', style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const p11.PinjamanBukuFormScreen()),
          );
        },
      ),
      body: Stack(
        children: [
          // 1. Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
              ),
            ),
          ),

          // 2. Lingkaran Dekoratif
          Positioned(top: -50, right: -50, child: _buildCircle(200, Colors.white.withOpacity(0.1))),
          Positioned(bottom: -100, left: -50, child: _buildCircle(300, Colors.white.withOpacity(0.05))),

          // 3. Konten Utama
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Banner Glassmorphism
                _buildWelcomeBanner(namaTampilan),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  child: Text(
                    'PENGAJUAN PEMINJAMAN BUKU',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                ),

                // Daftar pengajuan peminjaman (real-time, CRUD)
                const Expanded(
                  child: DaftarPeminjamanPage(),
                ),

                const SizedBox(height: 70), // ruang agar tidak tertutup FAB
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Ambil nama untuk ditampilkan di sambutan:
  // 1) Pakai displayName jika ada isinya
  // 2) Jika tidak ada, ambil dari bagian sebelum '@' pada email lalu dirapikan
  // 3) Jika email juga tidak ada, fallback ke "Pengguna"
  String _ambilNamaTampilan(User? user) {
    if (user == null) return 'Pengguna';

    if (user.displayName != null && user.displayName!.trim().isNotEmpty) {
      return user.displayName!.trim();
    }

    final email = user.email;
    if (email != null && email.contains('@')) {
      final bagianDepan = email.split('@').first;
      // Ganti titik/underscore/angka pemisah jadi spasi lalu kapitalkan tiap kata
      final kata = bagianDepan
          .replaceAll(RegExp(r'[._]+'), ' ')
          .split(' ')
          .where((w) => w.isNotEmpty)
          .map((w) => w[0].toUpperCase() + w.substring(1))
          .join(' ');
      return kata.isEmpty ? bagianDepan : kata;
    }

    return 'Pengguna';
  }

  // Widget untuk Popup Menu
  Widget _buildPopupMenu(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: Colors.white),
      color: const Color(0xFF6A11CB).withOpacity(0.9),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      onSelected: (value) async {
        if (value == 'profil') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ProfilePage()),
          );
        }
        if (value == 'logout') {
          await FirebaseAuth.instance.signOut();
          if (context.mounted) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const AuthPage()));
          }
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(value: 'profil', child: Text('My Profile', style: TextStyle(color: Colors.white))),
        const PopupMenuItem(value: 'logout', child: Text('Logout System', style: TextStyle(color: Colors.white))),
      ],
    );
  }

  // Widget Welcome Banner
  Widget _buildWelcomeBanner(String name) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: const Icon(Icons.person, color: Color(0xFF6A11CB), size: 30),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back,',
                      style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14),
                    ),
                    Text(
                      name,
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

// ==========================================
// DAFTAR PENGAJUAN PEMINJAMAN BUKU (REAL-TIME CRUD)
// ==========================================
class DaftarPeminjamanPage extends StatelessWidget {
  const DaftarPeminjamanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<p11.PeminjamanBuku>>(
      stream: p11.PeminjamanApiService.getPeminjamanStream(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Terjadi kesalahan: ${snapshot.error}',
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        }

        final daftar = snapshot.data ?? [];

        if (daftar.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inventory_2_outlined, size: 64, color: Colors.white.withOpacity(0.6)),
                const SizedBox(height: 12),
                Text(
                  'Belum ada pengajuan peminjaman.\nTekan tombol + untuk mengajukan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withOpacity(0.7)),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          itemCount: daftar.length,
          itemBuilder: (context, index) {
            final item = daftar[index];
            return _PeminjamanCard(item: item);
          },
        );
      },
    );
  }
}

class _PeminjamanCard extends StatelessWidget {
  final p11.PeminjamanBuku item;

  const _PeminjamanCard({required this.item});

  String _formatTanggal(DateTime tanggal) {
    return '${tanggal.day.toString().padLeft(2, '0')}-'
        '${tanggal.month.toString().padLeft(2, '0')}-'
        '${tanggal.year}';
  }

  String _formatJam(TimeOfDay jam) {
    final hh = jam.hour.toString().padLeft(2, '0');
    final mm = jam.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  Future<void> _hapus(BuildContext context) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Pengajuan'),
        content: Text('Apakah kamu yakin ingin menghapus pengajuan peminjaman "${item.judulBuku}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      try {
        await p11.PeminjamanApiService.hapusPeminjaman(item.id!);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pengajuan berhasil dihapus'), backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menghapus: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  void _edit(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => p11.PinjamanBukuFormScreen(data: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withOpacity(0.15)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.menu_book_rounded, color: Colors.white),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.judulBuku,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${item.namaPeminjam} • ${item.kategoriPeminjam}',
                            style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, color: Colors.white70),
                      color: const Color(0xFF2A2A72).withOpacity(0.95),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      onSelected: (value) {
                        if (value == 'edit') _edit(context);
                        if (value == 'hapus') _hapus(context);
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit, color: Colors.white, size: 18),
                              SizedBox(width: 8),
                              Text('Edit', style: TextStyle(color: Colors.white)),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'hapus',
                          child: Row(
                            children: [
                              Icon(Icons.delete, color: Colors.redAccent, size: 18),
                              SizedBox(width: 8),
                              Text('Hapus', style: TextStyle(color: Colors.redAccent)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildChip(Icons.timelapse, item.durasiPinjam),
                    _buildChip(Icons.calendar_today, _formatTanggal(item.tanggalPinjam)),
                    _buildChip(Icons.event_available, _formatTanggal(item.tanggalKembali)),
                    _buildChip(Icons.access_time, _formatJam(item.jamAmbil)),
                  ],
                ),
                if (item.fasilitasTambahan.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Fasilitas: ${item.fasilitasTambahan.join(', ')}',
                    style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.white70),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
        ],
      ),
    );
  }
}