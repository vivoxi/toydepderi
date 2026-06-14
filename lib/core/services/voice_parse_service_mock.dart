import 'package:toy_depderi/core/services/voice_parse_service.dart';
import 'package:toy_depderi/features/voice/domain/parsed_voice_entry.dart';

/// Mock implementation of [VoiceParseService] for development and testing.
///
/// Always returns a hardcoded [ParsedVoiceEntry] after a 1-second delay
/// that simulates real AI latency.  No network calls are made.
class VoiceParseServiceMock implements VoiceParseService {
  @override
  Future<ParsedVoiceEntry> parse(
    String audioFilePath,
    String licenseToken,
    String deviceId,
  ) async {
    // Simulate AI processing latency
    await Future<void>.delayed(const Duration(seconds: 1));

    return const ParsedVoiceEntry(
      transcript: 'Test 100 manat aldy',
      contactName: 'Test',
      entryType: 'receivable',
      flow: 'out',
      amount: 10000,
      currency: 'TMT',
      rate: 20.0,
      confidence: 0.99,
    );
  }

  @override
  Future<ParsedVoiceEntry> parseText(
    String text,
    String licenseToken,
    String deviceId,
  ) async {
    // Simulate AI processing latency
    await Future<void>.delayed(const Duration(seconds: 1));

    // Lets the expense path be exercised in debug (which always uses this mock)
    // without a deployed backend. Mirrors the backend rule: text that mentions a
    // spend category/word (and no counterparty) parses as an expense; everything
    // else stays a ledger entry (algy/bergi).
    final category = _expenseCategoryFor(text);
    if (category != null) {
      return ParsedVoiceEntry(
        kind: 'expense',
        transcript: text,
        categoryKey: category,
        flow: 'out',
        amount: 5000,
        currency: 'TMT',
        rate: 20.0,
        note: 'Mock çykdajy',
        confidence: 0.95,
      );
    }

    return ParsedVoiceEntry(
      transcript: text,
      contactName: 'Test',
      entryType: 'receivable',
      flow: 'out',
      amount: 10000,
      currency: 'TMT',
      rate: 20.0,
      confidence: 0.99,
    );
  }

  // Spend words → expense category. Explicit expense words (çykdajy, gider,
  // расход…) and bare category words (benzin, kireý, tok…) both trigger an
  // expense, matching the backend prompt's counterparty-based rule. Order
  // matters: the first matching category wins.
  static const _categoryKeywords = <String, List<String>>{
    'transport': ['benzin', 'ýangyç', 'yangyc', 'ulag', 'transport', 'бензин'],
    'rent': ['kireý', 'kirey', 'kärende', 'karende', 'kira', 'аренда'],
    'utilities': ['tok', 'suw', 'gaz', 'elektrik', 'kommunal', 'свет', 'вода'],
    'food': ['nahar', 'iýmit', 'iymit', 'azyk', 'еда', 'продукты'],
    'communication': ['telefon', 'internet', 'aragatnaşyk', 'связь'],
    // 'wages' (aýlyk/maaş) and 'goods' (haryt/mal) are deliberately NOT here:
    // owing wages or buying goods on credit is a payable (bergi) entry on a
    // contact, not a counterparty-less expense — so those utterances fall
    // through to the ledger-entry path.
    // Generic expense words with no category hint fall through to "other".
    'other': ['çykdaj', 'çykdaý', 'gider', 'harç', 'rashod', 'расход', 'expense'],
  };

  /// Returns the matched expense category, or null when the text looks like a
  /// ledger entry rather than an expense.
  String? _expenseCategoryFor(String text) {
    final lower = text.toLowerCase();
    for (final entry in _categoryKeywords.entries) {
      if (entry.value.any(lower.contains)) {
        return entry.key;
      }
    }
    return null;
  }
}
