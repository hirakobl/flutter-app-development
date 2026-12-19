import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../models/cat_photo.dart';
import 'cubit/gallery_cubit.dart';
import 'cubit/gallery_state.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<GalleryCubit, GalleryState>(
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: const FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('Шагдаров Галсан Батоевич'),
          ),
          actions: [
            IconButton(
              tooltip: 'Обновить фотографии',
              onPressed: state is GalleryLoading
                  ? null
                  : context.read<GalleryCubit>().load,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Лабораторная работа № 6 · ИСТУ-23',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Котогалерея',
                            style: theme.textTheme.displaySmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1.2,
                            ),
                          ),
                          if (state case GalleryLoaded(:final photos))
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                '${photos.length} фото · The Cat API',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  switch (state) {
                    GalleryLoading() => const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: CircularProgressIndicator(
                          semanticsLabel: 'Загрузка фотографий',
                        ),
                      ),
                    ),
                    GalleryError() => SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Не удалось загрузить фотографии'),
                            const SizedBox(height: 8),
                            FilledButton(
                              onPressed: context.read<GalleryCubit>().load,
                              child: const Text('Повторить'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    GalleryLoaded(:final photos) => SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      sliver: SliverGrid.builder(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 280,
                              childAspectRatio: 1.02,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                            ),
                        itemCount: photos.length,
                        itemBuilder: (context, index) =>
                            _PhotoCard(photo: photos[index]),
                      ),
                    ),
                  },
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PhotoCard extends StatelessWidget {
  const _PhotoCard({required this.photo});

  final CatPhoto photo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push<void>(
          MaterialPageRoute(builder: (_) => _PhotoDetails(photo: photo)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _NetworkPhoto(photo: photo, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${photo.dimensions} px',
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  const Icon(Icons.north_east_rounded, size: 15),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoDetails extends StatelessWidget {
  const _PhotoDetails({required this.photo});

  final CatPhoto photo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('О фотографии')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: (MediaQuery.sizeOf(context).height * .53)
                        .clamp(170.0, 520.0)
                        .toDouble(),
                    child: _NetworkPhoto(photo: photo, fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  '${photo.dimensions} px',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text('ID: ${photo.id}'),
                const SizedBox(height: 8),
                Text(
                  'Ссылка на изображение',
                  style: theme.textTheme.labelLarge,
                ),
                SelectableText(photo.url.toString()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NetworkPhoto extends StatelessWidget {
  const _NetworkPhoto({required this.photo, required this.fit});

  final CatPhoto photo;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: IgnorePointer(
        child: Image.network(
          photo.imageUrl.toString(),
          fit: fit,
          semanticLabel: 'Фотография кошки',
          webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
          errorBuilder: (_, _, _) => const Center(
            child: Icon(
              Icons.broken_image_outlined,
              semanticLabel: 'Фото недоступно',
            ),
          ),
        ),
      ),
    );
  }
}
