import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:gal/gal.dart';
import 'package:material_ui/material_ui.dart';
import '../core/app_strings.dart';
import '../models/photo_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DownloadScreen extends StatefulWidget {
  const DownloadScreen({super.key, required this.photo});

  final PhotoItem photo;

  @override
  State<DownloadScreen> createState() => _DownloadScreenState();
}

class _DownloadScreenState extends State<DownloadScreen> {
  String _quality = 'high';
  bool _downloading = false;
  double _progress = 0;
  String? _statusMessage;
  @override
void initState() {
  super.initState();
  SharedPreferences.getInstance().then((prefs) {
    if (!mounted) return;
    setState(() {
      _quality = prefs.getString('quality') == 'medium' ? 'medium' : 'high';
    });
  });
}

  String _urlForQuality() {
    if (_quality == 'medium' && widget.photo.portraitUrl.isNotEmpty) {
      return widget.photo.portraitUrl;
    }
    return widget.photo.largeUrl.isNotEmpty
        ? widget.photo.largeUrl
        : widget.photo.portraitUrl;
  }

  Future<void> _downloadAndSave() async {
    final url = _urlForQuality();
    if (url.isEmpty) return;

    setState(() {
      _downloading = true;
      _progress = 0;
      _statusMessage = null;
    });

    try {
      final response = await Dio().get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
        onReceiveProgress: (received, total) {
          if (total > 0 && mounted) {
            setState(() => _progress = received / total);
          }
        },
      );

      final bytes = Uint8List.fromList(response.data ?? const []);
      if (bytes.isEmpty) {
        throw Exception('Empty image bytes');
      }

      await Gal.putImageBytes(
        bytes,
        album: 'Lumen',
        name: 'lumen_${widget.photo.id}_$_quality',
      );

      if (!mounted) return;
      setState(() {
        _statusMessage = 'تم حفظ الصورة في المعرض (Lumen)';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _statusMessage = '${translate('loadError')}: $e';
      });
    } finally {
      if (mounted) {
        setState(() => _downloading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تحميل الخلفية')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'اختاري جودة التحميل:',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'high',
                  label: Text('عالية (HD)'),
                  icon: Icon(Icons.high_quality),
                ),
                ButtonSegment(
                  value: 'medium',
                  label: Text('متوسطة'),
                  icon: Icon(Icons.sd),
                ),
              ],
              selected: {_quality},
              onSelectionChanged: _downloading
                  ? null
                  : (selection) {
                      setState(() => _quality = selection.first);
                    },
            ),
            const SizedBox(height: 20),
            if (_downloading) ...[
              LinearProgressIndicator(value: _progress > 0 ? _progress : null),
              const SizedBox(height: 8),
              Text(
                '${(_progress * 100).toStringAsFixed(0)}%',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
            ],
            FilledButton.icon(
              onPressed: _downloading ? null : _downloadAndSave,
              icon: const Icon(Icons.download),
              label: Text(_downloading ? 'جاري التحميل...' : 'حفظ في المعرض'),
            ),
            if (_statusMessage != null) ...[
              const SizedBox(height: 16),
              Text(
                _statusMessage!,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}