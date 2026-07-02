import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ==========================================
// 0. MODEL PEMINJAMAN BUKU
// ==========================================
class PeminjamanBuku {
  final String? id;
  final String judulBuku;
  final String namaPeminjam;
  final String kategoriPeminjam;
  final String durasiPinjam; 
  final DateTime tanggalPinjam;
  final DateTime tanggalKembali;
  final TimeOfDay jamAmbil;
  final List<String> fasilitasTambahan; // checkbox multi
  final bool setujuSyarat;

  PeminjamanBuku({
    this.id,
    required this.judulBuku,
    required this.namaPeminjam,
    required this.kategoriPeminjam,
    required this.durasiPinjam,
    required this.tanggalPinjam,
    required this.tanggalKembali,
    required this.jamAmbil,
    required this.fasilitasTambahan,
    required this.setujuSyarat,
  });

  Map<String, dynamic> toJson() => {
        'judulBuku': judulBuku,
        'namaPeminjam': namaPeminjam,
        'kategoriPeminjam': kategoriPeminjam,
        'durasiPinjam': durasiPinjam,
        'tanggalPinjam': Timestamp.fromDate(tanggalPinjam),
        'tanggalKembali': Timestamp.fromDate(tanggalKembali),
        'jamAmbil': '${jamAmbil.hour}:${jamAmbil.minute}',
        'fasilitasTambahan': fasilitasTambahan,
        'setujuSyarat': setujuSyarat,
        'createdAt': FieldValue.serverTimestamp(),
      };

  // Map khusus untuk UPDATE 
  Map<String, dynamic> toUpdateJson() => {
        'judulBuku': judulBuku,
        'namaPeminjam': namaPeminjam,
        'kategoriPeminjam': kategoriPeminjam,
        'durasiPinjam': durasiPinjam,
        'tanggalPinjam': Timestamp.fromDate(tanggalPinjam),
        'tanggalKembali': Timestamp.fromDate(tanggalKembali),
        'jamAmbil': '${jamAmbil.hour}:${jamAmbil.minute}',
        'fasilitasTambahan': fasilitasTambahan,
        'setujuSyarat': setujuSyarat,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  factory PeminjamanBuku.fromJson(Map<String, dynamic> json, String id) {
    DateTime _toDate(dynamic v) {
      if (v is Timestamp) return v.toDate();
      return DateTime.now();
    }

    TimeOfDay _toTime(dynamic v) {
      if (v is String && v.contains(':')) {
        final parts = v.split(':');
        return TimeOfDay(
          hour: int.tryParse(parts[0]) ?? 0,
          minute: int.tryParse(parts[1]) ?? 0,
        );
      }
      return const TimeOfDay(hour: 0, minute: 0);
    }

    return PeminjamanBuku(
      id: id,
      judulBuku: json['judulBuku'] ?? '',
      namaPeminjam: json['namaPeminjam'] ?? '',
      kategoriPeminjam: json['kategoriPeminjam'] ?? 'Umum',
      durasiPinjam: json['durasiPinjam'] ?? '7 Hari',
      tanggalPinjam: _toDate(json['tanggalPinjam']),
      tanggalKembali: _toDate(json['tanggalKembali']),
      jamAmbil: _toTime(json['jamAmbil']),
      fasilitasTambahan: List<String>.from(json['fasilitasTambahan'] ?? []),
      setujuSyarat: json['setujuSyarat'] ?? false,
    );
  }
}

// ==========================================
// 1. DAFTAR BUKU DUMMY UNTUK AUTOCOMPLETE
// ==========================================
const List<String> _daftarJudulBuku = [
  'Laskar Pelangi',
  'Bumi Manusia',
  'Filosofi Teras',
  'Atomic Habits',
  'Sapiens: A Brief History of Humankind',
  'Negeri 5 Menara',
  'Ayat-Ayat Cinta',
  'Rich Dad Poor Dad',
  'Clean Code',
  'Pemrograman Flutter Dasar',
  'Algoritma dan Struktur Data',
  'Basis Data Terapan',
];

// ==========================================
// 2. API SERVICE PEMINJAMAN (Firestore)
// ==========================================
class PeminjamanApiService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final CollectionReference _peminjamanRef =
      _firestore.collection('peminjaman_buku');

  // ---------- CREATE ----------
  static Future<void> simpanPeminjaman(PeminjamanBuku data) async {
    try {
      await _peminjamanRef.add(data.toJson());
    } catch (e) {
      throw Exception('Gagal menyimpan peminjaman: $e');
    }
  }

  // ---------- READ (Real-time) ----------
  static Stream<List<PeminjamanBuku>> getPeminjamanStream() {
    return _peminjamanRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return PeminjamanBuku.fromJson(data, doc.id);
      }).toList();
    });
  }

  // ---------- UPDATE ----------
  static Future<void> updatePeminjaman(String id, PeminjamanBuku data) async {
    try {
      await _peminjamanRef.doc(id).update(data.toUpdateJson());
    } catch (e) {
      throw Exception('Gagal memperbarui peminjaman: $e');
    }
  }

  // ---------- DELETE ----------
  static Future<void> hapusPeminjaman(String id) async {
    try {
      await _peminjamanRef.doc(id).delete();
    } catch (e) {
      throw Exception('Gagal menghapus peminjaman: $e');
    }
  }
}

// ==========================================
// 3. FORM PEMINJAMAN BUKU
// ==========================================
class PinjamanBukuFormScreen extends StatefulWidget {
  final PeminjamanBuku? data; // jika diisi -> mode edit

  const PinjamanBukuFormScreen({super.key, this.data});

  @override
  State<PinjamanBukuFormScreen> createState() =>
      _PinjamanBukuFormScreenState();
}

class _PinjamanBukuFormScreenState extends State<PinjamanBukuFormScreen> {
  static const Color _primaryColor = Color(0xff673ab7);

  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _judulBukuController = TextEditingController();

  // --- State untuk Autocomplete ---
  String? _judulBukuTerpilih;

  // --- State untuk Radio Button ---
  String _kategoriPeminjam = 'Mahasiswa';

  // --- State untuk Spinner / Dropdown ---
  String _durasiPinjam = '7 Hari';
  final List<String> _pilihanDurasi = ['7 Hari', '14 Hari', '30 Hari'];

  // --- State untuk Date & Time Picker ---
  DateTime? _tanggalPinjam;
  DateTime? _tanggalKembali;
  TimeOfDay? _jamAmbil;

  // --- State untuk Checkbox (multi pilihan) ---
  final Map<String, bool> _fasilitasTambahan = {
    'Reservasi rak khusus': false,
    'Notifikasi pengingat via email': false,
    'Perpanjangan otomatis (auto-renew)': false,
  };

  // --- State untuk Checkbox tunggal (syarat & ketentuan) ---
  bool _setujuSyarat = false;

  bool _isLoading = false;

  bool get _isEditMode => widget.data != null;

  @override
  void initState() {
    super.initState();
    final data = widget.data;
    if (data != null) {
      _namaController.text = data.namaPeminjam;
      _judulBukuTerpilih = data.judulBuku;
      _judulBukuController.text = data.judulBuku;
      _kategoriPeminjam = data.kategoriPeminjam;
      _durasiPinjam = data.durasiPinjam;
      _tanggalPinjam = data.tanggalPinjam;
      _tanggalKembali = data.tanggalKembali;
      _jamAmbil = data.jamAmbil;
      _setujuSyarat = data.setujuSyarat;
      for (final fasilitas in data.fasilitasTambahan) {
        if (_fasilitasTambahan.containsKey(fasilitas)) {
          _fasilitasTambahan[fasilitas] = true;
        }
      }
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _judulBukuController.dispose();
    super.dispose();
  }

  int get _durasiHari {
    switch (_durasiPinjam) {
      case '14 Hari':
        return 14;
      case '30 Hari':
        return 30;
      default:
        return 7;
    }
  }

  void _hitungTanggalKembali() {
    if (_tanggalPinjam != null) {
      setState(() {
        _tanggalKembali =
            _tanggalPinjam!.add(Duration(days: _durasiHari));
      });
    }
  }

  Future<void> _pilihTanggalPinjam() async {
    final DateTime now = DateTime.now();
    final DateTime? hasil = await showDatePicker(
      context: context,
      initialDate: _tanggalPinjam ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      helpText: 'Pilih Tanggal Peminjaman',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: _primaryColor),
          ),
          child: child!,
        );
      },
    );
    if (hasil != null) {
      setState(() => _tanggalPinjam = hasil);
      _hitungTanggalKembali();
    }
  }

  Future<void> _pilihJamAmbil() async {
    final TimeOfDay? hasil = await showTimePicker(
      context: context,
      initialTime: _jamAmbil ?? TimeOfDay.now(),
      helpText: 'Pilih Jam Pengambilan Buku',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: _primaryColor),
          ),
          child: child!,
        );
      },
    );
    if (hasil != null) {
      setState(() => _jamAmbil = hasil);
    }
  }

  String _formatTanggal(DateTime? tanggal) {
    if (tanggal == null) return 'Pilih tanggal';
    return '${tanggal.day.toString().padLeft(2, '0')}-'
        '${tanggal.month.toString().padLeft(2, '0')}-'
        '${tanggal.year}';
  }

  String _formatJam(TimeOfDay? jam) {
    if (jam == null) return 'Pilih jam';
    final hh = jam.hour.toString().padLeft(2, '0');
    final mm = jam.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_judulBukuTerpilih == null || _judulBukuTerpilih!.isEmpty) {
      _showSnackBar('Silakan pilih judul buku terlebih dahulu', Colors.red);
      return;
    }
    if (_tanggalPinjam == null) {
      _showSnackBar('Silakan pilih tanggal peminjaman', Colors.red);
      return;
    }
    if (_jamAmbil == null) {
      _showSnackBar('Silakan pilih jam pengambilan buku', Colors.red);
      return;
    }
    if (!_setujuSyarat) {
      _showSnackBar('Anda harus menyetujui syarat & ketentuan', Colors.red);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final fasilitasDipilih = _fasilitasTambahan.entries
          .where((e) => e.value)
          .map((e) => e.key)
          .toList();

      final peminjaman = PeminjamanBuku(
        id: widget.data?.id,
        judulBuku: _judulBukuTerpilih!,
        namaPeminjam: _namaController.text.trim(),
        kategoriPeminjam: _kategoriPeminjam,
        durasiPinjam: _durasiPinjam,
        tanggalPinjam: _tanggalPinjam!,
        tanggalKembali: _tanggalKembali!,
        jamAmbil: _jamAmbil!,
        fasilitasTambahan: fasilitasDipilih,
        setujuSyarat: _setujuSyarat,
      );

      if (_isEditMode) {
        await PeminjamanApiService.updatePeminjaman(
            widget.data!.id!, peminjaman);
      } else {
        await PeminjamanApiService.simpanPeminjaman(peminjaman);
      }

      if (mounted) {
        _showSnackBar(
          _isEditMode
              ? 'Peminjaman buku berhasil diperbarui!'
              : 'Peminjaman buku berhasil diajukan!',
          Colors.green,
        );
        Navigator.pop(context);
      }
    } catch (e) {
      _showSnackBar('Gagal menyimpan peminjaman: $e', Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode
            ? 'Edit Peminjaman Buku'
            : 'Form Pinjaman Buku Online'),
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _sectionTitle('Cari & Pilih Buku'),
                // ================= AUTOCOMPLETE =================
                Autocomplete<String>(
                  initialValue: TextEditingValue(
                    text: _judulBukuTerpilih ?? '',
                  ),
                  optionsBuilder: (TextEditingValue textEditingValue) {
                    if (textEditingValue.text.isEmpty) {
                      return const Iterable<String>.empty();
                    }
                    return _daftarJudulBuku.where((judul) => judul
                        .toLowerCase()
                        .contains(textEditingValue.text.toLowerCase()));
                  },
                  onSelected: (String selection) {
                    setState(() => _judulBukuTerpilih = selection);
                  },
                  fieldViewBuilder:
                      (context, controller, focusNode, onSubmitted) {
                    return TextFormField(
                      controller: controller,
                      focusNode: focusNode,
                      enabled: !_isLoading,
                      decoration: const InputDecoration(
                        labelText: 'Judul Buku *',
                        hintText: 'Ketik untuk mencari judul buku...',
                        prefixIcon: Icon(Icons.menu_book),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Judul buku wajib dipilih'
                          : null,
                    );
                  },
                  optionsViewBuilder: (context, onSelected, options) {
                    return Align(
                      alignment: Alignment.topLeft,
                      child: Material(
                        elevation: 4,
                        borderRadius: BorderRadius.circular(8),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 220),
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            itemCount: options.length,
                            itemBuilder: (context, index) {
                              final option = options.elementAt(index);
                              return ListTile(
                                leading: const Icon(Icons.book_outlined,
                                    color: _primaryColor),
                                title: Text(option),
                                onTap: () => onSelected(option),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),

                _sectionTitle('Data Peminjam'),
                TextFormField(
                  controller: _namaController,
                  enabled: !_isLoading,
                  decoration: const InputDecoration(
                    labelText: 'Nama Peminjam *',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Nama tidak boleh kosong'
                      : null,
                ),
                const SizedBox(height: 16),

                // ================= RADIO BUTTON =================
                const Text('Kategori Peminjam *',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: [
                      RadioListTile<String>(
                        title: const Text('Mahasiswa'),
                        value: 'Mahasiswa',
                        groupValue: _kategoriPeminjam,
                        activeColor: _primaryColor,
                        onChanged: _isLoading
                            ? null
                            : (v) => setState(() => _kategoriPeminjam = v!),
                      ),
                      RadioListTile<String>(
                        title: const Text('Dosen'),
                        value: 'Dosen',
                        groupValue: _kategoriPeminjam,
                        activeColor: _primaryColor,
                        onChanged: _isLoading
                            ? null
                            : (v) => setState(() => _kategoriPeminjam = v!),
                      ),
                      RadioListTile<String>(
                        title: const Text('Umum'),
                        value: 'Umum',
                        groupValue: _kategoriPeminjam,
                        activeColor: _primaryColor,
                        onChanged: _isLoading
                            ? null
                            : (v) => setState(() => _kategoriPeminjam = v!),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                _sectionTitle('Detail Peminjaman'),
                // ================= SPINNER / DROPDOWN =================
                DropdownButtonFormField<String>(
                  value: _durasiPinjam,
                  decoration: const InputDecoration(
                    labelText: 'Durasi Peminjaman *',
                    prefixIcon: Icon(Icons.timelapse),
                    border: OutlineInputBorder(),
                  ),
                  items: _pilihanDurasi
                      .map((durasi) => DropdownMenuItem(
                            value: durasi,
                            child: Text(durasi),
                          ))
                      .toList(),
                  onChanged: _isLoading
                      ? null
                      : (value) {
                          setState(() => _durasiPinjam = value!);
                          _hitungTanggalKembali();
                        },
                ),
                const SizedBox(height: 16),

                // ================= DATE PICKER =================
                InkWell(
                  onTap: _isLoading ? null : _pilihTanggalPinjam,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Tanggal Peminjaman *',
                      prefixIcon: Icon(Icons.calendar_today),
                      border: OutlineInputBorder(),
                    ),
                    child: Text(_formatTanggal(_tanggalPinjam)),
                  ),
                ),
                const SizedBox(height: 16),

                // Tanggal kembali (otomatis, read-only)
                InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Estimasi Tanggal Pengembalian',
                    prefixIcon: Icon(Icons.event_available),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(_formatTanggal(_tanggalKembali)),
                ),
                const SizedBox(height: 16),

                // ================= TIME PICKER =================
                InkWell(
                  onTap: _isLoading ? null : _pilihJamAmbil,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Jam Pengambilan Buku *',
                      prefixIcon: Icon(Icons.access_time),
                      border: OutlineInputBorder(),
                    ),
                    child: Text(_formatJam(_jamAmbil)),
                  ),
                ),
                const SizedBox(height: 20),

                // ================= CHECKBOX (multi) =================
                _sectionTitle('Fasilitas Tambahan (opsional)'),
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: _fasilitasTambahan.keys.map((label) {
                      return CheckboxListTile(
                        title: Text(label),
                        value: _fasilitasTambahan[label],
                        activeColor: _primaryColor,
                        controlAffinity: ListTileControlAffinity.leading,
                        onChanged: _isLoading
                            ? null
                            : (v) => setState(
                                () => _fasilitasTambahan[label] = v ?? false),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),

                // ================= CHECKBOX (tunggal, wajib) =================
                CheckboxListTile(
                  title: const Text(
                    'Saya menyetujui syarat & ketentuan peminjaman buku *',
                  ),
                  value: _setujuSyarat,
                  activeColor: _primaryColor,
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: _isLoading
                      ? null
                      : (v) => setState(() => _setujuSyarat = v ?? false),
                ),
                const SizedBox(height: 24),

                ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text(
                      _isEditMode ? 'Update Peminjaman' : 'Ajukan Peminjaman',
                      style: const TextStyle(fontSize: 16)),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black38,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: _primaryColor,
        ),
      ),
    );
  }
}