
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/income_model.dart';
import '../services/database_helper.dart';

class IncomeController extends GetxController {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  final RxList<IncomeModel> incomes = <IncomeModel>[].obs;
  final isLoading = false.obs;

  String? get currentUserId =>
      FirebaseAuth.instance.currentUser?.uid;

  // READ: Mengambil data pemasukan
  Future<void> fetchIncomes() async {
    try {
      final userId = currentUserId;
      if (userId == null) return;

      isLoading.value = true;

      final data = await _databaseHelper.getIncomes(userId);
      incomes.assignAll(data);
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Tidak dapat mengambil data pemasukan: $e',
      );
    } finally {
      isLoading.value = false;
    }

      Future<void> fetchIncomes() async {
    print('===== FETCH INCOMES DIPANGGIL =====');

    try {
      final userId = currentUserId;

      print('USER ID: $userId');

      if (userId == null) return;

      isLoading.value = true;

      final data = await _databaseHelper.getIncomes(userId);

      print('JUMLAH PEMASUKAN DITERIMA: ${data.length}');

      incomes.assignAll(data);
    } catch (e) {
      print('FETCH INCOMES ERROR: $e');

      Get.snackbar(
        'Gagal',
        'Tidak dapat mengambil data pemasukan: $e',
      );
    } finally {
      isLoading.value = false;
    }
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

      Get.snackbar('Berhasil', 'Pemasukan berhasil disimpan!');
      return true;
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Pemasukan tidak dapat disimpan: $e',
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // UPDATE: Mengubah pemasukan
  Future<void> editIncome(IncomeModel income) async {
    try {
      isLoading.value = true;

      await _databaseHelper.updateIncome(income);
      await fetchIncomes();

      Get.snackbar('Berhasil', 'Pemasukan berhasil diperbarui!');
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Pemasukan gagal diperbarui: $e',
      );
    } finally {
      isLoading.value = false;
    }
  }

  // DELETE: Menghapus pemasukan
  Future<void> removeIncome(String id) async {
    try {
      final userId = currentUserId;
      if (userId == null) return;

      isLoading.value = true;

      await _databaseHelper.deleteIncome(id, userId);
      await fetchIncomes();

      Get.snackbar('Berhasil', 'Pemasukan berhasil dihapus!');
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Pemasukan gagal dihapus: $e',
      );
    } finally {
      isLoading.value = false;
    }
  }
}
