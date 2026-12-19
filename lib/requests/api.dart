import 'dart:convert';

import 'package:http/http.dart' as http;

class CatApi {
  CatApi(this._client);

  final http.Client _client;

  static final _endpoint = Uri.https('api.thecatapi.com', '/v1/images/search', {
    'limit': '10',
    'mime_types': 'jpg,png',
  });

  Future<List<Object?>> fetchPhotos() async {
    final endpoint = const bool.fromEnvironment('CAT_API_RELAY')
        ? Uri.base.resolve('/api/photos')
        : _endpoint;
    final response = await _client
        .get(endpoint)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw http.ClientException('The Cat API returned ${response.statusCode}');
    }

    final json = jsonDecode(utf8.decode(response.bodyBytes));
    if (json is! List || json.length != 10) {
      throw const FormatException('Expected ten images from The Cat API');
    }
    return json.cast<Object?>();
  }
}
