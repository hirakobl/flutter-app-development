import '../../models/cat_photo.dart';

sealed class GalleryState {
  const GalleryState();
}

final class GalleryLoading extends GalleryState {
  const GalleryLoading();
}

final class GalleryLoaded extends GalleryState {
  const GalleryLoaded(this.photos);

  final List<CatPhoto> photos;
}

final class GalleryError extends GalleryState {
  const GalleryError();
}
