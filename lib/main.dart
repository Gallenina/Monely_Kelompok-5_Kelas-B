
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'controllers/auth_controller.dart';
import 'package:google_fonts/google_fonts.dart';
import 'controllers/income_controller.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'services/local_storage_service.dart';

import 'firebase_options.dart';
import 'views/auth/login_view.dart';
import 'views/auth/register_view.dart';
import 'views/home/home_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await LocalStorageService.init();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  Get.put(AuthController(), permanent: true);
  Get.put(IncomeController(), permanent: true);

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
      scaffoldBackgroundColor: const Color(0xFFF7F6EF),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF122B2A),
        primary: const Color(0xFF122B2A),
        secondary: const Color(0xFF34645D),
        surface: const Color(0xFFF7F6EF),
      ),
      fontFamily: GoogleFonts.fraunces().fontFamily,
      useMaterial3: true,
    ),

      // Navigasi halaman
      getPages: [
        GetPage(
          name: '/register',
          page: () => const RegisterView(),
        ),
      ],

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
                child: CircularProgressIndicator(
                  color: Color(0xFF122B2A),
                ),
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

