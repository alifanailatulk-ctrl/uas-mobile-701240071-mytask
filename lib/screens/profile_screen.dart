
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final User? user = FirebaseAuth.instance.currentUser;

  final _nimController = TextEditingController();
  final _prodiController = TextEditingController();
  final _fakultasController = TextEditingController();
  final _universitasController = TextEditingController();

  File? _profileImage;
  String _nama = '';

  bool _isLoading = true;
  bool _isEditing = false;
  bool _isSaving = false;
 

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _loadProfileImage();
  }

  @override
  void dispose() {
    _nimController.dispose();
    _prodiController.dispose();
    _fakultasController.dispose();
    _universitasController.dispose();
    super.dispose();
  }

 
  Future<void> _loadProfile() async {
    try {
      if (user == null) return;

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .get();

      final data = doc.data() ?? {};

_nama = data['nama'] ?? user!.displayName ?? 'Mahasiswa';

_nimController.text = data['nim'] ?? '';
      _prodiController.text = data['prodi'] ?? '';
      _fakultasController.text = data['fakultas'] ?? '';
      _universitasController.text = data['universitas'] ?? '';

     
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat profil: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadProfileImage() async {
    if (user == null) return;

    try {
      final directory = await getApplicationDocumentsDirectory();

      final files = directory.listSync().whereType<File>();

      File? savedImage;

      for (final file in files) {
        if (file.path.split(Platform.pathSeparator).last.startsWith(
              'profile_${user!.uid}.',
            )) {
          savedImage = file;
          break;
        }
      }

      if (mounted) {
        setState(() {
          _profileImage = savedImage;
        });
      }
    } catch (e) {
      debugPrint('Gagal memuat foto profil: $e');
    }
  }

  Future<void> _pickProfileImage() async {
    if (user == null) return;

    try {
      final picker = ImagePicker();

      final pickedImage = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (pickedImage == null) return;

      final directory = await getApplicationDocumentsDirectory();

      final extension = pickedImage.path.contains('.')
          ? '.${pickedImage.path.split('.').last}'
          : '.jpg';

      final newPath =
          '${directory.path}/profile_${user!.uid}$extension';

      // Hapus foto lama milik akun ini agar tidak tertukar.
      final files = directory.listSync().whereType<File>();

      for (final file in files) {
        final name = file.path.split(Platform.pathSeparator).last;

        if (name.startsWith('profile_${user!.uid}.')) {
          await file.delete();
        }
      }

      final savedImage = await File(pickedImage.path).copy(newPath);

      if (!mounted) return;

      setState(() {
        _profileImage = savedImage;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto profil berhasil diperbarui'),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memilih foto: $e')),
        );
      }
    }
  }

  Future<void> _saveProfile() async {
    if (user == null) return;

    if (_nimController.text.trim().isEmpty ||
        _prodiController.text.trim().isEmpty ||
        _fakultasController.text.trim().isEmpty ||
        _universitasController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua data profil wajib diisi'),
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .set({
        'nim': _nimController.text.trim(),
        'prodi': _prodiController.text.trim(),
        'fakultas': _fakultasController.text.trim(),
        'universitas': _universitasController.text.trim(),
      }, SetOptions(merge: true));

      

      if (!mounted) return;

      setState(() {
        _isEditing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil berhasil disimpan'),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan profil: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        enabled: _isEditing,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FC),
      appBar: AppBar(
        title: const Text('Profil Saya'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 15),

            CircleAvatar(
              radius: 55,
              backgroundColor: Colors.deepPurple.shade100,
              backgroundImage: _profileImage != null
                  ? FileImage(_profileImage!)
                  : null,
              child: _profileImage == null
                  ? const Icon(
                      Icons.person,
                      size: 60,
                      color: Colors.deepPurple,
                    )
                  : null,
            ),

            const SizedBox(height: 12),

            Column(
  children: [
    Text(
      _nama.isNotEmpty ? _nama : 'Mahasiswa',
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.deepPurple,
      ),
      textAlign: TextAlign.center,
    ),
    const SizedBox(height: 5),
    Text(
      user?.email ?? '',
      style: TextStyle(
        fontSize: 14,
        color: Colors.grey.shade600,
      ),
    ),
  ],
),

            TextButton.icon(
              onPressed: _pickProfileImage,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Ganti Foto Profil'),
            ),

            const SizedBox(height: 20),

            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Informasi Mahasiswa',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    _buildTextField(
                      label: 'NIM',
                      controller: _nimController,
                      icon: Icons.badge,
                      keyboardType: TextInputType.number,
                    ),

                    _buildTextField(
                      label: 'Program Studi',
                      controller: _prodiController,
                      icon: Icons.school,
                    ),

                    _buildTextField(
                      label: 'Fakultas',
                      controller: _fakultasController,
                      icon: Icons.account_balance,
                    ),

                    _buildTextField(
                      label: 'Universitas',
                      controller: _universitasController,
                      icon: Icons.apartment,
                    ),

                    const SizedBox(height: 10),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isSaving
                            ? null
                            : () {
                                if (_isEditing) {
                                  _saveProfile();
                                } else {
                                  setState(() {
                                    _isEditing = true;
                                  });
                                }
                              },
                        icon: _isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                _isEditing ? Icons.save : Icons.edit,
                              ),
                        label: Text(
                          _isSaving
                              ? 'Menyimpan...'
                              : _isEditing
                                  ? 'Simpan Profil'
                                  : 'Edit Profil',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),

                    if (_isEditing)
                      Center(
                        child: TextButton(
                          onPressed: () {
                            _loadProfile();
                            setState(() {
                              _isEditing = false;
                            });
                          },
                          child: const Text('Batal'),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'MyTask - Pengingat Tugas Kuliah',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
