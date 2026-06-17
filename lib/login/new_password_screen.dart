// PERBAIKAN: Tambahkan baris ini

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

// REVISI 1: Tambahkan import untuk halaman sukses

import 'password_changed_screen.dart';

class NewPasswordScreen extends StatefulWidget {
  final String verifiedEmail;
  final String phoneNumber;

  const NewPasswordScreen({
    super.key,
    required this.verifiedEmail,
    required this.phoneNumber,
  });

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  final _newPasswordController = TextEditingController();

  final _confirmPasswordController = TextEditingController();

  bool _isNewPasswordVisible = false;

  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _newPasswordController.dispose();

    _confirmPasswordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Style untuk label di atas field

    final labelStyle = TextStyle(
      fontSize: 14,

      fontWeight: FontWeight.w600,

      color: Colors.black,
    );

    // Style untuk border field

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),

      borderSide: BorderSide(color: Colors.grey[300]!),
    );

    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: Text(
          'Lupa Password',

          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),

        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),

          onPressed: () => Navigator.of(context).pop(),
        ),

        backgroundColor: Colors.grey[100],

        elevation: 0,
      ),

      body: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),

                  topRight: Radius.circular(30),
                ),
              ),

              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,

                  vertical: 32.0,
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,

                  children: [
                    // 1. Judul
                    Text(
                      'Masukkan Password Baru Anda',

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        fontSize: 22,

                        fontWeight: FontWeight.bold,

                        color: Colors.black,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // 2. Subjudul
                    Text(
                      'Masukkan password baru anda. Pastikan password anda kuat. Disarankan untuk menggunakan kombinasi karakter alfabet, nomor, dan karakter spesial lain.',

                      textAlign: TextAlign.center,

                      style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                    ),

                    const SizedBox(height: 24),

                    // 3. Ilustrasi Aset
                    Image.asset(
                      'assets/images/new_password_illustration.png',

                      height: 200,

                      fit: BoxFit.contain,
                    ),

                    const SizedBox(height: 24),

                    // 4. Field Password Baru
                    Align(
                      alignment: Alignment.centerLeft,

                      child: Text('Password', style: labelStyle),
                    ),

                    const SizedBox(height: 8),

                    TextFormField(
                      controller: _newPasswordController,

                      obscureText: !_isNewPasswordVisible,

                      decoration: InputDecoration(
                        hintText: '••••••••••',

                        filled: true,

                        fillColor: Colors.grey[50],

                        border: inputBorder,

                        enabledBorder: inputBorder,

                        focusedBorder: inputBorder.copyWith(
                          borderSide: BorderSide(
                            color: Color(0xFF0095F6),

                            width: 2,
                          ),
                        ),

                        prefixIcon: Icon(
                          Icons.key_outlined,

                          color: Colors.grey[600],
                        ),

                        suffixIcon: IconButton(
                          icon: Icon(
                            _isNewPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,

                            color: Colors.grey[600],
                          ),

                          onPressed: () {
                            setState(() {
                              _isNewPasswordVisible = !_isNewPasswordVisible;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 5. Field Konfirmasi Password
                    Align(
                      alignment: Alignment.centerLeft,

                      child: Text('Konfirmasi Password', style: labelStyle),
                    ),

                    const SizedBox(height: 8),

                    TextFormField(
                      controller: _confirmPasswordController,

                      obscureText: !_isConfirmPasswordVisible,

                      decoration: InputDecoration(
                        hintText: '••••••••••',

                        filled: true,

                        fillColor: Colors.grey[50],

                        border: inputBorder,

                        enabledBorder: inputBorder,

                        focusedBorder: inputBorder.copyWith(
                          borderSide: BorderSide(
                            color: Color(0xFF0095F6),

                            width: 2,
                          ),
                        ),

                        prefixIcon: Icon(
                          Icons.key_outlined,

                          color: Colors.grey[600],
                        ),

                        suffixIcon: IconButton(
                          icon: Icon(
                            _isConfirmPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,

                            color: Colors.grey[600],
                          ),

                          onPressed: () {
                            setState(() {
                              _isConfirmPasswordVisible =
                                  !_isConfirmPasswordVisible;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // 6. Tombol "Ubah"
                    SizedBox(
                      width: double.infinity,

                      height: 50,

                      child: ElevatedButton(
                        // REVISI 2: Ubah 'onPressed' untuk navigasi
                        onPressed: _isLoading ? null : _submitPasswordReset,

                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : const Text(
                                'Ubah',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF0095F6), // Biru

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              50.0,
                            ), // Sangat bulat
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitPasswordReset() async {
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();
    if (newPassword.length < 6) {
      _show('Password minimal 6 karakter.');
      return;
    }
    if (newPassword != confirmPassword) {
      _show('Konfirmasi password tidak sama.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      final canUpdateDirectly =
          currentUser != null &&
          currentUser.email != null &&
          currentUser.email!.toLowerCase() ==
              widget.verifiedEmail.toLowerCase();

      if (canUpdateDirectly) {
        await currentUser.updatePassword(newPassword);
      } else if (widget.verifiedEmail.isNotEmpty) {
        await FirebaseAuth.instance.setLanguageCode('id');
        await FirebaseAuth.instance.sendPasswordResetEmail(
          email: widget.verifiedEmail,
        );
      } else {
        throw Exception(
          'Akun ini tidak memiliki email, tidak bisa reset password email.',
        );
      }

      await FirebaseAuth.instance.signOut();
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const PasswordChangedScreen()),
      );
    } on FirebaseAuthException catch (e) {
      _show('Gagal mengubah password: ${e.message ?? e.code}');
    } catch (e) {
      _show('Terjadi kesalahan: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _show(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
