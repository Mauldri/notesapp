import 'package:flutter/material.dart';
import 'dart:io';
import 'editprofil.dart';
import '../database/database_helper.dart';
import '../utils/image_helper.dart';
import '../utils/debug_helper.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  late DatabaseHelper handler;
  String nama = "John Doe";
  String hobi = "Membaca dan Menulis";
  String tanggalLahir = "01 Januari 1995";
  String fotoProfil = "assets/images/default_profile.png"; // Default profile image
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    handler = DatabaseHelper();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      // Check if profiles table exists
      final tableExists = await handler.isProfilTableExists();
      if (!tableExists) {
        print('Profiles table does not exist, using default values');
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
        return;
      }

      final profile = await handler.getProfile();
      if (profile != null && mounted) {
        setState(() {
          nama = profile.nama.isNotEmpty ? profile.nama : "John Doe";
          hobi = profile.hobi.isNotEmpty ? profile.hobi : "Membaca dan Menulis";
          tanggalLahir = profile.tanggalLahir.isNotEmpty ? profile.tanggalLahir : "01 Januari 1995";
          fotoProfil = profile.fotoProfil.isNotEmpty ? profile.fotoProfil : "assets/images/default_profile.png";
          isLoading = false;
        });
        print('Profile loaded successfully: ${profile.nama}');
      } else {
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
        print('No profile found, using default values');
      }
    } catch (e) {
      print('Error loading profile: $e');
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading profile: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Profil'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            onPressed: () => DebugHelper.showDatabaseInfo(context),
            icon: const Icon(Icons.info),
          ),
          IconButton(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditProfilScreen(
                    nama: nama,
                    hobi: hobi,
                    tanggalLahir: tanggalLahir,
                    fotoProfil: fotoProfil,
                  ),
                ),
              );
              
              if (result != null && mounted) {
                // Reload profile data from database
                _loadProfile();
              }
            },
            icon: const Icon(Icons.edit),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Foto Profil Bulat
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.3),
                    spreadRadius: 2,
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 70,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                backgroundImage: _getImageProvider(),
                child: _getImageProvider() == null
                    ? Icon(
                        Icons.person,
                        size: 80,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 30),
            
            // Card untuk informasi profil
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Nama
                    _buildInfoRow(
                      icon: Icons.person,
                      label: "Nama",
                      value: nama,
                    ),
                    const Divider(height: 30),
                    
                    // Hobi
                    _buildInfoRow(
                      icon: Icons.favorite,
                      label: "Hobi",
                      value: hobi,
                    ),
                    const Divider(height: 30),
                    
                    // Tanggal Lahir
                    _buildInfoRow(
                      icon: Icons.cake,
                      label: "Tanggal Lahir",
                      value: tanggalLahir,
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Tombol Edit Profil
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditProfilScreen(
                        nama: nama,
                        hobi: hobi,
                        tanggalLahir: tanggalLahir,
                        fotoProfil: fotoProfil,
                      ),
                    ),
                  );
                  
                  if (result != null && mounted) {
                    // Reload profile data from database
                    _loadProfile();
                  }
                },
                icon: const Icon(Icons.edit),
                label: const Text(
                  'Edit Profil',
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
          size: 24,
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  ImageProvider? _getImageProvider() {
    if (fotoProfil != "assets/images/default_profile.png") {
      // Jika fotoProfil adalah path file lokal
      if (ImageHelper.isLocalImage(fotoProfil)) {
        return FileImage(File(fotoProfil));
      }
      // Jika fotoProfil adalah URL
      return NetworkImage(fotoProfil);
    }
    return null;
  }
}
