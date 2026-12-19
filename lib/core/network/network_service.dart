import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';

class NetworkService {
  final http.Client _client;

  NetworkService({http.Client? client})
      : _client = client ?? http.Client();

  Future<dynamic> get(
      String url, {
        Map<String, String>? headers,
      }) async {
    try {
      final uri = Uri.parse(url);

      final response = await _client
          .get(
        uri,
        headers: {
          ...ApiConfig.defaultHeaders,
          ...?headers,
        },
      )
          .timeout(ApiConfig.receiveTimeout);

      return _handleResponse(response);
    } catch (e) {
      throw Exception('Network Error: $e');
    }
  }

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      if (response.body.isEmpty) return null;

      return jsonDecode(response.body);
    }

    throw Exception(
      'HTTP Error: ${response.statusCode}',
    );
  }

  void dispose() {
    _client.close();
  }
}