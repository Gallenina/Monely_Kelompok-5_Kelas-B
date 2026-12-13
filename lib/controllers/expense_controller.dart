import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/expense_model.dart';
import '../services/database_helper.dart';

class ExpenseController extends GetxController {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  final RxList<ExpenseModel> expenses = <ExpenseModel>[].obs;
  final isLoading = false.obs;

  String? get currentUserId => FirebaseAuth.instance.currentUser?.uid;

  // READ: Mengambil data pengeluaran
  Future<void> fetchExpenses() async {
    try {
      final userId = currentUserId;

      if (userId == null) {
        expenses.clear();
        return;
      }

      isLoading.value = true;

      final data = await _databaseHelper.getExpenses(userId);
      expenses.assignAll(data);
    } catch (e) {
      Get.snackbar('Gagal', 'Tidak dapat mengambil data pengeluaran: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // CREATE: Menambahkan pengeluaran
  Future<bool> addExpense({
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

      final expense = ExpenseModel(
        userId: userId,
        amount: amount,
        category: category,
        date: date,
        note: note,
      );

      await _databaseHelper.insertExpense(expense);
      await fetchExpenses();

      return true;
    } catch (e) {
      Get.snackbar('Gagal', 'Pengeluaran tidak dapat disimpan: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // UPDATE: Mengubah pengeluaran
  Future<bool> editExpense(ExpenseModel expense) async {
    try {
      final userId = currentUserId;

      if (userId == null || expense.userId != userId || expense.id == null) {
        Get.snackbar('Gagal', 'Akses transaksi tidak valid.');
        return false;
      }

      isLoading.value = true;

      await _databaseHelper.updateExpense(expense);
      await fetchExpenses();

      return true;
    } catch (e) {
      Get.snackbar('Gagal', 'Pengeluaran gagal diperbarui: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // DELETE: Menghapus pengeluaran
  Future<bool> removeExpense(String id) async {
    try {
      final userId = currentUserId;

      if (userId == null) {
        Get.snackbar('Gagal', 'Pengguna belum login.');
        return false;
      }

      isLoading.value = true;

      await _databaseHelper.deleteExpense(id, userId);
      await fetchExpenses();

      return true;
    } catch (e) {
      Get.snackbar('Gagal', 'Pengeluaran gagal dihapus: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Menghitung total seluruh pengeluaran
  int get totalExpenses {
    return expenses.fold(0, (total, expense) => total + expense.amount);
  }

  // Menghitung pengeluaran hari ini
  int get todayExpenses {
    final now = DateTime.now();

    return expenses
        .where(
          (expense) =>
              expense.date.year == now.year &&
              expense.date.month == now.month &&
              expense.date.day == now.day,
        )
        .fold(0, (total, expense) => total + expense.amount);
  }
}
