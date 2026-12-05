/// Split titles and artist names while excluding PostgREST filter syntax.
/// Each term must match either title or artist; terms may be in any order.
List<String> communitySearchTerms(String query) {
  final words = query
      .replaceAll(RegExp(r'''[\s,().%_*"\\'/:;!?+\-=\[\]{}]+'''), ' ')
      .trim()
      .split(RegExp(r'\s+'))
      .where((s) => s.isNotEmpty)
      .take(8);
  return words.map((s) => s.length > 80 ? s.substring(0, 80) : s).toList();
}
