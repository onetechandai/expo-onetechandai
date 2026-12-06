import '../../config/app_config.dart';

/// Every route the app knows about. No URL string lives outside this file.
///
/// Values come from [AppConfig] — edit `lib/app/config/app_config.dart`.
/// A --dart-define overrides whatever is written there:
///
///   flutter run --dart-define=VISION_BASE_URL=https://host \
///               --dart-define=VISION_API_KEY=xxxx
class ApiEndpoints {
  ApiEndpoints._();

  static const String _envBaseUrl =
      String.fromEnvironment('VISION_BASE_URL', defaultValue: '');

  static const String _envApiKey =
      String.fromEnvironment('VISION_API_KEY', defaultValue: '');

  /// --dart-define first, then the config file.
  static String get baseUrl =>
      _envBaseUrl.isNotEmpty ? _envBaseUrl : AppConfig.baseUrl;

  static String get apiKey =>
      _envApiKey.isNotEmpty ? _envApiKey : AppConfig.apiKey;

  /// False when nothing is configured, or offline mode is forced — the UI
  /// then runs on the bundled catalog rather than showing an error.
  static bool get isConfigured =>
      !AppConfig.forceOffline && baseUrl.isNotEmpty && apiKey.isNotEmpty;

  static const String _prefix = '/api/public/vision-apps';

  static String get _root =>
      baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;

  static Uri visionApps({String? query}) => Uri.parse(
        '$_root$_prefix${query != null && query.isNotEmpty ? '?q=$query' : ''}',
      );

  static Uri visionAppById(String id) => Uri.parse('$_root$_prefix/$id');

  /// The API accepts three header styles; `x-api-key` is the documented
  /// preferred one. Never pass the key as a query parameter — it would land
  /// in server logs and any proxy in between.
  static Map<String, String> get headers => {
        'x-api-key': apiKey,
        'Accept': 'application/json',
      };
}
