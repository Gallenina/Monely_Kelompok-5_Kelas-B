
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/income_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  DatabaseHelper._init();

  // Mengakses koleksi transaksi milik pengguna
  CollectionReference<Map<String, dynamic>> _incomeCollection(
    String userId,
  ) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('transactions');
  }

  // CREATE: Menambahkan pemasukan
  Future<String> insertIncome(IncomeModel income) async {
    final docRef = await _incomeCollection(income.userId).add(
      income.toMap(),
    );

    return docRef.id;
  }

  // READ: Mengambil semua pemasukan milik pengguna
  Future<List<IncomeModel>> getIncomes(String userId) async {
    final result = await _incomeCollection(userId)
        .orderBy('date', descending: true)
        .get();

    return result.docs.map((doc) {
      return IncomeModel.fromMap(
        doc.data(),
        id: doc.id,
      );
    }).toList();
  }

  // UPDATE: Mengubah pemasukan
  Future<void> updateIncome(IncomeModel income) async {
    if (income.id == null) {
      throw Exception('ID pemasukan tidak ditemukan.');
    }

    await _incomeCollection(income.userId)
        .doc(income.id)
        .update(income.toMap());
  }

  // DELETE: Menghapus pemasukan
  Future<void> deleteIncome(String id, String userId) async {
    await _incomeCollection(userId).doc(id).delete();
  }
}
