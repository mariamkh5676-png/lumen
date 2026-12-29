class PhotoItem {
  const PhotoItem({
    required this.id,
    required this.photographer,
    required this.width,
    required this.height,
    required this.avgColor,
    required this.portraitUrl,
    required this.largeUrl,
    required this.originalUrl,
  });

  final int id;
  final String photographer;
  final int width;
  final int height;
  final String avgColor;
  final String portraitUrl;
  final String largeUrl;
  final String originalUrl;

  factory PhotoItem.fromPexelsJson(Map<String, dynamic> json) {
    final src = (json['src'] as Map<String, dynamic>? ?? const {});
    return PhotoItem(
      id: json['id'] as int,
      photographer: json['photographer'] as String? ?? 'Unknown',
      width: (json['width'] as num? ?? 0).toInt(),
      height: (json['height'] as num? ?? 0).toInt(),
      avgColor: json['avg_color'] as String? ?? '#5B5CE6',
      portraitUrl: src['portrait'] as String? ?? src['large'] as String? ?? '',
      largeUrl: src['large'] as String? ?? '',
      originalUrl: src['original'] as String? ?? src['large'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'photographer': photographer,
      'width': width,
      'height': height,
      'avg_color': avgColor,
      'src': {
        'portrait': portraitUrl,
        'large': largeUrl,
        'original': originalUrl,
      },
    };
  }
}
