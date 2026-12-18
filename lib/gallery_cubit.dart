import 'package:flutter_bloc/flutter_bloc.dart';

import 'cat_api.dart';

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

class GalleryCubit extends Cubit<GalleryState> {
  GalleryCubit(this._api) : super(const GalleryLoading());

  final CatApi _api;
  bool _requestInProgress = false;

  Future<void> load() async {
    if (_requestInProgress || isClosed) return;

    _requestInProgress = true;
    emit(const GalleryLoading());
    try {
      final photos = await _api.fetchPhotos();
      if (!isClosed) emit(GalleryLoaded(photos));
    } catch (error, stackTrace) {
      if (!isClosed) {
        addError(error, stackTrace);
        emit(const GalleryError());
      }
    } finally {
      _requestInProgress = false;
    }
  }
}
