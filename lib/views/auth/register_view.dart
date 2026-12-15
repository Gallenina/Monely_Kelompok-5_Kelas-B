import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../widgets/monely_text.dart';
import '../../widgets/app_colors.dart';

import '../../controllers/auth_controller.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final AuthController authController = Get.find<AuthController>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final formKey = GlobalKey<FormState>();

  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void handleRegister() {
    if (formKey.currentState!.validate()) {
      authController.register(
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
                  // Logo Monely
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
                    text: 'Create Account',
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    color: AppColors.deepPine,
                  ),
                  const SizedBox(height: 8),
                  const MonelyText(
                    text: 'Buat akun Monely dan mulai kelola keuanganmu.',
                    fontSize: 14,
                    color: AppColors.forestMoss,
                  ),

                  const SizedBox(height: 28),

                  // Nama
                  const MonelyText(
                    text: 'Nama Lengkap',
                    fontWeight: FontWeight.w600,
                    color: AppColors.deepPine,
                    fontSize: 14,
                  ),
                  const SizedBox(height: 9),
                  TextFormField(
                    controller: nameController,
                    decoration: InputDecoration(
                      hintText: 'Masukkan nama lengkap',
                      prefixIcon: const Icon(
                        Icons.person_outline,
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
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama tidak boleh kosong';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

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
                      hintText: 'Buat password',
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
                      if (value.length < 6) {
                        return 'Password minimal 6 karakter';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // Konfirmasi Password
                  const MonelyText(
                    text: 'Konfirmasi Password',
                    fontWeight: FontWeight.w600,
                    color: AppColors.deepPine,
                    fontSize: 14,
                  ),
                  const SizedBox(height: 9),
                  TextFormField(
                    controller: confirmPasswordController,
                    obscureText: !isConfirmPasswordVisible,
                    decoration: InputDecoration(
                      hintText: 'Ulangi password',
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: AppColors.forestMoss,
                      ),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            isConfirmPasswordVisible =
                                !isConfirmPasswordVisible;
                          });
                        },
                        icon: Icon(
                          isConfirmPasswordVisible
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
                        return 'Konfirmasi password tidak boleh kosong';
                      }
                      if (value != passwordController.text) {
                        return 'Password tidak cocok';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 28),

                  // Tombol Register
                  Obx(
                    () => SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: authController.isLoading.value
                            ? null
                            : handleRegister,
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
                                text: 'Daftar',
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.snow,
                              ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Kembali ke Login
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        const MonelyText(
                          text: 'Sudah punya akun? ',
                          color: AppColors.forestMoss,
                          fontSize: 14,
                        ),
                        GestureDetector(
                          onTap: () => Get.back(),
                          child: const MonelyText(
                            text: 'Login',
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
