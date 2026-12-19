
import 'dart:convert';

import 'package:http/http.dart' as http;

class NseApiService {
  static const String _baseUrl = 'www.nseindia.in';

  Future<Map<String, dynamic>> fetchOptionChain({
    required String symbol,
    required String expiry,
  }) async {
    final uri = Uri.https(
      _baseUrl,
      '/api/option-chain-v3',
      {
        'type': 'Indices',
        'symbol': symbol,
        'expiry': expiry,
      },
    );

    try {
      final response = await http
          .get(
        uri,
        headers: {
          'Accept': 'application/json, text/plain, */*',
          'User-Agent':
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) '
              'AppleWebKit/537.36 (KHTML, like Gecko) '
              'Chrome/120.0.0.0 Safari/537.36',
          'Referer': 'https://www.nseindia.in/option-chain',
        },
      )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        throw Exception(
          'NSE request failed. Status: ${response.statusCode}',
        );
      }

      final decodedData = jsonDecode(response.body);

      if (decodedData is! Map<String, dynamic>) {
        throw Exception('Unexpected NSE response format.');
      }

      return decodedData;
    } catch (e) {
      throw Exception('Failed to fetch NSE option chain: $e');
    }
  }
}
