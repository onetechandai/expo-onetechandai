/// Tunables in one place — timings, sizes, copy.
class AppConstants {
  AppConstants._();

  // ── Identity ──────────────────────────────────────────────
  static const String appName = 'OneTech';
  static const String tagline = 'Innovating Tomorrow';
  static const String eventLine = 'University Exhibition 2026';

  // ── Home copy ─────────────────────────────────────────────
  //
  // Four headline options. Exactly one pair must be uncommented.
  // Swap by moving the comment markers — nothing else to change.
  //
  //   A  Built here. Running now.          ← active
  //   B  Not demos. Real products.
  //   C  Eight live products.              (counts the catalog)
  //   D  Eight teams. Eight products.      (counts the catalog)

  static const String welcome = 'Welcome to';

  // ---- A ----------------------------------------------------
  static String exploreLine(int count) => 'Not demos.\nReal products.';
  static const String chooseLine = 'Open one and see for\nyourself.';

  // ---- B ----------------------------------------------------
  // static String exploreLine(int count) => 'Not demos.\nReal products.';
  // static const String chooseLine = 'Pick one and use it properly.';

  // ---- C ----------------------------------------------------
  // static String exploreLine(int count) {
  //   if (count <= 0) return 'Nothing live yet.';
  //   if (count == 1) return 'One live product.';
  //   return '${_word(count)} live products.';
  // }
  // static const String chooseLine = 'Every one of them running right now.';

  // ---- D ----------------------------------------------------
  // static String exploreLine(int count) {
  //   if (count <= 0) return 'Nothing live yet.';
  //   if (count == 1) return 'One team.\nOne product.';
  //   return '${_word(count)} teams.\n${_word(count)} products.';
  // }
  // static const String chooseLine = 'All of them yours to try.';

  /// Spells a small number. Used by the counting headlines above.
  // ignore: unused_element
  static String _word(int n) {
    const words = [
      '', 'One', 'Two', 'Three', 'Four', 'Five', 'Six',
      'Seven', 'Eight', 'Nine', 'Ten', 'Eleven', 'Twelve',
    ];
    return n < words.length ? words[n] : '$n';
  }

  // ── Splash ────────────────────────────────────────────────
  /// Total hold. The wordmark lands at 450ms and the loader at 1000ms,
  /// so anything under 2400ms cuts the sequence off mid-way.
  static const Duration splashHold = Duration(milliseconds: 2600);
  static const Duration moleculeTumble = Duration(seconds: 26);
  static const Duration moleculeBob = Duration(milliseconds: 5500);
  static const Duration halo = Duration(milliseconds: 4400);
  static const Duration ringInner = Duration(seconds: 22);
  static const Duration ringOuter = Duration(seconds: 34);
  static const Duration shimmer = Duration(milliseconds: 1500);

  // ── Home motion ───────────────────────────────────────────
  static const Duration cardStagger = Duration(milliseconds: 70);
  static const Duration cardEntrance = Duration(milliseconds: 600);
  static const Duration pressScale = Duration(milliseconds: 120);
  static const Duration illustrationFloat = Duration(milliseconds: 4500);
  static const Duration buttonShine = Duration(milliseconds: 3400);

  // ── Network ───────────────────────────────────────────────
  static const Duration requestTimeout = Duration(seconds: 12);

  // ── Cache ─────────────────────────────────────────────────
  static const String cacheKeyCatalog = 'onetech.catalog.v1';
  static const String cacheKeyFetchedAt = 'onetech.catalog.fetchedAt.v1';
}
