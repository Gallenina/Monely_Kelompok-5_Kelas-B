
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

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'amount': amount,
      'category': category,
      'date': Timestamp.fromDate(date),
      'note': note,
    };
  }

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
}
