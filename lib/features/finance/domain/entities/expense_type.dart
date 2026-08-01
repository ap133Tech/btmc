// lib/features/finance/domain/entities/expense_type.dart

import 'package:equatable/equatable.dart';

/// A selectable expense category (Diesel, Toll, ...) for the expense form.
class ExpenseType extends Equatable {
  const ExpenseType({required this.id, required this.name});

  final int id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}
