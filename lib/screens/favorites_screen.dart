import 'package:material_ui/material_ui.dart';
import '../services/favorites_service.dart';
import 'photo_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المفضلة')),
      body: AnimatedBuilder(
        animation: favoritesService,
        builder: (context, _) {
          final photos = favoritesService.items;
          if (photos.isEmpty) {
            return const Center(child: Text('لسه مفيش صور في المفضلة'));
          }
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