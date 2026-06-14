import 'package:freezed_annotation/freezed_annotation.dart';
import 'payment_direction.dart';
import 'payment_method.dart';

part 'payment.freezed.dart';

@freezed
class Payment with _$Payment {
  const factory Payment({
    required String id,
    required String contactId,
    required PaymentDirection direction,
    required int amount,
    required String currency,
    required double rate,
    required int amountTmt,
    required int amountUsd,
    required PaymentMethod method,
    required DateTime paymentDate,
    String? note,
    @Default(false) bool isDeleted,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Payment;
}
