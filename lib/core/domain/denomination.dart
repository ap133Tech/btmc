// lib/core/domain/denomination.dart

import 'package:equatable/equatable.dart';

/// A cash-denomination breakdown entry, e.g. 8 notes of ₹500.
///
/// Shared value object used by the finance (cash collection) and reports
/// (daily cash report) features, matching the API's
/// `{ "denomination": 500, "count": 8 }` shape.
class Denomination extends Equatable {
  const Denomination({required this.denomination, required this.count});

  /// The note value in rupees (e.g. 500, 200, 100).
  final int denomination;

  /// How many notes of this value.
  final int count;

  /// Total rupees this entry represents.
  int get total => denomination * count;

  factory Denomination.fromJson(Map<String, dynamic> json) => Denomination(
        denomination: (json['denomination'] as num).toInt(),
        count: (json['count'] as num).toInt(),
      );

  Map<String, dynamic> toJson() => {
        'denomination': denomination,
        'count': count,
      };

  @override
  List<Object?> get props => [denomination, count];
}

/// Parses a list of denomination JSON objects (safely handles null/non-list).
List<Denomination> parseDenominations(dynamic raw) {
  if (raw is List) {
    return raw
        .whereType<Map<String, dynamic>>()
        .map(Denomination.fromJson)
        .toList();
  }
  return const [];
}
