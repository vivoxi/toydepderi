import 'package:freezed_annotation/freezed_annotation.dart';

part 'expense.freezed.dart';

@freezed
class Expense with _$Expense {
  const factory Expense({
    required String id,
    required String categoryId,
    required int amount,
    required String currency,
    required double rate,
    required int amountTmt,
    required int amountUsd,
    required String method,
    required DateTime expenseDate,
    String? note,
    @Default(true) bool paidFromCash,
    @Default(false) bool isDeleted,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Expense;
}
