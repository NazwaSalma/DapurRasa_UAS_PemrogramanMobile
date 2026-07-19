import 'package:flutter/material.dart';

import '../../services/firebase_auth_service.dart';
import '../../services/notification_service.dart';
import '../auth/register_page.dart';

class LoginPage extends StatefulWidget {
  final VoidCallback onGoRegister;

  const LoginPage({
    super.key,
    required this.onGoRegister,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final FirebaseAuthService _authService = FirebaseAuthService();
  String email = '';
  String password = '';
  bool showPassword = false;
  bool isLoading = false;
  String? errorMessage;
  String? successMessage;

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
                      SizedBox(height: screenHeight * 0.045),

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
                        'Selamat Datang!',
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
                        'Masuk untuk melanjutkan ke akun Anda.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF72706d),
                          letterSpacing: 0.5,
                        ),
                      ),

                      const SizedBox(height: 18),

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
                      if (successMessage != null)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF81C784)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_outline, color: Color(0xFF81C784), size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  successMessage!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF388E3C),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      _buildInput(
                        icon: Icons.email_outlined,
                        hint: 'Masukan Email',
                        obscureText: false,
                        onChanged: (value) {
                          setState(() {
                            email = value;
                            errorMessage = null;
                            successMessage = null;
                          });
                        },
                      ),

                      const SizedBox(height: 16),

                      _buildPasswordInput(
                        hint: 'Masukan Kata Sandi',
                        obscureText: !showPassword,
                        onChanged: (value) {
                          setState(() => password = value);
                        },
                        onToggle: () {
                          setState(() => showPassword = !showPassword);
                        },
                      ),

                      const SizedBox(height: 10),

                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: () {
                              _showForgotPasswordDialog();
                            },
                            child: const Text(
                              'Lupa Kata Sandi?',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2b8905),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      GestureDetector(
                        onTap: isLoading ? null : () async {
                          setState(() {
                            errorMessage = null;
                            successMessage = null;
                            if (email.isEmpty || password.isEmpty) {
                              errorMessage = 'Harap isi Email dan Kata Sandi terlebih dahulu';
                              return;
                            }
                            if (password.length < 6) {
                              errorMessage = 'Kata Sandi minimal 6 karakter';
                              return;
                            }
                          });

                          if (errorMessage == null) {
                            setState(() => isLoading = true);
                            try {
                              final user = await _authService.signInWithEmailAndPassword(email.trim(), password);
                              if (user != null) {
                                NotificationService().addNotification(
                                  user.uid,
                                  title: 'Berhasil Login',
                                  message: 'Selamat datang kembali! Anda berhasil login.',
                                  type: 'auth',
                                );
                              }
                              // Berhasil, StreamBuilder di main.dart akan otomatis merespon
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
                                    'Masuk',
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
                            'Belum punya akun?',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF72706d),
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: widget.onGoRegister,
                            child: const Text(
                              'Daftar di sini',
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

  void _showForgotPasswordDialog() {
    final TextEditingController emailCtrl = TextEditingController(text: email);
    bool isSending = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Lupa Kata Sandi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Masukkan email Anda untuk menerima tautan (Magic Link) reset kata sandi.', style: TextStyle(fontSize: 13)),
                const SizedBox(height: 16),
                TextField(
                  controller: emailCtrl,
                  decoration: InputDecoration(
                    hintText: 'Email Anda',
                    prefixIcon: const Icon(Icons.email_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal', style: TextStyle(color: Color(0xFF9b9b9b))),
              ),
              ElevatedButton(
                onPressed: isSending ? null : () async {
                  final targetEmail = emailCtrl.text.trim();
                  if (targetEmail.isEmpty) return;

                  setStateDialog(() => isSending = true);
                  try {
                    await _authService.sendPasswordResetEmail(targetEmail);
                    Navigator.pop(ctx);
                    setState(() {
                      successMessage = 'Tautan reset sandi telah dikirim ke $targetEmail. Silakan periksa kotak masuk atau spam Anda.';
                      errorMessage = null;
                    });
                  } catch (e) {
                    Navigator.pop(ctx);
                    setState(() {
                      errorMessage = e.toString().replaceAll('Exception: ', '');
                      successMessage = null;
                    });
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2b8905),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: isSending
                    ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Kirim Tautan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        }
      ),
    );
  }

  Widget _buildInput({
    required IconData icon,
    required String hint,
    required bool obscureText,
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
              obscureText: obscureText,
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
        ],
      ),
    );
  }

  Widget _buildPasswordInput({
    required String hint,
    required bool obscureText,
    required ValueChanged<String> onChanged,
    required VoidCallback onToggle,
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
              obscureText: obscureText,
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
                obscureText
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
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
