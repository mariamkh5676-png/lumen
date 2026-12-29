import 'package:material_ui/material_ui.dart';
import '../models/photo_item.dart';
import '../services/favorites_service.dart';
import 'photo_details_screen.dart';

Future<void> newCollection(BuildContext context) async {
  var name = '';
  final result = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('مجموعة جديدة'),
      content: TextField(autofocus: true, onChanged: (v) => name = v),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, name),
          child: const Text('إضافة'),
        ),
      ],
    ),
  );
  if (result != null) {
    await favoritesService.createCollection(result.replaceAll('/', ' '));
  }
}

void addToCollection(BuildContext context, PhotoItem photo) {
  showModalBottomSheet(
    context: context,
    builder: (sheet) => AnimatedBuilder(
      animation: favoritesService,
      builder: (context, _) => ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text('مجموعة جديدة'),
            onTap: () => newCollection(context),
          ),
          for (final name in favoritesService.collections.keys)
            ListTile(
              leading: const Icon(Icons.folder),
              title: Text(name),
              onTap: () {
                favoritesService.addPhotoToCollection(name, photo);
                Navigator.pop(sheet);
              },
            ),
        ],
      ),
    ),
  );
}

class CollectionsScreen extends StatelessWidget {
  const CollectionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المجموعات')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => newCollection(context),
        child: const Icon(Icons.add),
      ),
      body: AnimatedBuilder(
        animation: favoritesService,
        builder: (context, _) => ListView(
          children: [
            for (final entry in favoritesService.collections.entries)
              ExpansionTile(
                leading: const Icon(Icons.folder),
                title: Text('${entry.key} (${entry.value.length})'),
                children: [
                  for (final photo in entry.value)
                    ListTile(
                      leading: Image.network(photo.portraitUrl, width: 50),
                      title: Text(photo.photographer),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PhotoDetailsScreen(photo: photo),
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}