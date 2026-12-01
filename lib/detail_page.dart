
import 'package:flutter/material.dart';
import 'services/api_service.dart';

class DetailPage extends StatefulWidget {
  final int id;

  const DetailPage({
    super.key,
    required this.id,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late Future<Map<String, dynamic>> catatanFuture;

  @override
  void initState() {
    super.initState();
    muatDetail();
  }

  void muatDetail() {
    catatanFuture = ApiService.getDetailCatatan(widget.id);
  }

  // Membuka halaman edit
  Future<void> bukaEdit(Map<String, dynamic> catatan) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => EditCatatanPage(
          id: widget.id,
          catatan: catatan,
        ),
      ),
    );

    if (result == true && mounted) {
      setState(() {
        muatDetail();
      });
    }
  }

  // Konfirmasi dan proses hapus
  Future<void> konfirmasiHapus() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Catatan?'),
        content: const Text(
          'Apakah kamu yakin ingin menghapus catatan ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      await ApiService.hapusCatatan(widget.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Catatan berhasil dihapus'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus catatan: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Catatan'),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: catatanFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Gagal memuat detail catatan:\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text('Catatan tidak ditemukan'),
            );
          }

          final catatan = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  catatan['kategori']?.toString() ?? '-',
                  style: const TextStyle(
                    color: Color(0xFF6750A4),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  catatan['judul']?.toString() ?? '-',
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 17,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      catatan['tanggal']?.toString() ?? '-',
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 32),
                const Text(
                  'Isi Catatan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  catatan['isi']?.toString() ?? '-',
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 32),

                // Tombol Edit dan Hapus
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => bukaEdit(catatan),
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: konfirmasiHapus,
                        icon: const Icon(Icons.delete),
                        label: const Text('Hapus'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// HALAMAN EDIT CATATAN

class EditCatatanPage extends StatefulWidget {
  final int id;
  final Map<String, dynamic> catatan;

  const EditCatatanPage({
    super.key,
    required this.id,
    required this.catatan,
  });

  @override
  State<EditCatatanPage> createState() => _EditCatatanPageState();
}

class _EditCatatanPageState extends State<EditCatatanPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController judulController;
  late TextEditingController isiController;

  late DateTime tanggalDipilih;
  late String kategori;

  final List<String> daftarKategori = [
    'Kuliah',
    'Tugas',
    'Pribadi',
    'Lainnya',
  ];

  bool sedangMenyimpan = false;

  @override
  void initState() {
    super.initState();

    judulController = TextEditingController(
      text: widget.catatan['judul']?.toString() ?? '',
    );

    isiController = TextEditingController(
      text: widget.catatan['isi']?.toString() ?? '',
    );

    tanggalDipilih = DateTime.tryParse(
          widget.catatan['tanggal']?.toString() ?? '',
        ) ??
        DateTime.now();

    final kategoriAwal =
        widget.catatan['kategori']?.toString() ?? 'Lainnya';

    kategori = daftarKategori.contains(kategoriAwal)
        ? kategoriAwal
        : 'Lainnya';
  }

  @override
  void dispose() {
    judulController.dispose();
    isiController.dispose();
    super.dispose();
  }

  String formatTanggal(DateTime tanggal) {
    return '${tanggal.year}-'
        '${tanggal.month.toString().padLeft(2, '0')}-'
        '${tanggal.day.toString().padLeft(2, '0')}';
  }

  Future<void> pilihTanggal() async {
    final tanggal = await showDatePicker(
      context: context,
      initialDate: tanggalDipilih,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (tanggal != null) {
      setState(() {
        tanggalDipilih = tanggal;
      });
    }
  }

  Future<void> simpanPerubahan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      sedangMenyimpan = true;
    });

    try {
      await ApiService.updateCatatan(
        id: widget.id,
        judul: judulController.text.trim(),
        isi: isiController.text.trim(),
        tanggal: formatTanggal(tanggalDipilih),
        kategori: kategori,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Catatan berhasil diperbarui'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui catatan: $e'),
        ),
      );

      setState(() {
        sedangMenyimpan = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Catatan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Judul Catatan',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: judulController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Masukkan judul catatan',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Judul tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              const Text(
                'Isi Catatan',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: isiController,
                maxLines: 5,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Masukkan isi catatan',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Isi catatan tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              const Text(
                'Tanggal',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: pilihTanggal,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(formatTanggal(tanggalDipilih)),
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'Kategori',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: kategori,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                items: daftarKategori.map((item) {
                  return DropdownMenuItem(
                    value: item,
                    child: Text(item),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      kategori = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed:
                      sedangMenyimpan ? null : simpanPerubahan,
                  child: sedangMenyimpan
                      ? const CircularProgressIndicator()
                      : const Text('Simpan Perubahan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
