import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../errors/api_exception.dart';
import '../errors/app_logger.dart';

class ApiClient {
  final http.Client _client;
  final Duration timeout;

  ApiClient({
    http.Client? client,
    this.timeout = const Duration(seconds: 12),
  }) : _client = client ?? http.Client();

  Future<Map<String, dynamic>> getJsonMap(
      Uri uri, {
        Map<String, String>? headers,
      }) async {
    final decoded = await _getJson(uri, headers: headers);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    logError('ApiClient', 'Expected JSON object from $uri');
    throw const BadResponseException('Expected JSON object.');
  }

  Future<List<dynamic>> getJsonList(
      Uri uri, {
        Map<String, String>? headers,
      }) async {
    final decoded = await _getJson(uri, headers: headers);
    if (decoded is List<dynamic>) {
      return decoded;
    }
    logError('ApiClient', 'Expected JSON list from $uri');
    throw const BadResponseException('Expected JSON list.');
  }

  Future<Map<String, dynamic>> postJson(
      Uri uri,
      Map<String, dynamic> body, {
        Map<String, String>? headers,
      }) async {
    final response = await _send(
          () => _client.post(
        uri,
        headers: _mergedHeaders(headers),
        body: jsonEncode(body),
      ),
      uri,
    );
    return _decodeMapResponse(response, uri);
  }

  Future<Map<String, dynamic>> putJson(
      Uri uri,
      Map<String, dynamic> body, {
        Map<String, String>? headers,
      }) async {
    final response = await _send(
          () => _client.put(
        uri,
        headers: _mergedHeaders(headers),
        body: jsonEncode(body),
      ),
      uri,
    );
    return _decodeMapResponse(response, uri);
  }

  Future<void> delete(Uri uri, {Map<String, String>? headers}) async {
    final response = await _send(
          () => _client.delete(uri, headers: headers),
      uri,
    );
    _checkStatus(response.statusCode, response.body, uri);
  }

  Future<dynamic> _getJson(Uri uri, {Map<String, String>? headers}) async {
    final response = await _send(
          () => _client.get(uri, headers: headers),
      uri,
    );
    _checkStatus(response.statusCode, response.body, uri);
    try {
      return jsonDecode(response.body);
    } on FormatException catch (e, st) {
      logError('ApiClient', e, st);
      throw const BadResponseException();
    }
  }

  Future<http.Response> _send(
      Future<http.Response> Function() request,
      Uri uri,
      ) async {
    try {
      return await request().timeout(timeout);
    } on SocketException catch (e, st) {
      logError('ApiClient', e, st);
      throw const NetworkException();
    } on TimeoutException catch (e, st) {
      logError('ApiClient', e, st);
      throw const NetworkException('Request timed out.');
    } on http.ClientException catch (e, st) {
      logError('ApiClient', e, st);
      throw const NetworkException();
    }
  }

  Map<String, dynamic> _decodeMapResponse(http.Response response, Uri uri) {
    _checkStatus(response.statusCode, response.body, uri);
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      logError('ApiClient', 'Non-map JSON from $uri');
      throw const BadResponseException();
    } on FormatException catch (e, st) {
      logError('ApiClient', e, st);
      throw const BadResponseException();
    }
  }

  void _checkStatus(int statusCode, String body, Uri uri) {
    if (statusCode >= 200 && statusCode < 300) {
      return;
    }
    if (statusCode == 401) {
      throw const UnauthorizedException();
    }
    if (statusCode == 404) {
      throw const NotFoundException();
    }
    if (statusCode >= 500 && statusCode < 600) {
      logError('ApiClient', 'Server $statusCode on $uri: $body');
      throw ServerException(statusCode);
    }
    logError('ApiClient', 'HTTP $statusCode on $uri: $body');
    throw BadResponseException('Request failed with status $statusCode.');
  }

  Map<String, String> _mergedHeaders(Map<String, String>? extra) {
    return {
      'Content-Type': 'application/json',
      ...?extra,
    };
  }
}