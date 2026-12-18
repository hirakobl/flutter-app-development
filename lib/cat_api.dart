import 'dart:convert';

import 'package:http/http.dart' as http;

class CatPhoto {
  const CatPhoto({
    required this.id,
    required this.url,
    required this.width,
    required this.height,
  });

  final String id;
  final Uri url;
  final int width;
  final int height;

  factory CatPhoto.fromJson(Object? json) {
    if (json
        case {
          'id': final String id,
          'url': final String source,
          'width': final int width,
          'height': final int height,
        }
        when id.isNotEmpty && width > 0 && height > 0) {
      final url = Uri.tryParse(source);
      if (url != null && url.scheme == 'https' && url.host.isNotEmpty) {
        return CatPhoto(id: id, url: url, width: width, height: height);
      }
    }
    throw const FormatException('Unexpected image metadata from The Cat API');
  }

  String get dimensions => '$width × $height';
}

class CatApi {
  CatApi(this._client);

  final http.Client _client;

  static final _endpoint = Uri.https('api.thecatapi.com', '/v1/images/search', {
    'limit': '10',
    'mime_types': 'jpg,png',
  });

  Future<List<CatPhoto>> fetchPhotos() async {
    final response = await _client
        .get(_endpoint)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw http.ClientException('The Cat API returned ${response.statusCode}');
    }

    final json = jsonDecode(utf8.decode(response.bodyBytes));
    if (json is! List || json.length != 10) {
      throw const FormatException('Expected ten images from The Cat API');
    }
    return List.unmodifiable(json.map(CatPhoto.fromJson));
  }
}
