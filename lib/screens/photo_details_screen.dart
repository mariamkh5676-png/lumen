import 'package:material_ui/material_ui.dart';
import '../core/app_strings.dart';
import '../models/photo_item.dart';
import '../services/favorites_service.dart';
import 'wallpaper_preview_screen.dart';
import 'collections_screen.dart';
import 'download_screen.dart';
class PhotoDetailsScreen extends StatelessWidget {
  const PhotoDetailsScreen({super.key, required this.photo});

  final PhotoItem photo;

  Color _parseHexColor(String hex) {
    final cleaned = hex.replaceAll('#', '').trim();
    if (cleaned.length == 6) {
      return Color(int.parse('FF$cleaned', radix: 16));
    }
    return const Color(0xFF5B5CE6);
  }

  @override
  Widget build(BuildContext context) {
    final avgColor = _parseHexColor(photo.avgColor);

    return Scaffold(
      appBar: AppBar(
        title: Text(translate('preview')),
        actions: [
          AnimatedBuilder(
            animation: favoritesService,
            builder: (context, _) {
              final fav = favoritesService.isFavorite(photo.id);
              return IconButton(
                tooltip: translate(fav ? 'removeFavorite' : 'addFavorite'),
                onPressed: () => favoritesService.toggleFavorite(photo),
                icon: Icon(fav ? Icons.favorite : Icons.favorite_border),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: AspectRatio(
              aspectRatio: 3 / 4,
              child: Image.network(
                photo.largeUrl.isNotEmpty ? photo.largeUrl : photo.portraitUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(child: CircularProgressIndicator());
                },
                errorBuilder: (_, _, _) => Container(
                  color: avgColor.withValues(alpha: 0.2),
                  alignment: Alignment.center,
                  child: Text(translate('loadError')),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${translate('photographer')}: ${photo.photographer}'),
                  const SizedBox(height: 8),
                  Text('${translate('dimensions')}: ${photo.width} × ${photo.height}'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text('${translate('avgColor')}: '),
                      Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: avgColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.black26),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(photo.avgColor),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Source: Pixabay',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
  onPressed: () => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => DownloadScreen(photo: photo)),
  ),
  icon: const Icon(Icons.download),
  label: const Text('تحميل'),
),
          OutlinedButton.icon(
  onPressed: () => addToCollection(context, photo),
  icon: const Icon(Icons.create_new_folder),
  label: const Text('ضيفي لمجموعة'),
),
          FilledButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => WallpaperPreviewScreen(photo: photo),
                ),
              );
            },
            icon: const Icon(Icons.wallpaper),
            label: Text(translate('preview')),
          ),
        ],
      ),
    );
  }
}