import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  const ApiClient(
      this._client,
      this._store, {
        this.host = 'jsonplaceholder.typicode.com',
        this.timeout = const Duration(seconds: 10),
      });

  final http.Client _client;
  final SecureStore _store;
  final String host;
  final Duration timeout;

  Future<Map<String, String>> _headers({bool jsonBody = false}) async {
    final headers = <String, String>{
      'Accept': 'application/json',
    };
    if (jsonBody) {
      headers['Content-Type'] = 'application/json';
    }
    final token = await _store.readToken();
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    final uri = Uri.https(host, path, query);
    final headers = await _headers();
    final response = await _send(() => _client.get(uri, headers: headers));
    _check(response);
    return _decode(response);
  }

  Future<dynamic> post(String path, {Object? body}) async {
    final uri = Uri.https(host, path);
    final headers = await _headers(jsonBody: true);
    final encoded = body == null ? null : jsonEncode(body);
    final response = await _send(
          () => _client.post(uri, headers: headers, body: encoded),
    );
    _check(response);
    return _decode(response);
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(timeout);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException('Request timed out');
    }
  }

  void _check(http.Response response) {
    final code = response.statusCode;
    if (code >= 200 && code < 300) return;
    if (code == 401) throw const UnauthorizedException();
    if (code == 404) throw const NotFoundException();
    if (code >= 500) throw ServerException(code);
    throw BadResponseException('HTTP $code');
  }

  dynamic _decode(http.Response response) {
    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw const BadResponseException('Invalid JSON');
    }
  }
}