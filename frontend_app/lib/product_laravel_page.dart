import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ProductLaravelPage extends StatefulWidget {
  const ProductLaravelPage({super.key});

  @override
  State<ProductLaravelPage> createState() => _ProductLaravelPageState();
}

class _ProductLaravelPageState extends State<ProductLaravelPage> {
  // ⚠️ GANTI dengan IP lokal laptop Anda (hasil dari ipconfig)
  final String apiUrl = "http://192.168.1.50:8000/api/products"; 

  // Fungsi mengambil data dari API Laravel
  Future<List<dynamic>> ambilDataDariLaravel() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        return json.decode(response.body); 
      } else {
        throw Exception("Gagal memuat data");
      }
    } catch (e) {
      debugPrint("Error Koneksi Backend: $e");
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Data Produk Laravel"),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        elevation: 0,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: ambilDataDariLaravel(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.deepPurple),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                "Tidak ada data / Gagal terhubung ke Laravel",
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          List<dynamic> dataProduk = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: dataProduk.length,
            itemBuilder: (context, index) {
              var item = dataProduk[index];
              
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0xfff5f5f5),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black12.withOpacity(0.05)),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xffd1c4e9),
                    child: Icon(Icons.shopping_bag, color: Colors.purple[800]),
                  ),
                  title: Text(
                    item['name'] ?? 'Tanpa Nama', 
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Text("Stok: ${item['stock'] ?? 0}"),
                  trailing: Text(
                    "Rp ${item['price'] ?? 0}",
                    style: const TextStyle(
                      color: Colors.green, 
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}