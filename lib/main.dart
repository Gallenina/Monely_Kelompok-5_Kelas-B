import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'controllers/auth_controller.dart';
import 'controllers/income_controller.dart';
import 'controllers/expense_controller.dart';

import 'services/local_storage_service.dart';
import 'widgets/app_colors.dart';

import 'firebase_options.dart';
import 'views/auth/login_view.dart';
import 'views/auth/register_view.dart';
import 'views/home/home_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await LocalStorageService.init();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  Get.put(AuthController(), permanent: true);
  Get.put(IncomeController(), permanent: true);
  Get.put(ExpenseController(), permanent: true);

  runApp(const MonelyApp());
}

class MonelyApp extends StatelessWidget {
  const MonelyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Monely',
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.snow,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.deepPine,
          primary: AppColors.deepPine,
          secondary: AppColors.forestMoss,
          surface: AppColors.snow,
        ),
        fontFamily: GoogleFonts.fraunces().fontFamily,
        useMaterial3: true,
      ),

      // Navigasi halaman
      getPages: [GetPage(name: '/register', page: () => const RegisterView())],

      // Memeriksa status login pengguna
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Obx(() {
      final isLinking = authController.isLinkingAccount.value;

      return StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting ||
              isLinking) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: AppColors.deepPine),
              ),
            );
          }

          if (snapshot.hasData) {
            return const HomeView();
          }

          return const LoginView();
        },
      );
    });
  }
}
