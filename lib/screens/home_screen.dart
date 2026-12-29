import 'package:material_ui/material_ui.dart';

import '../models/photo_item.dart';
import '../services/auth_service.dart';
import '../services/favorites_service.dart';
import '../services/pexels_service.dart';
import 'favorites_screen.dart';
import 'photo_details_screen.dart';
import 'search_screen.dart';
import 'categories_screen.dart';
import 'profile_screen.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<PhotoItem>> _photos = pexelsService.fetchCurated();

  void _retry() {
    setState(() {
      _photos = pexelsService.fetchCurated();
    });
  }

  Future<void> _handleLogout() async {
    favoritesService.stop();
    await authService.logout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
  icon: const Icon(Icons.category),
  label: const Text('الأقسام'),
  onPressed: () => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const CategoriesScreen()),
  ),
),
      appBar: AppBar(
        leading: IconButton(
  icon: const Icon(Icons.person),
  onPressed: () => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const ProfileScreen()),
  ),
),
        title: const Text('Lumen · Pixabay'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
              );
            },
            icon: const Icon(Icons.favorite),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              );
            },
            icon: const Icon(Icons.search),
          ),
          IconButton(
            onPressed: _handleLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: FutureBuilder<List<PhotoItem>>(
        future: _photos,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('الصور ما حملتش'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _retry,
                    child: const Text('حاولي تاني'),
                  ),
                ],
              ),
            );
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
              final imageUrl = photo.portraitUrl.isNotEmpty
                  ? photo.portraitUrl
                  : photo.largeUrl;

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PhotoDetailsScreen(photo: photo),
                    ),
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const ColoredBox(
                                            color: Color.fromARGB(75, 91, 91, 230),
                      child: Center(child: Icon(Icons.broken_image)),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}