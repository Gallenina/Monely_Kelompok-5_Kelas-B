
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../widgets/app_colors.dart';
import '../../widgets/monely_text.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final AuthController authController =
      Get.find<AuthController>();

  // EDIT NAMA PROFIL
  Future<void> editName() async {
    String name =
        authController.user.value?.displayName ?? '';

    final result = await Get.dialog<String>(
      AlertDialog(
        backgroundColor: AppColors.snow,
        title: const MonelyText(
          text: 'Edit Nama Profil',
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        content: TextFormField(
          initialValue: name,
          autofocus: true,
          onChanged: (value) => name = value,
          decoration: InputDecoration(
            hintText: 'Masukkan nama lengkap',
            filled: true,
            fillColor: AppColors.linen,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const MonelyText(
              text: 'Batal',
              color: AppColors.forestMoss,
              fontSize: 14,
            ),
          ),
          ElevatedButton(
            onPressed: () {
              if (name.trim().isEmpty) {
                Get.snackbar(
                  'Perhatian',
                  'Nama tidak boleh kosong.',
                );
                return;
              }

              Get.back(result: name.trim());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepPine,
              foregroundColor: AppColors.snow,
            ),
            child: const MonelyText(
              text: 'Simpan',
              color: AppColors.snow,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );

    if (result != null && mounted) {
      await authController.updateDisplayName(result);
    }
  }

  // MENGAKTIFKAN EMAIL DAN PASSWORD
  Future<void> activatePassword() async {
    String password = '';
    String confirmation = '';

    final result = await Get.dialog<String>(
      AlertDialog(
        backgroundColor: AppColors.snow,
        scrollable: true,
        title: const MonelyText(
          text: 'Aktifkan Login Email',
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MonelyText(
              text:
                  'Buat password agar kamu dapat masuk '
                  'menggunakan email dan password.',
              fontSize: 14,
            ),
            const SizedBox(height: 20),
            TextField(
              obscureText: true,
              onChanged: (value) => password = value,
              decoration: const InputDecoration(
                labelText: 'Password baru',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              obscureText: true,
              onChanged: (value) => confirmation = value,
              decoration: const InputDecoration(
                labelText: 'Konfirmasi password',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const MonelyText(
              text: 'Batal',
              color: AppColors.forestMoss,
              fontSize: 14,
            ),
          ),
          ElevatedButton(
            onPressed: () {
              if (password.length < 6) {
                Get.snackbar(
                  'Perhatian',
                  'Password minimal 6 karakter.',
                );
                return;
              }

              if (password != confirmation) {
                Get.snackbar(
                  'Perhatian',
                  'Password tidak cocok.',
                );
                return;
              }

              Get.back(result: password);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepPine,
              foregroundColor: AppColors.snow,
            ),
            child: const MonelyText(
              text: 'Aktifkan',
              color: AppColors.snow,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );

    if (result != null && mounted) {
      await authController.linkEmailPassword(
        password: result,
      );
    }
  }

  // KONFIRMASI LOGOUT
  Future<void> confirmLogout() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: AppColors.snow,
        title: const MonelyText(
          text: 'Keluar dari Akun?',
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        content: const MonelyText(
          text:
              'Apakah kamu yakin ingin keluar '
              'dari akun Monely?',
          fontSize: 14,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const MonelyText(
              text: 'Batal',
              color: AppColors.forestMoss,
              fontSize: 14,
            ),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepPine,
              foregroundColor: AppColors.snow,
            ),
            child: const MonelyText(
              text: 'Keluar',
              color: AppColors.snow,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      Get.back();
      await authController.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.snow,
      appBar: AppBar(
        backgroundColor: AppColors.snow,
        foregroundColor: AppColors.deepPine,
        elevation: 0,
        centerTitle: true,
        title: const MonelyText(
          text: 'Profil Saya',
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: Obx(() {
        final user = authController.user.value;
        final isLoading =
            authController.isLoading.value;

        if (user == null) {
          return const Center(
            child: MonelyText(
              text: 'Pengguna belum login.',
            ),
          );
        }

        final email = user.email ?? '-';

        final name = user.displayName ??
            (email != '-'
                ? email.split('@').first
                : 'Pengguna');

        final photoUrl = user.photoURL;

        final providers = user.providerData
            .map((provider) => provider.providerId)
            .toList();

        final hasGoogle =
            providers.contains('google.com');

        final hasPassword =
            providers.contains('password');

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // FOTO DAN IDENTITAS PENGGUNA
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 45,
                      backgroundColor: AppColors.linen,
                      child: ClipOval(
                        child: photoUrl != null &&
                                photoUrl.isNotEmpty
                            ? Image.network(
                                photoUrl,
                                width: 90,
                                height: 90,
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.person_outline,
                                    size: 45,
                                    color: AppColors.forestMoss,
                                  );
                                },
                              )
                            : const Icon(
                                Icons.person_outline,
                                size: 45,
                                color: AppColors.forestMoss,
                              ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    MonelyText(
                      text: name,
                      textAlign: TextAlign.center,
                      color: AppColors.deepPine,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),

                    const SizedBox(height: 5),

                    MonelyText(
                      text: email,
                      textAlign: TextAlign.center,
                      color: AppColors.forestMoss,
                      fontSize: 14,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // INFORMASI AKUN
              const MonelyText(
                text: 'Informasi Akun',
                color: AppColors.deepPine,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),

              const SizedBox(height: 14),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    _infoItem(
                      icon: Icons.person_outline,
                      label: 'Nama Lengkap',
                      value: user.displayName?.isNotEmpty == true
                          ? user.displayName!
                          : 'Belum diatur',
                      trailing: IconButton(
                        onPressed:
                            isLoading ? null : editName,
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: AppColors.forestMoss,
                          size: 20,
                        ),
                      ),
                    ),

                    const Divider(
                      color: AppColors.linen,
                    ),

                    _infoItem(
                      icon: Icons.email_outlined,
                      label: 'Email',
                      value: email,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // METODE LOGIN
              const MonelyText(
                text: 'Metode Login',
                color: AppColors.deepPine,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),

              const SizedBox(height: 5),

              const MonelyText(
                text: 'Kelola metode masuk ke akun Monely.',
                color: AppColors.forestMoss,
                fontSize: 12,
              ),

              const SizedBox(height: 14),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    _loginMethod(
                      icon: Icons.email_outlined,
                      title: 'Email & Password',
                      connected: hasPassword,
                      buttonLabel: 'Aktifkan',
                      onPressed: isLoading
                          ? null
                          : activatePassword,
                    ),

                    const Divider(
                      color: AppColors.linen,
                    ),

                    _loginMethod(
                      icon: Icons.g_mobiledata,
                      title: 'Google',
                      connected: hasGoogle,
                      buttonLabel: 'Hubungkan',
                      onPressed: isLoading
                          ? null
                          : authController.linkGoogleAccount,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              // TOMBOL LOGOUT
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed:
                      isLoading ? null : confirmLogout,
                  icon: const Icon(Icons.logout),
                  label: const MonelyText(
                    text: 'Keluar dari Akun',
                    color: AppColors.snow,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepPine,
                    foregroundColor: AppColors.snow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 35),

              // BRANDING MONELY
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.deepPine,
                        borderRadius:
                            BorderRadius.circular(14),
                      ),
                      child: Image.asset(
                        'assets/images/monely_logo.png',
                        fit: BoxFit.contain,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const MonelyText(
                      text: 'Monely',
                      color: AppColors.forestMoss,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),

                    const SizedBox(height: 4),

                    const MonelyText(
                      text: 'Ceritakan Keuanganmu Hari Ini!',
                      color: AppColors.forestMoss,
                      fontSize: 12,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        );
      }),
    );
  }

  // WIDGET INFORMASI AKUN
  Widget _infoItem({
    required IconData icon,
    required String label,
    required String value,
    Widget? trailing,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.forestMoss,
          size: 25,
        ),

        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MonelyText(
                text: label,
                color: AppColors.forestMoss,
                fontSize: 12,
              ),

              const SizedBox(height: 4),

              MonelyText(
                text: value,
                color: AppColors.deepPine,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ],
          ),
        ),

        if (trailing != null) trailing,
      ],
    );
  }

  // WIDGET METODE LOGIN
  Widget _loginMethod({
    required IconData icon,
    required String title,
    required bool connected,
    required String buttonLabel,
    required VoidCallback? onPressed,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.forestMoss,
          size: 27,
        ),

        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MonelyText(
                text: title,
                color: AppColors.deepPine,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),

              const SizedBox(height: 4),

              MonelyText(
                text: connected
                    ? 'Terhubung'
                    : 'Belum terhubung',
                color: AppColors.forestMoss,
                fontSize: 12,
              ),
            ],
          ),
        ),

        if (connected)
          const Icon(
            Icons.check_circle,
            color: AppColors.forestMoss,
            size: 24,
          )
        else
          TextButton(
            onPressed: onPressed,
            style: TextButton.styleFrom(
              backgroundColor: AppColors.linen,
              foregroundColor: AppColors.deepPine,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: MonelyText(
              text: buttonLabel,
              fontSize: 12,
            ),
          ),
      ],
    );
  }
}
