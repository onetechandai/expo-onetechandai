import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../models/vision_app_model.dart';
import '../providers/api_client.dart';
import '../providers/api_endpoints.dart';
import 'offline_catalog.dart';

/// Where the catalog comes from, in priority order:
///   1. the live API
///   2. the last good response, cached on device
///   3. the bundled offline set
///
/// Step 3 exists because the screen must never be blank in front of a judge.
class VisionRepository {
  VisionRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  /// Fetches the catalog. Returns items in the API's own order, which is the
  /// admin drag-and-drop order — never re-sort them here.
  Future<CatalogResult> fetchCatalog() async {
    if (!ApiEndpoints.isConfigured) {
      return CatalogResult(
        items: OfflineCatalog.items,
        source: CatalogSource.bundled,
      );
    }

    try {
      final json = await _client.getJson(ApiEndpoints.visionApps());
      final raw = json['items'];
      final items = raw is List
          ? raw
              .whereType<Map<String, dynamic>>()
              .map(VisionApp.fromJson)
              .toList()
          : <VisionApp>[];

      await _cache(items);
      return CatalogResult(items: items, source: CatalogSource.live);
    } on ApiFailure catch (e) {
      final cached = await _readCache();
      if (cached.isNotEmpty) {
        return CatalogResult(
          items: cached,
          source: CatalogSource.cached,
          warning: e.message,
        );
      }
      return CatalogResult(
        items: OfflineCatalog.items,
        source: CatalogSource.bundled,
        warning: e.message,
      );
    }
  }

  /// Single record. The list response already carries every field, so this is
  /// only for pull-to-refresh on one card or a deep link — tapping a card
  /// should pass the object already in memory instead of calling this.
  Future<VisionApp?> fetchOne(String id) async {
    if (!ApiEndpoints.isConfigured) return null;
    final json = await _client.getJson(ApiEndpoints.visionAppById(id));
    final item = json['item'];
    return item is Map<String, dynamic> ? VisionApp.fromJson(item) : null;
  }

  Future<void> _cache(List<VisionApp> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        AppConstants.cacheKeyCatalog,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );
      await prefs.setInt(
        AppConstants.cacheKeyFetchedAt,
        DateTime.now().millisecondsSinceEpoch,
      );
    } catch (_) {
      // Caching is best effort; a failure here must not break the screen.
    }
  }

  Future<List<VisionApp>> _readCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(AppConstants.cacheKeyCatalog);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(VisionApp.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }
}

enum CatalogSource { live, cached, bundled }

class CatalogResult {
  const CatalogResult({
    required this.items,
    required this.source,
    this.warning,
  });

  final List<VisionApp> items;
  final CatalogSource source;

  /// Set when the live call failed but something was still shown.
  final String? warning;

  bool get isDegraded => source != CatalogSource.live;
}
