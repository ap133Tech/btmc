// lib/features/finance/data/models/cash_collection_model.dart

import '../../../../core/domain/denomination.dart';
import '../../domain/entities/cash_collection.dart';

class CashCollectionModel extends CashCollection {
  const CashCollectionModel({
    required super.id,
    required super.assignmentId,
    required super.amount,
    required super.createdAt,
    super.conductorId,
    super.denominations,
    super.denominationMismatch,
  });

  factory CashCollectionModel.fromJson(Map<String, dynamic> json) {
    // The API returns `amount` in paise (integer). Convert to rupees.
    final amountPaise = double.parse(json['amount'].toString());
    return CashCollectionModel(
      id: int.parse(json['id'].toString()),
      assignmentId: int.parse(json['assignment_id'].toString()),
      amount: amountPaise / 100,
      createdAt: json['created_at'] as String,
      conductorId: json['conductor_id'] != null
          ? int.parse(json['conductor_id'].toString())
          : null,
      denominations: parseDenominations(json['denominations']),
      denominationMismatch: json['denomination_mismatch'] as bool? ?? false,
    );
  }
}
