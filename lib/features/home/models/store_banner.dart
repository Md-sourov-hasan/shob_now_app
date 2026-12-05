class StoreBanner {
  const StoreBanner({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.image,
    required this.targetUrl,
    required this.position,
  });

  final String id;
  final String title;
  final String subtitle;
  final String image;
  final String targetUrl;
  final int position;

  factory StoreBanner.fromJson(Map<String, dynamic> json, String? imageUrl) {
    return StoreBanner(
      id: '${json['id'] ?? ''}',
      title: '${json['title'] ?? ''}',
      subtitle: '${json['subtitle'] ?? ''}',
      image: imageUrl ?? '',
      targetUrl: '${json['targetUrl'] ?? ''}',
      position: int.tryParse('${json['position'] ?? ''}') ?? 0,
    );
  }
}
