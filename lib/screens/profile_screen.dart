
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nimController = TextEditingController();
  final _prodiController = TextEditingController();
  final _fakultasController = TextEditingController();
  final _universitasController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isEditing = false;
  bool _isComplete = false;

  final User? user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // Mengambil profil mahasiswa dari Firestore.
  Future<void> _loadProfile() async {
    try {
      if (user == null) return;

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .get();

      final data = doc.data() ?? {};

      _nimController.text = data['nim'] ?? '';
      _prodiController.text = data['prodi'] ?? '';
      _fakultasController.text = data['fakultas'] ?? '';
      _universitasController.text = data['universitas'] ?? '';

      _checkProfile();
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

  // Memeriksa apakah data profil sudah lengkap.
  void _checkProfile() {
    _isComplete =
        _nimController.text.trim().isNotEmpty &&
        _prodiController.text.trim().isNotEmpty &&
        _fakultasController.text.trim().isNotEmpty &&
        _universitasController.text.trim().isNotEmpty;
  }

  // Menyimpan atau memperbarui profil.
  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (user == null) return;

    setState(() {
      _isSaving = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .set({
        'nama': user!.displayName ?? '',
        'email': user!.email ?? '',
        'nim': _nimController.text.trim(),
        'prodi': _prodiController.text.trim(),
        'fakultas': _fakultasController.text.trim(),
        'universitas': _universitasController.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (!mounted) return;

      setState(() {
        _isComplete = true;
        _isEditing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil berhasil disimpan!'),
          backgroundColor: Colors.green,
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

  @override
  void dispose() {
    _nimController.dispose();
    _prodiController.dispose();
    _fakultasController.dispose();
    _universitasController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Colors.deepPurple,
        ),
      );
    }

    if (user == null) {
      return const Center(
        child: Text('Silakan login terlebih dahulu.'),
      );
    }

    final nama = user!.displayName ?? 'Nama belum diatur';
    final email = user!.email ?? '-';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 50,
            backgroundColor: Colors.deepPurple,
            child: Icon(
              Icons.person,
              size: 60,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 15),

          Text(
            nama,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 5),

          Text(
            email,
            style: const TextStyle(color: Colors.grey),
          ),

          const SizedBox(height: 25),

          if (!_isComplete && !_isEditing)
            _buildIncompleteProfile(),

          if (_isComplete && !_isEditing)
            _buildProfileDetails(),

          if (_isEditing)
            _buildEditForm(),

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
    );
  }

  // Tampilan ketika profil belum lengkap.
  Widget _buildIncompleteProfile() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(
              Icons.assignment_ind_outlined,
              size: 50,
              color: Colors.deepPurple,
            ),
            const SizedBox(height: 12),
            const Text(
              'Profil Belum Lengkap',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Lengkapi identitas mahasiswa kamu '
              'agar profil dapat ditampilkan.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
              child: const Text('Lengkapi Profil'),
            ),
          ],
        ),
      ),
    );
  }

  // Tampilan profil yang sudah tersimpan.
  Widget _buildProfileDetails() {
    return Column(
      children: [
        _infoCard(Icons.badge, 'NIM', _nimController.text),
        _infoCard(
          Icons.school,
          'Program Studi',
          _prodiController.text,
        ),
        _infoCard(
          Icons.account_balance,
          'Fakultas',
          _fakultasController.text,
        ),
        _infoCard(
          Icons.location_city,
          'Universitas',
          _universitasController.text,
        ),
        const SizedBox(height: 15),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _isEditing = true;
              });
            },
            icon: const Icon(Icons.edit),
            label: const Text('Edit Profil'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
        ),
      ],
    );
  }

  // Form untuk mengisi dan mengedit profil.
  Widget _buildEditForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          _buildField(_nimController, 'NIM', Icons.badge),
          _buildField(
            _prodiController,
            'Program Studi',
            Icons.school,
          ),
          _buildField(
            _fakultasController,
            'Fakultas',
            Icons.account_balance,
          ),
          _buildField(
            _universitasController,
            'Universitas',
            Icons.location_city,
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : _saveProfile,
              icon: const Icon(Icons.save),
              label: Text(
                _isSaving ? 'Menyimpan...' : 'Simpan Profil',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
          TextButton(
            onPressed: _isSaving
                ? null
                : () {
                    setState(() {
                      _isEditing = false;
                    });
                  },
            child: const Text('Batal'),
          ),
        ],
      ),
    );
  }

  Widget _buildField(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(
            icon,
            color: Colors.deepPurple,
          ),
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return '$label wajib diisi';
          }
          return null;
        },
      ),
    );
  }

  Widget _infoCard(
    IconData icon,
    String label,
    String value,
  ) {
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
