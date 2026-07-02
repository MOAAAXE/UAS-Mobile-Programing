import 'dart:ui'; // Penting untuk efek blur
import 'package:flutter/material.dart';
import 'detail_page.dart';
import 'map_page.dart';

class ListPertemuanPage extends StatelessWidget {
  const ListPertemuanPage({super.key});

  final List<String> pertemuan = const [
    "Pertemuan 1", "Pertemuan 2", "Pertemuan 3", "Pertemuan 4",
    "Pertemuan 5", "Pertemuan 6", "Pertemuan 7", "Pertemuan 8",
    "Pertemuan 9", "Pertemuan 10", "Pertemuan 11",
  ];

  Widget _getPage(int index) {
    switch (index) {
      case 0: return MapDirectionScreen();
      default: return DetailPage(judul: "Halaman Tidak Ditemukan");
    }
  }

  void _showContextMenu(BuildContext context, TapDownDetails details, int index) async {
    final position = details.globalPosition;
    
    final result = await showMenu<String>(
      context: context,
      color: const Color(0xFF6A11CB).withOpacity(0.9), // Menyesuaikan ke warna tema
      elevation: 10,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: Colors.white.withOpacity(0.2)),
      ),
      position: RelativeRect.fromLTRB(
        position.dx, position.dy, position.dx + 1, position.dy + 1,
      ),
      items: [
        const PopupMenuItem<String>(
          value: 'buka',
          child: Row(
            children: [
              Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 18),
              SizedBox(width: 10),
              Text('OPEN MODULE', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'detail',
          child: Row(
            children: [
              Icon(Icons.info_outline, color: Colors.white70, size: 18),
              SizedBox(width: 10),
              Text('DETAILS', style: TextStyle(color: Colors.white70, fontSize: 13)),
            ],
          ),
        ),
      ],
    );

    if (result != null && context.mounted) {
      if (result == 'buka') {
        Navigator.push(context, MaterialPageRoute(builder: (context) => _getPage(index)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, // Agar gradasi terlihat sampai atas
      appBar: AppBar(
        title: const Text(
          "LEARNING MODULES",
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // 1. Background Gradient (Sama dengan Login/Auth Page)
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
              ),
            ),
          ),

          // 2. Lingkaran Dekorasi
          Positioned(
            top: -50, right: -50,
            child: _buildCircle(180, Colors.white.withOpacity(0.1)),
          ),

          // 3. List Content
          SafeArea(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              itemCount: pertemuan.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: GestureDetector(
                    onSecondaryTapDown: (details) => _showContextMenu(context, details, index),
                    onLongPressStart: (details) => _showContextMenu(context, TapDownDetails(globalPosition: details.globalPosition), index),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withOpacity(0.2)),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            leading: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.auto_stories_rounded, // Icon buku yang lebih modern
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                            title: Text(
                              pertemuan[index],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Text(
                              "Tap to view documentation",
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.6),
                                fontSize: 12,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 16,
                              color: Colors.white70,
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => _getPage(index)),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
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