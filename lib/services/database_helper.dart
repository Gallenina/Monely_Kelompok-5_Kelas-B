import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../models/income_model.dart';
import '../models/expense_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  DatabaseHelper._init();

  // Mengakses koleksi transaksi milik pengguna
  CollectionReference<Map<String, dynamic>> _incomeCollection(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('transactions');
  }

  // Mengakses penyimpanan lokal berdasarkan pengguna
  Box get _incomeBox => Hive.box('incomes');

  // Mengakses koleksi pengeluaran milik pengguna
  CollectionReference<Map<String, dynamic>> _expenseCollection(String userId) {
    return _firestore.collection('users').doc(userId).collection('expenses');
  }

  // Mengakses penyimpanan lokal pengeluaran
  Box get _expenseBox => Hive.box('expenses');

  // CREATE: Menambahkan pemasukan
  Future<String> insertIncome(IncomeModel income) async {
    final docRef = await _incomeCollection(income.userId).add(income.toMap());

    final savedIncome = IncomeModel(
      id: docRef.id,
      userId: income.userId,
      amount: income.amount,
      category: income.category,
      date: income.date,
      note: income.note,
    );

    await _incomeBox.put(
      '${income.userId}_${docRef.id}',
      savedIncome.toLocalMap(),
    );

    return docRef.id;
  }

  // READ: Mengambil pemasukan dari Firestore
  // Jika gagal, gunakan data lokal Hive

  Future<List<IncomeModel>> getIncomes(String userId) async {
    try {
      final result = await _incomeCollection(userId)
          .orderBy('date', descending: true)
          .get(const GetOptions(source: Source.server));

      final incomes = result.docs.map((doc) {
        return IncomeModel.fromMap(doc.data(), id: doc.id);
      }).toList();

      final oldKeys = _incomeBox.keys.where((key) {
        return key.toString().startsWith('${userId}_');
      }).toList();

      await _incomeBox.deleteAll(oldKeys);

      for (final income in incomes) {
        await _incomeBox.put('${userId}_${income.id}', income.toLocalMap());
      }

      print('===== HIVE ONLINE CACHE =====');
      print('Jumlah data Firestore: ${incomes.length}');
      print('Jumlah seluruh data Hive: ${_incomeBox.length}');

      return incomes;
    } catch (e) {
      print('===== FIRESTORE ERROR =====');
      print(e);

      final localIncomes = _incomeBox.values
          .where((item) => item['userId'] == userId)
          .map(
            (item) => IncomeModel.fromLocalMap(Map<String, dynamic>.from(item)),
          )
          .toList();

      localIncomes.sort((a, b) => b.date.compareTo(a.date));

      print('===== HIVE OFFLINE CACHE =====');
      print('Jumlah data Hive pengguna: ${localIncomes.length}');

      if (localIncomes.isEmpty) {
        rethrow;
      }

      return localIncomes;
    }
  }

  // UPDATE: Mengubah pemasukan
  Future<void> updateIncome(IncomeModel income) async {
    if (income.id == null) {
      throw Exception('ID pemasukan tidak ditemukan.');
    }

    await _incomeCollection(income.userId)
        .doc(income.id)
        .update(income.toMap());

    await _incomeBox.put('${income.userId}_${income.id}', income.toLocalMap());
  }

  // DELETE: Menghapus pemasukan
  Future<void> deleteIncome(String id, String userId) async {
    await _incomeCollection(userId).doc(id).delete();

    await _incomeBox.delete('${userId}_$id');
  }

  // CRUD Pengeluaran

  // CREATE: Menambahkan pengeluaran
  Future<String> insertExpense(ExpenseModel expense) async {
    final docRef = await _expenseCollection(expense.userId)
        .add(expense.toMap());

    final savedExpense = ExpenseModel(
      id: docRef.id,
      userId: expense.userId,
      amount: expense.amount,
      category: expense.category,
      date: expense.date,
      note: expense.note,
    );

    await _expenseBox.put(
      '${expense.userId}_${docRef.id}',
      savedExpense.toLocalMap(),
    );

    return docRef.id;
  }

  // READ: Mengambil data pengeluaran
  // Jika Firestore gagal, gunakan data lokal Hive
  Future<List<ExpenseModel>> getExpenses(String userId) async {
    try {
      final result = await _expenseCollection(userId)
          .orderBy('date', descending: true)
          .get(const GetOptions(source: Source.server));

      final expenses = result.docs.map((doc) {
        return ExpenseModel.fromMap(doc.data(), id: doc.id);
      }).toList();

      final oldKeys = _expenseBox.keys.where((key) {
        return key.toString().startsWith('${userId}_');
      }).toList();

      await _expenseBox.deleteAll(oldKeys);

      for (final expense in expenses) {
        await _expenseBox.put('${userId}_${expense.id}', expense.toLocalMap());
      }

      return expenses;
    } catch (e) {
      final localExpenses = _expenseBox.values
          .where((item) => item['userId'] == userId)
          .map(
            (item) =>
                ExpenseModel.fromLocalMap(Map<String, dynamic>.from(item)),
          )
          .toList();

      localExpenses.sort((a, b) => b.date.compareTo(a.date));

      if (localExpenses.isEmpty) {
        rethrow;
      }

      return localExpenses;
    }
  }

  // UPDATE: Mengubah pengeluaran
  Future<void> updateExpense(ExpenseModel expense) async {
    if (expense.id == null) {
      throw Exception('ID pengeluaran tidak ditemukan.');
    }

    await _expenseCollection(expense.userId)
        .doc(expense.id)
        .update(expense.toMap());

    await _expenseBox.put(
      '${expense.userId}_${expense.id}',
      expense.toLocalMap(),
    );
  }

  // DELETE: Menghapus pengeluaran
  Future<void> deleteExpense(String id, String userId) async {
    await _expenseCollection(userId).doc(id).delete();

    await _expenseBox.delete('${userId}_$id');
  }
}
