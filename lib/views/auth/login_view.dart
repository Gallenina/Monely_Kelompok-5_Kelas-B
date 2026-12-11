
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../widgets/monely_text.dart';

import '../../controllers/auth_controller.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final AuthController authController = Get.find<AuthController>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final formKey = GlobalKey<FormState>();

  bool isPasswordVisible = false;

  // Nordic Forest Color Palette
  static const Color deepPine = Color(0xFF122B2A);
  static const Color forestMoss = Color(0xFF34645D);
  static const Color sageMist = Color(0xFFAABBA0);
  static const Color warmStone = Color(0xFFB9A88D);
  static const Color linen = Color(0xFFE8E1D5);
  static const Color snow = Color(0xFFF7F6EF);

    Future<void> _showActivateEmailDialog() async {
      final passwordController = TextEditingController();
      final confirmPasswordController = TextEditingController();

      try {
        final result = await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text('Aktifkan Login Email'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Buat password Monely untuk akun Google kamu.',
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password baru',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: confirmPasswordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Konfirmasi password',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final password = passwordController.text;
                    final confirmPassword =
                        confirmPasswordController.text;

                    if (password.length < 6) {
                      Get.snackbar(
                        'Password terlalu pendek',
                        'Password minimal 6 karakter.',
                      );
                      return;
                    }

                    if (password != confirmPassword) {
                      Get.snackbar(
                        'Password tidak cocok',
                        'Pastikan konfirmasi password sama.',
                      );
                      return;
                    }

                    Navigator.pop(dialogContext, true);
                  },
                  child: const Text('Lanjutkan'),
                ),
              ],
            );
          },
        );

        if (result == true) {
          await authController.activateEmailLogin(
            password: passwordController.text,
          );
        }
      } finally {
        passwordController.dispose();
        confirmPasswordController.dispose();
      }
    }


  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void handleLogin() {
    if (formKey.currentState!.validate()) {
      authController.login(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: snow,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 28,
              vertical: 24,
            ),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Logo dan nama aplikasi
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 75,
                          height: 75,
                          decoration: BoxDecoration(
                            color: deepPine,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Image.asset(
                          'assets/images/monely_logo.png',
                          width: 55,
                          height: 55,
                          fit: BoxFit.contain,
                        ),
                        ),
                        const SizedBox(height: 14),
                        const MonelyText(
                          text: 'Monely',
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: deepPine,
                        ),
                        const SizedBox(height: 5),
                        const MonelyText(
                        text: 'Ceritakan Keuanganmu Hari Ini!',
                        fontSize: 13,
                        color: forestMoss,
                        textAlign: TextAlign.center,
                      ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 45),

                  const MonelyText(
                    text: 'Welcome Back!',
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    color: deepPine,
                  ),
                  const SizedBox(height: 8),
                  const MonelyText(
                    text: 'Login untuk melanjutkan ke akun Monely kamu.',
                    fontSize: 14,
                    color: forestMoss,
                  ),

                  const SizedBox(height: 28),

                  // Email
                  const Text(
                    'Email',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: deepPine,
                    ),
                  ),
                  const SizedBox(height: 9),
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: 'Masukkan email kamu',
                      prefixIcon: const Icon(
                        Icons.email_outlined,
                        color: forestMoss,
                      ),
                      filled: true,
                      fillColor: linen.withValues(alpha: 0.45),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Email tidak boleh kosong';
                      }
                      if (!GetUtils.isEmail(value)) {
                        return 'Masukkan email yang valid';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // Password
                  const Text(
                    'Password',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: deepPine,
                    ),
                  ),
                  const SizedBox(height: 9),
                  TextFormField(
                    controller: passwordController,
                    obscureText: !isPasswordVisible,
                    decoration: InputDecoration(
                      hintText: 'Masukkan password',
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: forestMoss,
                      ),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            isPasswordVisible = !isPasswordVisible;
                          });
                        },
                        icon: Icon(
                          isPasswordVisible
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: forestMoss,
                        ),
                      ),
                      filled: true,
                      fillColor: linen.withValues(alpha: 0.45),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Password tidak boleh kosong';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 28),

                  // Tombol Login
                  Obx(
                    () => SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: authController.isLoading.value
                            ? null
                            : handleLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: deepPine,
                          foregroundColor: snow,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: authController.isLoading.value
                            ? const CircularProgressIndicator(
                                color: snow,
                              )
                            : const Text(
                                'Login',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Pembatas
                  const Row(
                    children: [
                      Expanded(child: Divider(color: warmStone)),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'atau masuk dengan',
                          style: TextStyle(
                            color: forestMoss,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: warmStone)),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // Login Google
                  Obx(
                    () => SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: OutlinedButton.icon(
                        onPressed: authController.isLoading.value
                            ? null
                            : authController.loginWithGoogle,
                        icon: const Icon(
                          Icons.g_mobiledata,
                          size: 30,
                          color: deepPine,
                        ),
                        label: const Text(
                          'Login dengan Google',
                          style: TextStyle(
                            color: deepPine,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: sageMist),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextButton(
                    onPressed: authController.isLoading.value
                        ? null
                        : _showActivateEmailDialog,
                    child: const Text(
                      'Sudah punya akun Google? Aktifkan Login Email & Password',
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Navigasi Register
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        const Text(
                          'Belum punya akun? ',
                          style: TextStyle(color: forestMoss),
                        ),
                        GestureDetector(
                          onTap: () {
                            Get.toNamed('/register');
                          },
                          child: const Text(
                            'Daftar sekarang',
                            style: TextStyle(
                              color: deepPine,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
