/// Mirrors the Vision Apps public API record.
///
/// Every string field is defensive: the API documents that `logoUrl`,
/// `username` and `password` may be empty, and in practice any of them can
/// be absent entirely. Nothing here throws on a malformed row.
class VisionApp {
  const VisionApp({
    required this.id,
    required this.title,
    required this.product,
    required this.description,
    required this.points,
    required this.logoUrl,
    required this.sortOrder,
    required this.username,
    required this.password,
    required this.url,
  });

  final String id;
  final String title;
  final String product;
  final String description;
  final List<String> points;
  final String logoUrl;
  final int sortOrder;
  final String username;
  final String password;
  final String url;

  bool get hasLogo => logoUrl.trim().isNotEmpty;
  bool get hasUrl => url.trim().isNotEmpty;
  bool get hasCredentials =>
      username.trim().isNotEmpty || password.trim().isNotEmpty;

  static String _str(dynamic v) => v == null ? '' : v.toString().trim();
  static String _firstNonEmpty(Map<String, dynamic> json, List<String> keys) {
    for (final k in keys) {
      final v = _str(json[k]);
      if (v.isNotEmpty) return v;
    }
    return '';
  }

  factory VisionApp.fromJson(Map<String, dynamic> json) {
    final rawPoints = json['points'];
    return VisionApp(
      id: _str(json['id']),
      title: _str(json['title']),
      product: _str(json['product']),
      description: _str(json['description']),
      points: rawPoints is List
          ? rawPoints.map(_str).where((p) => p.isNotEmpty).toList()
          : const <String>[],
      logoUrl: _str(json['logoUrl']),
      sortOrder: json['sortOrder'] is int
          ? json['sortOrder'] as int
          : int.tryParse(_str(json['sortOrder'])) ?? 0,
      username: _str(json['username']),
      password: _str(json['password']),
      url: _firstNonEmpty(json, const ['productUrl', 'url', 'appUrl']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'product': product,
        'description': description,
        'points': points,
        'logoUrl': logoUrl,
        'sortOrder': sortOrder,
        'username': username,
        'password': password,
        'productUrl': url,
      };
}
