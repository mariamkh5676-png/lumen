import 'package:material_ui/material_ui.dart';
import '../models/photo_item.dart';
import '../services/pexels_service.dart';
import 'photo_details_screen.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  static const _categories = {
    'طبيعة': 'nature',
    'مدن': 'city',
    'تجريدي': 'abstract',
    'فضاء': 'space',
    'حيوانات': 'animals',
    'زهور': 'flowers',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الأقسام')),
      body: ListView(
        children: [
          for (final entry in _categories.entries)
            ListTile(
              title: Text(entry.key),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CategoryPhotosScreen(
                    title: entry.key,
                    query: entry.value,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class CategoryPhotosScreen extends StatefulWidget {
  const CategoryPhotosScreen({
    super.key,
    required this.title,
    required this.query,
  });

  final String title;
  final String query;

  @override
  State<CategoryPhotosScreen> createState() => _CategoryPhotosScreenState();
}

class _CategoryPhotosScreenState extends State<CategoryPhotosScreen> {
  late final Future<List<PhotoItem>> _photos =
      pexelsService.searchPhotos(query: widget.query);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: FutureBuilder<List<PhotoItem>>(
        future: _photos,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('الصور ما حملتش'));
          }
          final photos = snapshot.data ?? [];
          return GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.7,
            ),
            itemCount: photos.length,
            itemBuilder: (context, index) {
              final photo = photos[index];
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PhotoDetailsScreen(photo: photo),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(photo.portraitUrl, fit: BoxFit.cover),
                ),
              );
            },
          );
        },
      ),
    );
  }
}