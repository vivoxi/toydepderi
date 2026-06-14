enum PaymentMethod { cash, bank, mixed, goods, forgiven }

extension PaymentMethodKassa on PaymentMethod {
  /// Whether a payment with this method moves the cash drawer. Only physical
  /// cash does (mixed is currently counted as cash). Bank transfers and the
  /// non-cash settlements (goods given, debt forgiven) leave the kassa
  /// untouched. Mirrors the allowlist `isCashMethod` in kassa_ledger.dart —
  /// keep the two in sync.
  bool get movesKassa =>
      this == PaymentMethod.cash || this == PaymentMethod.mixed;
}
