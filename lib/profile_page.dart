
import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const String nama = 'Rovalina Andini';
  static const String nim = '707012400111';
  static const String kelas = 'D4SIKC48-05';

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 25),
          CircleAvatar(
            radius: 55,
            backgroundColor: const Color(0xFFE8E0F8),
            child: const Icon(
              Icons.person_rounded,
              size: 65,
              color: Color(0xFF6750A4),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            nama,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Mahasiswa',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 30),
          _profileItem(
            icon: Icons.badge_outlined,
            title: 'NIM',
            value: nim,
          ),
          const SizedBox(height: 12),
          _profileItem(
            icon: Icons.school_outlined,
            title: 'Kelas',
            value: kelas,
          ),
          const SizedBox(height: 12),
          _profileItem(
            icon: Icons.apps_rounded,
            title: 'Aplikasi',
            value: 'DailyNote',
          ),
        ],
      ),
    );
  }

  Widget _profileItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      elevation: 0,
      color: Colors.white,
      child: ListTile(
        leading: Icon(
          icon,
          color: const Color(0xFF6750A4),
        ),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }
}
