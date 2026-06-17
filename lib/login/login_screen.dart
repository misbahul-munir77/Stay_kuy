import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Tambahkan import Firebase Auth
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';
import '../main.dart';
import '../core/api_service.dart';
import '../notification/notification_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controller untuk mengelola input teks
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  final _googleSignIn = GoogleSignIn.instance;

  static const String _usersCollection = 'users';

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // --- Logika Firebase Authentication ---
  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final email = _emailController.text.trim();
        final password = _passwordController.text.trim();

        // Proses autentikasi ke Firebase
        final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );

        final user = credential.user;
        if (user == null) {
          throw FirebaseAuthException(
            code: 'user-null',
            message: 'Login gagal. User tidak ditemukan.',
          );
        }

        // Cek akun di database (Firestore) sebelum masuk aplikasi
        await _assertUserAllowedToLogin(user.uid);

        // Jika berhasil dan widget masih aktif di tree
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const MainNavigator(initialIndex: 0),
            ),
          );

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Login berhasil!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } on FirebaseAuthException catch (e) {
        // Penanganan error spesifik dari Firebase untuk UX yang profesional
        String errorMessage = 'Terjadi kesalahan. Silakan coba lagi.';

        if (e.code == 'user-not-found' || e.code == 'invalid-email') {
          errorMessage = 'Email tidak ditemukan atau format tidak valid.';
        } else if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
          errorMessage = 'Email atau password salah!';
        } else if (e.code == 'user-disabled') {
          errorMessage = 'Akun ini telah dinonaktifkan. Hubungi admin.';
        } else if (e.code == 'network-request-failed') {
          errorMessage = 'Gagal terhubung. Periksa koneksi internet Anda.';
        } else if (e.code == 'too-many-requests') {
          errorMessage = 'Terlalu banyak percobaan. Coba lagi nanti.';
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red,
            ),
          );
        }
      } on FirebaseException catch (e) {
        String errorMessage = 'Terjadi kesalahan layanan. Silakan coba lagi.';

        if (e.plugin == 'cloud_firestore' && e.code == 'unavailable') {
          errorMessage =
              'Layanan database sedang sibuk/tidak tersedia. Coba lagi beberapa saat.';
        } else if (e.plugin == 'cloud_firestore' && e.code == 'permission-denied') {
          errorMessage =
              'Akun tidak punya izin akses data. Periksa aturan Firestore.';
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        // Penanganan error umum/tidak terduga
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Terjadi kesalahan sistem: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        // Pastikan loading dimatikan di akhir proses, baik sukses maupun gagal
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  Future<void> _assertUserAllowedToLogin(String uid) async {
    // 1. First, check status from MySQL REST API (our local primary database now)
    try {
      final mysqlUser = await ApiService.getUserStatus(uid);
      if (mysqlUser != null) {
        final isBlocked = mysqlUser['is_blocked'] == 1 || mysqlUser['is_blocked'] == true;
        final isActive = mysqlUser['is_active'] == 1 || mysqlUser['is_active'] == true;

        if (!isActive || isBlocked) {
          await FirebaseAuth.instance.signOut();
          throw Exception('Akun Anda tidak aktif / diblokir. Hubungi admin.');
        }

        // Sync FCM token to MySQL database
        await NotificationService.syncTokenForCurrentUser();
        return; // Success! Authorized via MySQL
      }
    } catch (e) {
      if (e.toString().contains('tidak aktif / diblokir')) {
        rethrow;
      }
      debugPrint('MySQL user status check failed/unavailable: $e');
    }

    // 2. Fallback to Firestore if MySQL lookup did not yield result (e.g. new user not synced yet)
    try {
      final snap = await _getUserDocWithRetry(uid);

      if (snap.exists) {
        final data = snap.data();
        final isActive = data?['isActive'];
        final isBlocked = data?['isBlocked'];

        final active = (isActive is bool) ? isActive : true;
        final blocked = (isBlocked is bool) ? isBlocked : false;

        if (!active || blocked) {
          await FirebaseAuth.instance.signOut();
          throw Exception('Akun Anda tidak aktif / diblokir. Hubungi admin.');
        }

        // Since Firestore succeeded, sync to MySQL now
        final name = data?['name'] ?? '';
        final email = data?['email'] ?? '';
        final phone = data?['phone'] ?? '';
        final photoUrl = data?['photoUrl'] ?? '';
        final provider = data?['provider'] ?? 'password';

        await ApiService.syncUser(
          uid: uid,
          name: name,
          email: email,
          phone: phone,
          photoUrl: photoUrl,
          provider: provider,
        );

        // Sync FCM token
        await NotificationService.syncTokenForCurrentUser();
        return;
      } else {
        await FirebaseAuth.instance.signOut();
        throw Exception(
          'Akun berhasil login, tetapi belum terdaftar di database. Silakan daftar atau hubungi admin.',
        );
      }
    } catch (e) {
      if (e.toString().contains('tidak aktif / diblokir') || e.toString().contains('belum terdaftar')) {
        rethrow;
      }
      debugPrint('Firestore fallback failed: $e');
      // If Firestore failed but FirebaseAuth succeeded and MySQL check was skipped/failed,
      // allow entry for offline/unconfigured Firestore resilience.
    }
  }

  Future<void> _handleGoogleLogin() async {
    setState(() => _isLoading = true);

    try {
      await _googleSignIn.initialize();
      final googleUser = await _googleSignIn.authenticate();

      final googleAuth = googleUser.authentication;
      final authCredential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final credential = await FirebaseAuth.instance.signInWithCredential(
        authCredential,
      );
      final user = credential.user;
      if (user == null) {
        throw Exception('Gagal mendapatkan akun Google.');
      }

      try {
        await FirebaseFirestore.instance.collection(_usersCollection).doc(user.uid).set({
          'uid': user.uid,
          'name': user.displayName,
          'email': user.email,
          'photoUrl': user.photoURL,
          'provider': 'google',
          'isActive': true,
          'isBlocked': false,
          'updatedAt': FieldValue.serverTimestamp(),
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (e) {
        debugPrint('Failed to save Google user details to Firestore: $e');
      }

      await _assertUserAllowedToLogin(user.uid);

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const MainNavigator(initialIndex: 0),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Login Google gagal: ${e.message ?? e.code}'),
          backgroundColor: Colors.red,
        ),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;
      String message = 'Layanan database sedang bermasalah.';
      if (e.plugin == 'cloud_firestore' && e.code == 'unavailable') {
        message = 'Layanan database sedang sibuk/tidak tersedia. Coba lagi.';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan login Google: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> _getUserDocWithRetry(
    String uid,
  ) async {
    const delays = <Duration>[
      Duration(milliseconds: 500),
      Duration(milliseconds: 1200),
      Duration(milliseconds: 2500),
    ];

    Object? lastError;

    for (var i = 0; i < delays.length; i++) {
      try {
        return await FirebaseFirestore.instance
            .collection(_usersCollection)
            .doc(uid)
            .get()
            .timeout(const Duration(seconds: 3));
      } catch (e) {
        final isTransient =
            e is FirebaseException && e.plugin == 'cloud_firestore' && e.code == 'unavailable';

        if (!isTransient || i == delays.length - 1) {
          rethrow;
        }

        lastError = e;
        await Future.delayed(delays[i]);
      }
    }

    throw lastError ?? Exception('Gagal mengambil data akun.');
  }

  @override
  Widget build(BuildContext context) {
    // Definisi style untuk label (Email, Password)
    final labelStyle = const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: Colors.black87,
    );

    // Definisi style untuk border field input
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: Colors.grey[300]!),
    );

    final focusedBorder = inputBorder.copyWith(
      borderSide: BorderSide(
        color: MyApp.primaryBlue,
        width: 2,
      ),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      // AppBar dihapus agar hanya gambar yang terlihat di atas
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // --- Header Gambar Aset ---
              Hero(
                tag: 'intro_image',
                child: Image.asset(
                  'assets/images/illustration.png',
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 250,
                      color: MyApp.primaryBlue.withOpacity(0.1),
                      child: Icon(
                        Icons.hotel,
                        size: 100,
                        color: MyApp.primaryBlue,
                      ),
                    );
                  },
                ),
              ),

              // --- Form Input ---
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Label Email
                    Text('Email', style: labelStyle),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Email tidak boleh kosong';
                        }
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                          return 'Format email tidak valid';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        hintText: 'Masukan Email',
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        prefixIcon: Icon(
                          Icons.person_outline,
                          color: Colors.grey[600],
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                        border: inputBorder,
                        enabledBorder: inputBorder,
                        focusedBorder: focusedBorder,
                        errorBorder: inputBorder.copyWith(
                          borderSide: const BorderSide(color: Colors.red),
                        ),
                        focusedErrorBorder: focusedBorder.copyWith(
                          borderSide: const BorderSide(color: Colors.red, width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Label Password
                    Text('Password', style: labelStyle),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: !_isPasswordVisible,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _handleLogin(),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Password tidak boleh kosong';
                        }
                        if (value.length < 6) {
                          return 'Password minimal 6 karakter';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        hintText: 'Masukan Password',
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        prefixIcon: Icon(
                          Icons.lock_outline,
                          color: Colors.grey[600],
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: Colors.grey[600],
                          ),
                          onPressed: () {
                            setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            });
                          },
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                        border: inputBorder,
                        enabledBorder: inputBorder,
                        focusedBorder: focusedBorder,
                        errorBorder: inputBorder.copyWith(
                          borderSide: const BorderSide(color: Colors.red),
                        ),
                        focusedErrorBorder: focusedBorder.copyWith(
                          borderSide: const BorderSide(color: Colors.red, width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Link "Lupa Password?"
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ForgotPasswordScreen(),
                            ),
                          );
                        },
                        child: Text(
                          'Lupa Password?',
                          style: TextStyle(
                            color: MyApp.primaryBlue,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // --- Tombol-Tombol ---

                    // Tombol "Lanjut" 
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MyApp.primaryBlue,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey[300],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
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
                                'Lanjut',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Tombol "Login Dengan Google"
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: _isLoading ? null : _handleGoogleLogin,
                        icon: Image.asset(
                          'assets/icons/google_logo.png',
                          height: 20.0,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.g_mobiledata,
                              size: 20,
                              color: Colors.grey[700],
                            );
                          },
                        ),
                        label: const Text(
                          'Login Dengan Google',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.grey[300]!),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // --- Footer Link Daftar ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Belum punya akun? ',
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey[700],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const RegisterScreen(),
                              ),
                            );
                          },
                          child: Text(
                            'Daftar',
                            style: TextStyle(
                              fontSize: 15,
                              color: MyApp.primaryBlue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}