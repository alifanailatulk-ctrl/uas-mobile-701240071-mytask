
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 55,
                backgroundColor: Colors.deepPurple,
                child: Icon(
                  Icons.person,
                  size: 65,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'Alifa Nailatul Kamila',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Mahasiswa',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 15,
                ),
              ),

              const SizedBox(height: 25),

              _profileInfo(Icons.badge, 'NIM', '701240071'),
              _profileInfo(
                Icons.school,
                'Program Studi',
                'Sistem Informasi',
              ),
              _profileInfo(
                Icons.account_balance,
                'Universitas',
                'UIN Sultan Thaha Saifuddin Jambi',
              ),

              const SizedBox(height: 25),

              const Divider(),

              const Text(
                'MyTask',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Aplikasi Pengingat Tugas Kuliah untuk '
                'membantu mahasiswa mengatur dan mengingat '
                'tenggat waktu tugas.',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 15),

              const Text(
                'Versi 1.0.0',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileInfo(IconData icon, String label, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Colors.deepPurple),
        title: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(value),
      ),
    );
  }
}
