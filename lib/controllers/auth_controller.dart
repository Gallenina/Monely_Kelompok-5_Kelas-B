import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();

  // Status loading
  final isLoading = false.obs;

  final isLinkingAccount = false.obs;

  // Pesan error
  final errorMessage = ''.obs;

  // Pengguna yang sedang login
  final Rxn<User> user = Rxn<User>();

  @override
  void onInit() {
    super.onInit();

    // Memantau perubahan status login
    FirebaseAuth.instance.userChanges().listen((User? firebaseUser) {
      user.value = firebaseUser;
    });
  }

  // Registrasi
  Future<void> register({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      await _authService.register(email: email, password: password);

      Get.snackbar('Berhasil', 'Registrasi berhasil!');
    } on FirebaseAuthException catch (e) {
      errorMessage.value = e.message ?? 'Registrasi gagal.';
      Get.snackbar('Registrasi Gagal', errorMessage.value);
    } catch (e) {
      errorMessage.value = 'Terjadi kesalahan.';
      Get.snackbar('Registrasi Gagal', errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  // Login email dan password
  Future<void> login({required String email, required String password}) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      await _authService.login(email: email, password: password);

      Get.snackbar('Berhasil', 'Login berhasil!');
    } on FirebaseAuthException catch (e) {
      errorMessage.value = e.message ?? 'Login gagal.';
      Get.snackbar('Login Gagal', errorMessage.value);
    } catch (e) {
      errorMessage.value = 'Terjadi kesalahan.';
      Get.snackbar('Login Gagal', errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  // Login Google
  Future<void> loginWithGoogle() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      await _authService.signInWithGoogle();

      Get.snackbar('Berhasil', 'Login Google berhasil!');
    } on FirebaseAuthException catch (e) {
      errorMessage.value = e.message ?? 'Login Google gagal.';
      Get.snackbar('Login Gagal', errorMessage.value);
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar('Login Gagal', errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  // Menghubungkan email dan password ke akun Google
  Future<void> linkEmailPassword({required String password}) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      await _authService.linkEmailPassword(password: password);

      await _authService.currentUser?.reload();

      user.value = _authService.currentUser;
      user.refresh();

      Get.snackbar('Berhasil', 'Password berhasil ditambahkan ke akun Monely!');
    } on FirebaseAuthException catch (e) {
      errorMessage.value = e.message ?? 'Gagal menambahkan password.';
      Get.snackbar('Gagal', errorMessage.value);
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar('Gagal', errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  // Mengaktifkan login email dan password dari halaman Login
  Future<void> activateEmailLogin({required String password}) async {
    try {
      isLoading.value = true;
      isLinkingAccount.value = true;
      errorMessage.value = '';

      // Login/verifikasi menggunakan Google
      await _authService.signInWithGoogle();

      // Hubungkan password ke akun Google yang sama
      await _authService.linkEmailPassword(password: password);

      Get.snackbar('Berhasil', 'Login Email & Password berhasil diaktifkan!');
    } on FirebaseAuthException catch (e) {
      errorMessage.value = e.message ?? 'Gagal mengaktifkan login email.';
      Get.snackbar('Gagal', errorMessage.value);

      // Jika proses gagal, kembalikan pengguna ke halaman Login
      await _authService.logout();
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar('Gagal', errorMessage.value);

      await _authService.logout();
    } finally {
      isLinkingAccount.value = false;
      isLoading.value = false;
    }
  }

  // Menghubungkan akun Google dari halaman Profile
  Future<void> linkGoogleAccount() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      await _authService.linkGoogleAccount();

      await _authService.currentUser?.reload();

      user.value = _authService.currentUser;
      user.refresh();

      Get.snackbar('Berhasil', 'Akun Google berhasil dihubungkan!');
    } on FirebaseAuthException catch (e) {
      errorMessage.value = e.message ?? 'Gagal menghubungkan akun Google.';

      Get.snackbar('Gagal', errorMessage.value);
    } catch (e) {
      Get.snackbar('Gagal', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // Mengubah nama profil pengguna
  Future<void> updateDisplayName(String name) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      await _authService.updateDisplayName(name);

      user.value = _authService.currentUser;
      user.refresh();

      Get.snackbar('Berhasil', 'Nama profil berhasil diperbarui!');
    } catch (e) {
      Get.snackbar('Gagal', 'Nama profil gagal diperbarui: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      isLoading.value = true;

      await _authService.logout();

      Get.snackbar('Berhasil', 'Logout berhasil!');
    } catch (e) {
      Get.snackbar('Logout Gagal', e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
