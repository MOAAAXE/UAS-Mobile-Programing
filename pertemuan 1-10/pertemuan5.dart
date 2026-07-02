import 'package:flutter/material.dart';

class DetailPage extends StatelessWidget {
  final String judul;

  // Konstruktor untuk menerima data judul dari halaman utama
  const DetailPage({super.key, required this.judul});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(judul, style: const TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xff673ab7),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.menu_book_rounded,
                size: 80,
                color: Color(0xff673ab7),
              ),
              const SizedBox(height: 16),
              Text(
                'Halaman $judul',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff673ab7),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Materi kuliah untuk pertemuan ini silakan diimplementasikan di sini.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}