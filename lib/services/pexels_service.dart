 import 'package:dio/dio.dart';
import '../models/photo_item.dart';

class PexelsService {
  PexelsService({required this.apiKey});

  final String apiKey;
  final Dio _dio = Dio(BaseOptions(baseUrl: 'https://pixabay.com/api/'));

  Future<List<PhotoItem>> _get(Map<String, dynamic> params) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '',
      queryParameters: {'key': apiKey, ...params},
    );
    final list = res.data?['hits'] as List? ?? const [];
    return list.map((e) {
      final large = e['largeImageURL'] as String? ?? '';
      return PhotoItem(
        id: e['id'] as int,
        photographer: e['user'] as String? ?? 'Unknown',
        width: e['imageWidth'] as int? ?? 0,
        height: e['imageHeight'] as int? ?? 0,
        avgColor: '#5B5CE6',
        portraitUrl: e['webformatURL'] as String? ?? large,
        largeUrl: large,
        originalUrl: large,
      );
    }).toList();
  }

  Future<List<PhotoItem>> fetchCurated({int page = 1, int perPage = 24}) {
    return _get({'page': page, 'per_page': perPage});
  }

  Future<List<PhotoItem>> searchPhotos({
    required String query,
    String? color,
    String? orientation,
    int page = 1,
    int perPage = 24,
  }) {
    return _get({
      'q': query,
      'page': page,
      'per_page': perPage,
      if (color != null && color.isNotEmpty) 'colors': color,
      if (orientation == 'portrait') 'orientation': 'vertical',
      if (orientation == 'landscape') 'orientation': 'horizontal',
    });
  }

  Future<PhotoItem> fetchPhotoById(int id) async {
    final photos = await _get({'id': id});
    return photos.first;
  }
}

final pexelsService = PexelsService(apiKey: '59433242-2fb4e7cf0538153d35e6a972b');