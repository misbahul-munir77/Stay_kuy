import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../main.dart';
import '../core/api_service.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  // ── State ──────────────────────────────────────────────────────────────────
  final _formKey = GlobalKey<FormState>();

  final _nameController      = TextEditingController();
  final _usernameController  = TextEditingController();
  final _phoneController     = TextEditingController();
  final _emailController     = TextEditingController();
  final _addressController   = TextEditingController();

  String  _gender    = 'Female'; // 'Male' atau 'Female'
  File?   _imageFile;
  bool    _isLoading = true;
  bool    _isSaving  = false;

  User? get _user => FirebaseAuth.instance.currentUser;

  // ── Life-cycle ─────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  // ── Load profile ───────────────────────────────────────────────────────────
  /// Coba ambil data dari MySQL dulu. Kalau gagal, fallback ke Firestore.
  Future<void> _loadProfile() async {
    final user = _user;
    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    // Nilai default dari Firebase Auth
    String name     = user.displayName ?? '';
    String email    = user.email ?? '';
    String username = '';
    String phone    = '';
    String address  = '';
    String gender   = 'Female';

    // ── 1. MySQL ──────────────────────────────────────────────────────────────
    try {
      final data = await ApiService.getUserStatus(user.uid);
      if (data != null) {
        name     = (data['name']     as String?)?.trim() ?? name;
        email    = (data['email']    as String?)?.trim() ?? email;
        username = (data['username'] as String?)?.trim() ?? '';
        phone    = _stripCountryCode(data['phone'] as String? ?? '');
        address  = (data['address']  as String?)?.trim() ?? '';
        gender   = _normalizeGender(data['gender'] as String?);

        if (mounted) {
          setState(() {
            _nameController.text     = name;
            _usernameController.text = username;
            _emailController.text    = email;
            _phoneController.text    = phone;
            _addressController.text  = address;
            _gender    = gender;
            _isLoading = false;
          });
        }
        return; // berhasil dari MySQL – selesai
      }
    } catch (e) {
      debugPrint('[EditProfile] MySQL gagal, fallback ke Firestore: $e');
    }

    // ── 2. Firestore (fallback) ────────────────────────────────────────────
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 5));

      if (doc.exists) {
        final d = doc.data() ?? {};
        name     = (d['name']     as String?)?.trim() ?? name;
        email    = (d['email']    as String?)?.trim() ?? email;
        username = (d['username'] as String?)?.trim() ?? '';
        phone    = _stripCountryCode(d['phone'] as String? ?? '');
        address  = (d['address']  as String?)?.trim() ?? '';
        gender   = _normalizeGender(d['gender'] as String?);
      }
    } catch (e) {
      debugPrint('[EditProfile] Firestore gagal: $e');
    }

    if (mounted) {
      setState(() {
        _nameController.text     = name;
        _usernameController.text = username;
        _emailController.text    = email;
        _phoneController.text    = phone;
        _addressController.text  = address;
        _gender    = gender;
        _isLoading = false;
      });
    }
  }

  /// Hapus kode negara dan "0" di depan agar field hanya berisi angka lokal.
  /// Contoh: "+62812..." → "812...", "0812..." → "812..."
  String _stripCountryCode(String raw) {
    if (raw.isEmpty) return '';
    if (raw.startsWith('+62')) return raw.substring(3);
    if (raw.startsWith('+1'))  return raw.substring(2);
    if (raw.startsWith('+44')) return raw.substring(3);
    if (raw.startsWith('0'))   return raw.substring(1);
    return raw;
  }

  /// Normalisasi nilai gender ke 'Male' atau 'Female'.
  String _normalizeGender(String? raw) {
    final v = raw?.trim().toLowerCase() ?? '';
    if (v == 'male' || v == 'pria' || v == 'laki-laki') return 'Male';
    return 'Female';
  }

  // ── Pick image ─────────────────────────────────────────────────────────────
  Future<void> _pickImage() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (picked != null && mounted) {
        setState(() => _imageFile = File(picked.path));
      }
    } catch (e) {
      debugPrint('[EditProfile] Gagal pilih gambar: $e');
    }
  }

  // ── Save profile ───────────────────────────────────────────────────────────
  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    final user = _user;
    if (user == null) return;

    setState(() => _isSaving = true);
    try {
      // Gabungkan kode negara +62 dengan nomor lokal yang sudah bersih
      final rawPhone  = _phoneController.text.trim();
      final fullPhone = rawPhone.isEmpty ? '' : '+62$rawPhone';

      String? photoUrl;

      // ── 1. Upload avatar (jika dipilih) ─────────────────────────────────
      if (_imageFile != null) {
        final bytes       = await _imageFile!.readAsBytes();
        final base64Image = base64Encode(bytes);
        final relative    = await ApiService.uploadAvatar(
          uid: user.uid,
          base64Image: base64Image,
        );
        if (relative != null) {
          photoUrl = relative; // Kirim path relatif ke backend agar admin panel bisa baca dari localhost
          try { await user.updatePhotoURL('${ApiService.baseUrl}$relative'); } catch (_) {}
        }
      }

      // ── 2. Simpan ke Firestore ───────────────────────────────────────────
      final firestoreData = <String, dynamic>{
        'name'      : _nameController.text.trim(),
        'username'  : _usernameController.text.trim(),
        'email'     : _emailController.text.trim(),
        'phone'     : fullPhone,
        'address'   : _addressController.text.trim(),
        'gender'    : _gender,
        'updatedAt' : FieldValue.serverTimestamp(),
      };
      if (photoUrl != null) firestoreData['photoUrl'] = photoUrl;

      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set(firestoreData, SetOptions(merge: true))
            .timeout(const Duration(seconds: 5));
      } catch (e) {
        debugPrint('[EditProfile] Firestore save gagal: $e');
      }

      // ── 3. Sync ke MySQL ─────────────────────────────────────────────────
      await ApiService.syncUser(
        uid      : user.uid,
        name     : _nameController.text.trim(),
        email    : _emailController.text.trim(),
        phone    : fullPhone,
        address  : _addressController.text.trim(),
        provider : user.providerData.isNotEmpty
            ? user.providerData.first.providerId
            : 'password',
        photoUrl : photoUrl,
        username : _usernameController.text.trim(),
        gender   : _gender,
      );

      // ── 4. Update display name Firebase Auth ─────────────────────────────
      await user.updateDisplayName(_nameController.text.trim());

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil berhasil diperbarui ✓'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final photoURL = _user?.photoURL;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Edit Profil',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Foto profil ──────────────────────────────────────────
                    Center(
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Stack(
                          children: [
                            Container(
                              width: 110,
                              height: 110,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.grey.shade300,
                                  width: 3,
                                ),
                              ),
                              child: ClipOval(
                                child: _imageFile != null
                                    ? Image.file(_imageFile!, fit: BoxFit.cover)
                                    : (photoURL != null && photoURL.isNotEmpty)
                                        ? Image.network(
                                            photoURL,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                _avatarPlaceholder(),
                                          )
                                        : _avatarPlaceholder(),
                              ),
                            ),
                            Positioned(
                              bottom: 2,
                              right: 2,
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: MyApp.primaryBlue,
                                  shape: BoxShape.circle,
                                  border:
                                      Border.all(color: Colors.white, width: 2),
                                ),
                                child: const Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // ── Nama ─────────────────────────────────────────────────
                    _label('Nama'),
                    _inputField(
                      controller: _nameController,
                      hint: 'Masukkan nama lengkap',
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
                    ),

                    const SizedBox(height: 20),

                    // ── Username ──────────────────────────────────────────────
                    _label('Username'),
                    _inputField(
                      controller: _usernameController,
                      hint: 'Masukkan username',
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Username wajib diisi' : null,
                    ),

                    const SizedBox(height: 20),

                    // ── Jenis Kelamin ─────────────────────────────────────────
                    _label('Jenis Kelamin'),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: _boxDecoration(),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _gender,
                          isExpanded: true,
                          items: const [
                            DropdownMenuItem(value: 'Male',   child: Text('Laki-laki')),
                            DropdownMenuItem(value: 'Female', child: Text('Perempuan')),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _gender = v);
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ── No. Handphone ─────────────────────────────────────────
                    _label('Nomor Handphone'),
                    Row(
                      children: [
                        // Prefix kode negara (tetap +62)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 16),
                          decoration: _boxDecoration(),
                          child: const Text(
                            '+62',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Nomor lokal
                        Expanded(
                          child: _inputField(
                            controller: _phoneController,
                            hint: '812xxxx (tanpa 0 di depan)',
                            keyboardType: TextInputType.phone,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Nomor wajib diisi';
                              }
                              if (!RegExp(r'^\d{7,12}$').hasMatch(v.trim())) {
                                return 'Nomor tidak valid (7–12 digit)';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ── Alamat ──────────────────────────────────────────────────
                    _label('Alamat Lengkap'),
                    _inputField(
                      controller: _addressController,
                      hint: 'Masukkan alamat',
                      maxLines: 2,
                    ),

                    const SizedBox(height: 20),

                    // ── Email ─────────────────────────────────────────────────
                    _label('Email'),
                    _inputField(
                      controller: _emailController,
                      hint: 'email@contoh.com',
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Email wajib diisi' : null,
                    ),

                    const SizedBox(height: 36),

                    // ── Tombol Simpan ─────────────────────────────────────────
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MyApp.primaryBlue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Simpan Profil',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  // ── Helper widgets ─────────────────────────────────────────────────────────
  Widget _avatarPlaceholder() => Container(
        color: Colors.grey.shade200,
        child: Icon(Icons.person, size: 60, color: Colors.grey.shade400),
      );

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      );

  BoxDecoration _boxDecoration() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      );

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) =>
      Container(
        decoration: _boxDecoration(),
        child: TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          validator: validator,
        ),
      );
}
