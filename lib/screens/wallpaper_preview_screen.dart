 import 'package:material_ui/material_ui.dart';
import '../core/app_strings.dart';
import '../models/photo_item.dart';

class WallpaperPreviewScreen extends StatefulWidget {
  const WallpaperPreviewScreen({super.key, required this.photo});

  final PhotoItem photo;

  @override
  State<WallpaperPreviewScreen> createState() => _WallpaperPreviewScreenState();
}

class _WallpaperPreviewScreenState extends State<WallpaperPreviewScreen> {
  bool _showOverlay = true;

  @override
  Widget build(BuildContext context) {
    final imageUrl = widget.photo.largeUrl.isNotEmpty
        ? widget.photo.largeUrl
        : widget.photo.portraitUrl;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => setState(() => _showOverlay = !_showOverlay),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              imageUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                );
              },
              errorBuilder: (_, _, _) => Center(
                child: Text(
                  translate('loadError'),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
            if (_showOverlay) ...[
              SafeArea(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: IconButton.filledTonal(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 110,
                left: 0,
                right: 0,
                child: Column(
                  children: const [
                    Text(
                      '09:41',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 64,
                        fontWeight: FontWeight.w200,
                        shadows: [Shadow(blurRadius: 16, color: Colors.black54)],
                      ),
                    ),
                    Text(
                      'Monday, Dec 28',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                        shadows: [Shadow(blurRadius: 10, color: Colors.black54)],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: 28,
                left: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '${widget.photo.photographer} · Pixabay',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}