import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/income_model.dart';
import '../services/database_helper.dart';

class IncomeController extends GetxController {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  final RxList<IncomeModel> incomes = <IncomeModel>[].obs;
  final isLoading = false.obs;

  String? get currentUserId => FirebaseAuth.instance.currentUser?.uid;

  // READ: Mengambil data pemasukan
  Future<void> fetchIncomes() async {
    try {
      final userId = currentUserId;
      if (userId == null) return;

      isLoading.value = true;

      final data = await _databaseHelper.getIncomes(userId);
      incomes.assignAll(data);
    } catch (e) {
      Get.snackbar('Gagal', 'Tidak dapat mengambil data pemasukan: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // CREATE: Menambahkan pemasukan
  Future<bool> addIncome({
    required int amount,
    required String category,
    required DateTime date,
    required String note,
  }) async {
    try {
      final userId = currentUserId;

      if (userId == null) {
        Get.snackbar('Gagal', 'Silakan login terlebih dahulu.');
        return false;
      }

      isLoading.value = true;

      final income = IncomeModel(
        userId: userId,
        amount: amount,
        category: category,
        date: date,
        note: note,
      );

      await _databaseHelper.insertIncome(income);
      await fetchIncomes();

      return true;
    } catch (e) {
      Get.snackbar('Gagal', 'Pemasukan tidak dapat disimpan: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // UPDATE: Mengubah pemasukan
  Future<bool> editIncome(IncomeModel income) async {
    try {
      final userId = currentUserId;

      if (userId == null || income.userId != userId || income.id == null) {
        Get.snackbar('Gagal', 'Akses transaksi tidak valid.');
        return false;
      }

      isLoading.value = true;

      await _databaseHelper.updateIncome(income);
      await fetchIncomes();

      return true;
    } catch (e) {
      Get.snackbar('Gagal', 'Pemasukan gagal diperbarui: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // DELETE: Menghapus pemasukan
  Future<bool> removeIncome(String id) async {
    try {
      final userId = currentUserId;

      if (userId == null) {
        Get.snackbar('Gagal', 'Pengguna belum login.');
        return false;
      }

      isLoading.value = true;

      await _databaseHelper.deleteIncome(id, userId);
      await fetchIncomes();

      return true;
    } catch (e) {
      Get.snackbar('Gagal', 'Pemasukan gagal dihapus: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
