import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/cat_photo.dart';
import '../../requests/api.dart';
import 'gallery_state.dart';

class GalleryCubit extends Cubit<GalleryState> {
  GalleryCubit(this._api) : super(const GalleryLoading());

  final CatApi _api;
  bool _requestInProgress = false;

  Future<void> load() async {
    if (_requestInProgress || isClosed) return;

    _requestInProgress = true;
    emit(const GalleryLoading());
    try {
      final response = await _api.fetchPhotos();
      final photos = List<CatPhoto>.unmodifiable(
        response.map(CatPhoto.fromJson),
      );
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
