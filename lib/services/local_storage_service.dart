
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

class LocalStorageService {
  static const String incomeBoxName = 'incomes';

  // Membuka penyimpanan lokal pemasukan
  static Future<void> init() async {
    await Hive.openBox(incomeBoxName);
  }

  // Mengambil box pemasukan
  static Box get incomeBox => Hive.box(incomeBoxName);

  // Menyimpan data pemasukan
  static Future<void> saveIncome(
    String id,
    Map<String, dynamic> data,
  ) async {
    await incomeBox.put(id, data);
  }

  // Mengambil seluruh data pemasukan
  static List<Map<String, dynamic>> getAllIncomes() {
    return incomeBox.values
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  // Menghapus data pemasukan
  static Future<void> deleteIncome(String id) async {
    await incomeBox.delete(id);
  }

  // Menghapus seluruh data pemasukan lokal
  static Future<void> clearIncomes() async {
    await incomeBox.clear();
  }
}
