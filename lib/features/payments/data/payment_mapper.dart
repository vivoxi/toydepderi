import 'package:toy_depderi/core/database/app_database.dart';
import 'package:toy_depderi/features/payments/domain/payment.dart';
import 'package:toy_depderi/features/payments/domain/payment_direction.dart';
import 'package:toy_depderi/features/payments/domain/payment_method.dart';

Payment paymentRowToPayment(PaymentRow row) {
  return Payment(
    id: row.id,
    contactId: row.contactId,
    direction: PaymentDirection.values.byName(row.paymentDirection),
    amount: row.amount,
    currency: row.currency,
    rate: row.rate,
    amountTmt: row.amountTmt,
    amountUsd: row.amountUsd,
    method: PaymentMethod.values.byName(row.method),
    paymentDate: row.paymentDate,
    note: row.note,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}
