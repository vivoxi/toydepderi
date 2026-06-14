import 'package:freezed_annotation/freezed_annotation.dart';

part 'parsed_voice_entry.freezed.dart';

@freezed
class ParsedVoiceEntry with _$ParsedVoiceEntry {
  const factory ParsedVoiceEntry({
    /// What the user described: a ledger entry (receivable/payable tied to a
    /// contact) or a standalone expense. Defaults to 'entry' so older backend
    /// responses that omit the field keep mapping to receivable/payable.
    @Default('entry') String kind, // 'entry' | 'expense'
    /// The raw words the AI heard/read, echoed back so the user can verify what
    /// was understood. Null for older backend responses that omit it.
    String? transcript,
    String? contactName,
    @Default('receivable') String entryType, // 'receivable' | 'payable'
    /// Money direction from the user's point of view: 'in' (received/borrowed)
    /// or 'out' (gave/lent/paid). The app combines this with the contact's
    /// current balance to decide whether an entry is a NEW debt or a PAYMENT
    /// that settles an existing one. Null for older backend responses.
    String? flow, // 'in' | 'out'
    /// Preset expense category key (when [kind] == 'expense'); null otherwise.
    String? categoryKey,
    required int amount,
    required String currency,
    required double rate,
    String? date,
    String? note,
    @Default(0.0) double confidence,
  }) = _ParsedVoiceEntry;
}
