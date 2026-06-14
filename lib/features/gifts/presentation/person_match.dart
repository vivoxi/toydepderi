import 'package:toy_depderi/core/database/app_database.dart';

String _norm(String s) => s.trim().toLowerCase();

/// The existing person whose name equals [name] (trimmed, case-insensitive),
/// or null. A non-null result means "this is a pick, not a new person".
PersonRow? exactMatch(String name, List<PersonRow> people) {
  final n = _norm(name);
  if (n.isEmpty) return null;
  for (final p in people) {
    if (_norm(p.fullName) == n) return p;
  }
  return null;
}

/// An existing person who is a probable duplicate of an unmatched typed [name]
/// — case-insensitive substring either direction. Null when there is an exact
/// match (that's a pick), when input is < 2 chars, or when nothing is close.
PersonRow? likelyDuplicate(String name, List<PersonRow> people) {
  final n = _norm(name);
  if (n.length < 2) return null;
  if (exactMatch(name, people) != null) return null;
  for (final p in people) {
    final pn = _norm(p.fullName);
    if (pn.contains(n) || n.contains(pn)) return p;
  }
  return null;
}
