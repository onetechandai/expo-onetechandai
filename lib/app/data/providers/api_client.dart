import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import 'api_endpoints.dart';

/// Thrown for anything the UI should show the visitor.
class ApiFailure implements Exception {
  ApiFailure(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Thin transport layer. Knows how to talk HTTP and how to read the API's
/// error envelope — nothing about Vision Apps specifically.
class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<Map<String, dynamic>> getJson(Uri uri) async {
    try {
      final res = await _client
          .get(uri, headers: ApiEndpoints.headers)
          .timeout(AppConstants.requestTimeout);

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) return decoded;
        throw ApiFailure('Unexpected response shape from the catalog.');
      }

      throw ApiFailure(_messageFor(res), statusCode: res.statusCode);
    } on SocketException {
      throw ApiFailure('No connection. Check the network and try again.');
    } on HttpException {
      throw ApiFailure('The catalog could not be reached.');
    } on FormatException {
      throw ApiFailure('The catalog returned something unreadable.');
    }
  }

  /// The API documents four error bodies; surface its own wording when present
  /// so a backend change does not leave us showing a stale message.
  String _messageFor(http.Response res) {
    try {
      final body = jsonDecode(res.body);
      if (body is Map && body['error'] is String) {
        return body['error'] as String;
      }
    } catch (_) {
      // fall through to the generic message
    }
    switch (res.statusCode) {
      case 401:
        return 'Invalid or missing API key';
      case 404:
        return 'Not found';
      case 503:
        return 'Vision public API is not configured';
      default:
        return 'Request failed (HTTP ${res.statusCode})';
    }
  }

  void dispose() => _client.close();
}
