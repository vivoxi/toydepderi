import 'package:toy_depderi/features/contacts/domain/contact.dart';

/// Pure in-memory fuzzy contact resolver — no DB call. Shared by voice entry
/// and Smart Add to map an LLM-parsed name onto an existing contact.
///
/// Returns the unique [Contact] whose name matches [parsedName]
/// (case-insensitive, substring in either direction). Returns null when
/// [parsedName] is null/empty, no contacts match, or multiple match (ambiguous).
/// Turkmen proper names transcribe/type poorly, so the bidirectional substring
/// match tolerates mangled STT and typos; ambiguity is resolved by the user on
/// the confirm screen.
Contact? resolveContactByName(String? parsedName, List<Contact> allContacts) {
  if (parsedName == null || parsedName.trim().isEmpty) return null;
  final normalised = parsedName.toLowerCase().trim();
  final matches = allContacts.where((c) {
    final name = c.name.toLowerCase();
    // Forward: contact name contains the parsed name.
    final forwardMatch = name.contains(normalised);
    // Reverse: parsed name contains contact name (guard: ≥ 3 chars to avoid
    // false positives from very short names like "Al").
    final reverseMatch = c.name.length >= 3 && normalised.contains(name);
    return forwardMatch || reverseMatch;
  }).toList();
  return matches.length == 1 ? matches.first : null;
}
