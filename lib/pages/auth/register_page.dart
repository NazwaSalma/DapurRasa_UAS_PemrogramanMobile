import 'package:flutter/material.dart';

import '../../services/firebase_auth_service.dart';
import '../../services/notification_service.dart';

class RegisterPage extends StatefulWidget {
  final VoidCallback onGoLogin;

  const RegisterPage({
    super.key,
    required this.onGoLogin,
  });

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final FirebaseAuthService _authService = FirebaseAuthService();
  String username = '';
  String email = '';
  String password = '';
  String confirmPassword = '';
  bool showPassword = false;
  bool showConfirm = false;
  bool isLoading = false;
  String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      SizedBox(height: screenHeight * 0.035),

                      SizedBox(
                        height: 250,
                        width: double.infinity,
                        child: Image.asset(
                          'assets/images/login_header.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(
                                Icons.restaurant,
                                size: 80,
                                color: Color(0xFFf28a3f),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Buat Akun Baru',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFf28a3f),
                          letterSpacing: 0.5,
                        ),
                      ),

                      const SizedBox(height: 4),

                      const Text(
                        'Bergabung dan temukan resep terbaik!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF72706d),
                          letterSpacing: 0.5,
                        ),
                      ),

                      const SizedBox(height: 14),

                      if (errorMessage != null)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDECEA),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE57373)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline, color: Color(0xFFE57373), size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  errorMessage!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFFD32F2F),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      _buildInput(
                        icon: Icons.person_outline,
                        hint: 'Masukan Username',
                        keyboardType: TextInputType.text,
                        onChanged: (value) {
                          setState(() => username = value);
                        },
                      ),

                      const SizedBox(height: 14),

                      _buildInput(
                        icon: Icons.mail_outline,
                        hint: 'Masukan Email',
                        keyboardType: TextInputType.emailAddress,
                        onChanged: (value) {
                          setState(() => email = value);
                        },
                      ),

                      const SizedBox(height: 14),

                      _buildPasswordInput(
                        hint: 'Masukan Kata Sandi',
                        obscure: !showPassword,
                        onChanged: (value) {
                          setState(() => password = value);
                        },
                        onToggle: () {
                          setState(() => showPassword = !showPassword);
                        },
                        isVisible: showPassword,
                      ),

                      const SizedBox(height: 14),

                      _buildPasswordInput(
                        hint: 'Konfirmasi Kata Sandi',
                        obscure: !showConfirm,
                        onChanged: (value) {
                          setState(() => confirmPassword = value);
                        },
                        onToggle: () {
                          setState(() => showConfirm = !showConfirm);
                        },
                        isVisible: showConfirm,
                      ),

                      const SizedBox(height: 22),

                      GestureDetector(
                        onTap: isLoading ? null : () async {
                          setState(() {
                            errorMessage = null;
                            if (username.isEmpty && email.isEmpty && password.isEmpty && confirmPassword.isEmpty) {
                              errorMessage = 'Harap isi semua kolom pendaftaran terlebih dahulu';
                              return;
                            } else if (username.isEmpty) {
                              errorMessage = 'Harap isi Username terlebih dahulu';
                              return;
                            } else if (email.isEmpty) {
                              errorMessage = 'Harap isi Email terlebih dahulu';
                              return;
                            } else if (password.isEmpty) {
                              errorMessage = 'Harap isi Kata Sandi terlebih dahulu';
                              return;
                            } else if (confirmPassword.isEmpty) {
                              errorMessage = 'Harap konfirmasi Kata Sandi terlebih dahulu';
                              return;
                            }

                            if (username.length < 6) {
                              errorMessage = 'Username minimal 6 karakter';
                              return;
                            } else if (password.length < 6) {
                              errorMessage = 'Kata Sandi minimal 6 karakter';
                              return;
                            }

                            if (password != confirmPassword) {
                              errorMessage = 'Konfirmasi Kata Sandi tidak cocok';
                              return;
                            }
                          });

                          if (errorMessage == null) {
                            setState(() => isLoading = true);
                            try {
                              final user = await _authService.createUserWithEmailAndPassword(
                                email.trim(), 
                                password, 
                                username.trim()
                              );
                              
                              if (user != null) {
                                NotificationService().addNotification(
                                  user.uid,
                                  title: 'Selamat Bergabung!',
                                  message: 'Akun Anda berhasil dibuat. Selamat datang di Dapur Rasa.',
                                  type: 'system',
                                );
                              }
                              widget.onGoLogin();
                            } catch (e) {
                              setState(() {
                                errorMessage = e.toString().replaceAll('Exception: ', '');
                                isLoading = false;
                              });
                            }
                          }
                        },
                        child: Container(
                          width: double.infinity,
                          height: 52,
                          decoration: BoxDecoration(
                            color: isLoading ? Colors.grey : const Color(0xFFf28a3f),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isLoading ? Colors.grey : const Color(0xFFbf6a02),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.18),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Center(
                            child: isLoading
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                                  )
                                : const Text(
                                    'Daftar',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Sudah punya akun?',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF72706d),
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: widget.onGoLogin,
                            child: const Text(
                              'Masuk',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2b8905),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInput({
    required IconData icon,
    required String hint,
    required TextInputType keyboardType,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFd9d9d9).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFb8b8b8)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          Icon(icon, size: 22, color: const Color(0xFF8a8a8a)),
          const SizedBox(width: 14),
          Expanded(
            child: TextField(
              onChanged: onChanged,
              keyboardType: keyboardType,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: 11,
                  color: Colors.black.withValues(alpha: 0.45),
                  letterSpacing: 0.5,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              style: const TextStyle(fontSize: 12, letterSpacing: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordInput({
    required String hint,
    required bool obscure,
    required ValueChanged<String> onChanged,
    required VoidCallback onToggle,
    required bool isVisible,
  }) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFd9d9d9).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFb8b8b8)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          const Icon(Icons.lock_outline, size: 22, color: Color(0xFF8a8a8a)),
          const SizedBox(width: 14),
          Expanded(
            child: TextField(
              obscureText: obscure,
              onChanged: onChanged,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: 11,
                  color: Colors.black.withValues(alpha: 0.45),
                  letterSpacing: 0.5,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              style: const TextStyle(fontSize: 12, letterSpacing: 0.5),
            ),
          ),
          GestureDetector(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Icon(
                isVisible
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 20,
                color: const Color(0xFF8a8a8a),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
