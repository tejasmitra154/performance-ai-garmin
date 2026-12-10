import 'dart:convert';

import 'package:http/http.dart' as http;

class GarminService {
  static const String _baseUrl = 'https://personal.connectapi.garmin.com';

  final String _apiKey;

  String? _accessToken;
  DateTime? _tokenExpiration;

  GarminService({required String apiKey}) : _apiKey = apiKey.trim();

  Future<void> authenticate() async {
    final url = Uri.parse(
      '$_baseUrl/personalapitoken-service/'
      'personal-api/personal-api-key/token',
    );

    final response = await http
        .post(url, headers: {'Authorization': 'ApiKey $_apiKey'})
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Garmin authentication failed: ${response.statusCode}');
    }

    final token = response.body.trim();

    if (token.isEmpty) {
      throw Exception('Garmin returned an empty access token');
    }

    _accessToken = token;

    _tokenExpiration = DateTime.now().add(const Duration(hours: 23));
  }

  Future<void> _ensureAuthenticated() async {
    if (_accessToken == null ||
        _tokenExpiration == null ||
        DateTime.now().isAfter(_tokenExpiration!)) {
      await authenticate();
    }
  }

  Future<dynamic> get(
    String endpoint, {
    Map<String, String>? queryParameters,
  }) async {
    await _ensureAuthenticated();

    final url = Uri.parse('$_baseUrl$endpoint')
        .replace(queryParameters: queryParameters);

    var response = await http
        .get(
          url,
          headers: {
            'Authorization': 'Bearer $_accessToken',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 401) {
      await authenticate();

      response = await http
          .get(
            url,
            headers: {
              'Authorization': 'Bearer $_accessToken',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 15));
    }

    if (response.statusCode != 200) {
      throw Exception('Garmin request failed: ${response.statusCode}');
    }

    return jsonDecode(response.body);
  }
}
