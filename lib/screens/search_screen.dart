import 'package:material_ui/material_ui.dart';
import '../core/app_strings.dart';
import '../models/photo_item.dart';
import '../services/pexels_service.dart';
import 'photo_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  static const List<String> _categories = [
    'Nature',
    'Minimal',
    'Amoled',
    'Space',
    'Architecture',
    'Neon',
  ];

  String _selectedCategory = 'Nature';
  Future<List<PhotoItem>>? _results;

  @override
  void initState() {
    super.initState();
    _results = _search('Nature');
  }

  Future<List<PhotoItem>> _search(String query) {
    final clean = query.trim().isEmpty ? 'wallpapers' : query.trim();
   return pexelsService.searchPhotos(query: clean);
  }

  void _runSearch([String? query]) {
    final q = (query ?? _controller.text).trim();
    setState(() {
      if (q.isNotEmpty) {
        _controller.text = q;
      }
      _results = _search(q.isEmpty ? _selectedCategory : q);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(translate('search'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) => _runSearch(value),
              decoration: InputDecoration(
                hintText: translate('searchHint'),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: () => _runSearch(),
                  icon: const Icon(Icons.arrow_forward),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                final selected = _selectedCategory == category;
                return ChoiceChip(
                  label: Text(category),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => _selectedCategory = category);
                    _runSearch(category);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: FutureBuilder<List<PhotoItem>>(
              future: _results,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(translate('loadError')),
                        const SizedBox(height: 10),
                        FilledButton(
                          onPressed: () => _runSearch(),
                          child: const Text('حاولي تاني'),
                        ),
                      ],
                    ),
                  );
                }
                final photos = snapshot.data ?? const [];
                if (photos.isEmpty) {
                  return Center(child: Text(translate('empty')));
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: photos.length,
                  itemBuilder: (context, index) {
                    final photo = photos[index];
                    final url = photo.portraitUrl.isNotEmpty
                        ? photo.portraitUrl
                        : photo.largeUrl;
                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PhotoDetailsScreen(photo: photo),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.network(
                          url,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const ColoredBox(
                            color: Color(0x225B5CE6),
                            child: Center(child: Icon(Icons.broken_image)),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}