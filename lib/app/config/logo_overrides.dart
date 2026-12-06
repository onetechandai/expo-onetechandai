/// ════════════════════════════════════════════════════════════════
///  LOGO OVERRIDES
/// ════════════════════════════════════════════════════════════════
///
/// Admin uploads a logo per product, but not every uploaded logo reads well
/// inside a small rounded tile — wide wordmarks turn to mush and solid dark
/// squares fight the card. This file overrides any of them locally, without
/// touching the backend or asking anyone to re-upload.
///
/// Artwork is chosen in this order:
///   1. [byId]        — exact match on the API `id`
///   2. [byKeyword]   — substring match on product + title
///   3. the API's `logoUrl`
///   4. the drawn illustration for that position
///
/// ── ADDING YOUR OWN ──────────────────────────────────────────────
///   1. drop the file in  assets/images/logos/
///   2. add a line to [byKeyword] (easy) or [byId] (exact)
///   3. hot restart
///
///   PNG, WEBP or SVG. Square, white or transparent background, 256px+.
///
/// ── USING A DRAWN ILLUSTRATION INSTEAD ───────────────────────────
///   Point at any of the eight built-in ones:
///       'onewise': 'assets/svg/stations/06.svg',
///   Or let position decide:
///       'onewise': LogoOverrides.useIllustration,
///
/// ── FINDING THE ID ───────────────────────────────────────────────
///   The `id` field of each item in the API response. Matching by id
///   survives renames and reordering; keywords are easier to read.
/// ════════════════════════════════════════════════════════════════
class LogoOverrides {
  LogoOverrides._();

  /// Sentinel: ignore the API logo, use the drawn illustration for the
  /// product's position in the grid.
  static const String useIllustration = '@illustration';

  /// Keyed by the product's `id` from the API. Most precise.
  static const Map<String, String> byId = {
    // '6b11c7fa52ad871bd0634c36': 'assets/images/logos/quantum.png',
  };

  /// Keyed by any lowercase substring of the product name or title.
  /// First match wins, so put the most specific keys first.
  static const Map<String, String> byKeyword = {
    'dronline': 'assets/images/logos/dronline.png',
    'learning management': 'assets/images/logos/lms.png',
    'noorvay': 'assets/images/logos/noorvay.svg',
  };

  /// Returns the override for a product, or null when there is none.
  static String? lookup({required String id, required String product}) =>
      resolve(id: id, product: product, title: '');

  /// Full lookup. [product] and [title] are both searched for keywords.
  static String? resolve({
    required String id,
    required String product,
    required String title,
  }) {
    final exact = byId[id];
    if (exact != null && exact.isNotEmpty) return exact;

    final haystack = '$product $title'.toLowerCase();
    for (final entry in byKeyword.entries) {
      if (entry.value.isEmpty) continue;
      if (haystack.contains(entry.key.toLowerCase())) return entry.value;
    }
    return null;
  }
}
