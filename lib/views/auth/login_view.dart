import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../widgets/monely_text.dart';
import '../../widgets/app_colors.dart';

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

  Future<void> _showActivateEmailDialog() async {
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    try {
      final result = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const MonelyText(text: 'Aktifkan Login Email', fontSize: 14),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const MonelyText(
                  text: 'Buat password Monely untuk akun Google kamu.',
                  fontSize: 14,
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
                child: const MonelyText(text: 'Batal', fontSize: 14),
              ),
              ElevatedButton(
                onPressed: () {
                  final password = passwordController.text;
                  final confirmPassword = confirmPasswordController.text;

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
                child: const MonelyText(text: 'Lanjutkan', fontSize: 14),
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
      backgroundColor: AppColors.snow,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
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
                            color: AppColors.deepPine,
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
                          color: AppColors.deepPine,
                        ),
                        const SizedBox(height: 5),
                        const MonelyText(
                          text: 'Ceritakan Keuanganmu Hari Ini!',
                          fontSize: 13,
                          color: AppColors.forestMoss,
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
                    color: AppColors.deepPine,
                  ),
                  const SizedBox(height: 8),
                  const MonelyText(
                    text: 'Login untuk melanjutkan ke akun Monely kamu.',
                    fontSize: 14,
                    color: AppColors.forestMoss,
                  ),

                  const SizedBox(height: 28),

                  // Email
                  const MonelyText(
                    text: 'Email',
                    fontWeight: FontWeight.w600,
                    color: AppColors.deepPine,
                    fontSize: 14,
                  ),
                  const SizedBox(height: 9),
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: 'Masukkan email kamu',
                      prefixIcon: const Icon(
                        Icons.email_outlined,
                        color: AppColors.forestMoss,
                      ),
                      filled: true,
                      fillColor: AppColors.linen.withValues(alpha: 0.45),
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
                  const MonelyText(
                    text: 'Password',
                    fontWeight: FontWeight.w600,
                    color: AppColors.deepPine,
                    fontSize: 14,
                  ),
                  const SizedBox(height: 9),
                  TextFormField(
                    controller: passwordController,
                    obscureText: !isPasswordVisible,
                    decoration: InputDecoration(
                      hintText: 'Masukkan password',
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: AppColors.forestMoss,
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
                          color: AppColors.forestMoss,
                        ),
                      ),
                      filled: true,
                      fillColor: AppColors.linen.withValues(alpha: 0.45),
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
                          backgroundColor: AppColors.deepPine,
                          foregroundColor: AppColors.snow,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: authController.isLoading.value
                            ? const CircularProgressIndicator(
                                color: AppColors.snow,
                              )
                            : const MonelyText(
                                text: 'Login',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.snow,
                              ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Pembatas
                  const Row(
                    children: [
                      Expanded(child: Divider(color: AppColors.warmStone)),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: MonelyText(
                          text: 'atau masuk dengan',
                          color: AppColors.forestMoss,
                          fontSize: 12,
                        ),
                      ),
                      Expanded(child: Divider(color: AppColors.warmStone)),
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
                          color: AppColors.deepPine,
                        ),
                        label: const MonelyText(
                          text: 'Login dengan Google',
                          color: AppColors.deepPine,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.sageMist),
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
                    child: const MonelyText(
                      text: 'Sudah punya akun Google? Aktifkan Login Email & Password',
                      fontSize: 14,
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Navigasi Register
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        const MonelyText(
                          text: 'Belum punya akun? ',
                          color: AppColors.forestMoss,
                          fontSize: 14,
                        ),
                        GestureDetector(
                          onTap: () {
                            Get.toNamed('/register');
                          },
                          child: const MonelyText(
                            text: 'Daftar sekarang',
                            color: AppColors.deepPine,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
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
