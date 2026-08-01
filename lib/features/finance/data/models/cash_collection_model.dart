// lib/features/finance/data/models/cash_collection_model.dart

import '../../domain/entities/cash_collection.dart';

class CashCollectionModel extends CashCollection {
  const CashCollectionModel({
    required super.id,
    required super.assignmentId,
    required super.amount,
    required super.createdAt,
    super.conductorId,
    super.denominations,
  });

  factory CashCollectionModel.fromJson(Map<String, dynamic> json) {
    Map<String, int>? denoms;
    if (json['denominations'] is Map) {
      denoms = (json['denominations'] as Map).map(
        (key, value) => MapEntry(key.toString(), (value as num).toInt()),
      );
    }
    return CashCollectionModel(
      id: json['id'] as int,
      assignmentId: json['assignment_id'] as int,
      amount: double.parse(json['amount'].toString()),
      createdAt: json['created_at'] as String,
      conductorId: json['conductor_id'] as int?,
      denominations: denoms,
    );
  }
}
