
import 'package:cloud_firestore/cloud_firestore.dart';

class IncomeModel {
  final String? id;
  final String userId;
  final int amount;
  final String category;
  final DateTime date;
  final String note;

  IncomeModel({
    this.id,
    required this.userId,
    required this.amount,
    required this.category,
    required this.date,
    required this.note,
  });

  // Format data untuk Firebase Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'amount': amount,
      'category': category,
      'date': Timestamp.fromDate(date),
      'note': note,
    };
  }

  // Membaca data dari Firebase Firestore
  factory IncomeModel.fromMap(
    Map<String, dynamic> map, {
    String? id,
  }) {
    return IncomeModel(
      id: id,
      userId: map['userId'] as String,
      amount: (map['amount'] as num).toInt(),
      category: map['category'] as String,
      date: (map['date'] as Timestamp).toDate(),
      note: map['note'] as String? ?? '',
    );
  }

  // Format data khusus untuk Hive
  Map<String, dynamic> toLocalMap() {
    return {
      'id': id,
      'userId': userId,
      'amount': amount,
      'category': category,
      'date': date.millisecondsSinceEpoch,
      'note': note,
    };
  }

  // Membaca data dari Hive
  factory IncomeModel.fromLocalMap(Map<String, dynamic> map) {
    return IncomeModel(
      id: map['id'] as String?,
      userId: map['userId'] as String,
      amount: (map['amount'] as num).toInt(),
      category: map['category'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(
        (map['date'] as num).toInt(),
      ),
      note: map['note'] as String? ?? '',
    );
  }
}
