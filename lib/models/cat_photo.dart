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
