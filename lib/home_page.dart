
import 'package:flutter/material.dart';
import 'profile_page.dart';
import 'detail_page.dart';
import 'add_note_page.dart';
import 'services/api_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  Future<List<dynamic>>? catatanFuture;

  @override
  void initState() {
    super.initState();
    catatanFuture = ApiService.getCatatan();
  }

  void refreshCatatan() {
    setState(() {
      catatanFuture = ApiService.getCatatan();
    });
  }

  Future<void> bukaHalamanTambah() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddNotePage(),
      ),
    );

    if (result == true) {
      refreshCatatan();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      buildCatatanPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'DailyNote',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: pages[selectedIndex],

      floatingActionButton: selectedIndex == 0
          ? FloatingActionButton(
              onPressed: bukaHalamanTambah,
              backgroundColor: const Color(0xFF6750A4),
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
            )
          : null,

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.note_alt_outlined),
            selectedIcon: Icon(Icons.note_alt),
            label: 'Catatan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget buildCatatanPage() {
    return FutureBuilder<List<dynamic>>(
      future: catatanFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 60,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Gagal memuat catatan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${snapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: refreshCatatan,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        final catatanList = snapshot.data ?? [];

        if (catatanList.isEmpty) {
          return const Center(
            child: Text('Belum ada catatan.'),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            final future = ApiService.getCatatan();
            setState(() {
              catatanFuture = future;
            });
            await future;
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: catatanList.length,
            itemBuilder: (context, index) {
              final catatan = catatanList[index];

              final id = int.tryParse(
                catatan['id'].toString(),
              );

              return Card(
                color: Colors.white,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE8E0F8),
                    child: Icon(
                      Icons.edit_note,
                      color: Color(0xFF6750A4),
                    ),
                  ),
                  title: Text(
                    catatan['judul']?.toString() ?? '-',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          catatan['isi']?.toString() ?? '-',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${catatan['tanggal'] ?? '-'} • ${catatan['kategori'] ?? '-'}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: id == null
                      ? null
                      : () async {
                          final result = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetailPage(
                                id: id,
                              ),
                            ),
                          );

                          if (result == true) {
                            refreshCatatan();
                          }
                        },
                ),
              );
            },
          ),
        );
      },
    );
  }
}
