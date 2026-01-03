import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../database/database_helper.dart';
import '../models/profile_model.dart';
import '../utils/image_helper.dart';

class EditProfilScreen extends StatefulWidget {
  final String nama;
  final String hobi;
  final String tanggalLahir;
  final String fotoProfil;

  const EditProfilScreen({
    super.key,
    required this.nama,
    required this.hobi,
    required this.tanggalLahir,
    required this.fotoProfil,
  });

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  late TextEditingController namaController;
  late TextEditingController hobiController;
  late TextEditingController tanggalLahirController;
  late String fotoProfil;
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  late DatabaseHelper handler;

  @override
  void initState() {
    super.initState();
    handler = DatabaseHelper();
    namaController = TextEditingController(text: widget.nama);
    hobiController = TextEditingController(text: widget.hobi);
    tanggalLahirController = TextEditingController(text: widget.tanggalLahir);
    fotoProfil = widget.fotoProfil;
  }

  @override
  void dispose() {
    namaController.dispose();
    hobiController.dispose();
    tanggalLahirController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).colorScheme.primary,
              onPrimary: Theme.of(context).colorScheme.onPrimary,
              onSurface: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        // Format tanggal dengan nama bulan dalam bahasa Indonesia
        List<String> bulanIndonesia = [
          'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
          'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
        ];
        
        String tanggal = picked.day.toString().padLeft(2, '0');
        String bulan = bulanIndonesia[picked.month - 1];
        String tahun = picked.year.toString();
        
        tanggalLahirController.text = '$tanggal $bulan $tahun';
      });
    }
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.photo_library, color: Theme.of(context).colorScheme.primary),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt, color: Theme.of(context).colorScheme.primary),
                title: const Text('Ambil Foto'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              if (_imageFile != null || fotoProfil != "assets/images/default_profile.png")
                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: const Text('Hapus Foto', style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    _removeImage();
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      
      if (image != null) {
        // Check if image file exists
        final imageFile = File(image.path);
        if (!await imageFile.exists()) {
          throw Exception('Selected image file does not exist');
        }
        
        // Save image to local storage
        final String savedPath = await ImageHelper.saveImageToLocal(imageFile);
        
        if (mounted) {
          setState(() {
            _imageFile = File(savedPath);
            fotoProfil = savedPath;
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(source == ImageSource.camera 
                  ? 'Foto berhasil diambil' 
                  : 'Gambar berhasil dipilih'),
              backgroundColor: Colors.teal,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _removeImage() async {
    try {
      // Delete old image file if it exists
      if (ImageHelper.isLocalImage(fotoProfil)) {
        await ImageHelper.deleteImage(fotoProfil);
      }
      
      if (mounted) {
        setState(() {
          _imageFile = null;
          fotoProfil = "assets/images/default_profile.png";
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto berhasil dihapus'),
            backgroundColor: Colors.teal,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting image: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  ImageProvider? _getImageProvider() {
    if (_imageFile != null) {
      return FileImage(_imageFile!);
    } else if (fotoProfil != "assets/images/default_profile.png") {
      // Jika fotoProfil adalah path file lokal
      if (fotoProfil.startsWith('/')) {
        return FileImage(File(fotoProfil));
      }
      // Jika fotoProfil adalah URL
      return NetworkImage(fotoProfil);
    }
    return null;
  }

  Future<void> _saveProfile() async {
    if (namaController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama tidak boleh kosong'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (hobiController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hobi tidak boleh kosong'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (tanggalLahirController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tanggal lahir tidak boleh kosong'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      // Validate input data
      final nama = namaController.text.trim();
      final hobi = hobiController.text.trim();
      final tanggalLahir = tanggalLahirController.text.trim();
      
      if (nama.isEmpty || hobi.isEmpty || tanggalLahir.isEmpty) {
        throw Exception('All fields must be filled');
      }
      
      // Create profile model
      final profile = ProfileModel(
        nama: nama,
        hobi: hobi,
        tanggalLahir: tanggalLahir,
        fotoProfil: fotoProfil.isNotEmpty ? fotoProfil : "assets/images/default_profile.png",
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      );

      // Save to database
      await handler.saveProfile(profile);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profil berhasil disimpan'),
            backgroundColor: Colors.teal,
            duration: Duration(seconds: 2),
          ),
        );

        // Kembalikan data yang telah diedit
        Navigator.pop(context, {
          'nama': nama,
          'hobi': hobi,
          'tanggalLahir': tanggalLahir,
          'fotoProfil': fotoProfil,
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving profile: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profil'),
        actions: [
          TextButton(
            onPressed: _saveProfile,
            child: const Text(
              'Simpan',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            
            // Foto Profil dengan tombol edit
            GestureDetector(
              onTap: _showImagePicker,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey,
                      spreadRadius: 2,
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 55,
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      backgroundImage: _getImageProvider(),
                      child: _getImageProvider() == null
                          ? Icon(
                              Icons.person,
                              size: 60,
                              color: Theme.of(context).colorScheme.primary,
                            )
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(8),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 10),
            Text(
              'Ketuk untuk mengubah foto',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
            
            const SizedBox(height: 40),
            
            // Form Edit
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Field Nama
                    TextFormField(
                      controller: namaController,
                      decoration: InputDecoration(
                        labelText: 'Nama',
                        prefixIcon: Icon(Icons.person, color: Theme.of(context).colorScheme.primary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Field Hobi
                    TextFormField(
                      controller: hobiController,
                      decoration: InputDecoration(
                        labelText: 'Hobi',
                        prefixIcon: Icon(Icons.favorite, color: Theme.of(context).colorScheme.primary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Field Tanggal Lahir
                    TextFormField(
                      controller: tanggalLahirController,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: 'Tanggal Lahir',
                        prefixIcon: Icon(Icons.cake, color: Theme.of(context).colorScheme.primary),
                        suffixIcon: IconButton(
                          onPressed: _selectDate,
                          icon: Icon(Icons.calendar_today, color: Theme.of(context).colorScheme.primary),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Tombol Simpan
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Simpan Perubahan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
