/// Inisial nama untuk avatar.
String initials(String nama) {
  final List<String> kata = nama
      .trim()
      .split(RegExp(r'\s+'))
      .where((String k) => k.isNotEmpty)
      .toList();
  if (kata.isEmpty) return '?';
  if (kata.length == 1) return kata.first.substring(0, 1).toUpperCase();
  return (kata[0].substring(0, 1) + kata[1].substring(0, 1)).toUpperCase();
}
