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
    super.status,
    super.notes,
    super.updatedAt,
  });

  factory CashCollectionModel.fromJson(Map<String, dynamic> json) {
    double parsedAmount = 0.0;
    if (json['amount_inr'] != null) {
      parsedAmount = (json['amount_inr'] as num).toDouble();
    } else if (json['amount_paise'] != null) {
      parsedAmount = (json['amount_paise'] as num).toDouble() / 100;
    } else if (json['amount'] != null) {
      final rawAmount = double.parse(json['amount'].toString());
      parsedAmount = rawAmount / 100;
    }

    return CashCollectionModel(
      id: int.parse(json['id'].toString()),
      assignmentId: json['assignment_id'] != null
          ? int.parse(json['assignment_id'].toString())
          : 0,
      amount: parsedAmount,
      createdAt: (json['created_at'] ?? '') as String,
      updatedAt: json['updated_at'] as String?,
      conductorId: json['conductor_id'] != null
          ? int.parse(json['conductor_id'].toString())
          : null,
      denominations: parseDenominations(json['denominations']),
      denominationMismatch: json['denomination_mismatch'] as bool? ?? false,
      status: json['status'] as String?,
      notes: json['notes'] as String?,
    );
  }
}
