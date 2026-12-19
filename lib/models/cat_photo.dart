class CatPhoto {
  const CatPhoto({
    required this.id,
    required this.url,
    required this.imageUrl,
    required this.width,
    required this.height,
  });

  final String id;
  final Uri url;
  final Uri imageUrl;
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
        final imageUrl = switch (json) {
          {'imagePath': final String path}
              when _localImagePath.hasMatch(path) =>
            Uri.base.resolve(path),
          _ => url,
        };
        return CatPhoto(
          id: id,
          url: url,
          imageUrl: imageUrl,
          width: width,
          height: height,
        );
      }
    }
    throw const FormatException('Unexpected image metadata from The Cat API');
  }

  String get dimensions => '$width × $height';

  static final _localImagePath = RegExp(
    r'^/api/images/[A-Za-z0-9_-]{1,150}\.(?:jpe?g|png)$',
    caseSensitive: false,
  );
}
