class StoreBrand {
  const StoreBrand({
    required this.id,
    required this.name,
    required this.slug,
    required this.logo,
    required this.productCount,
  });

  final String id;
  final String name;
  final String slug;
  final String logo;
  final int productCount;

  factory StoreBrand.fromJson(Map<String, dynamic> json, String? logoUrl) {
    final count = json['_count'];
    return StoreBrand(
      id: '${json['id'] ?? ''}',
      name: '${json['name'] ?? ''}',
      slug: '${json['slug'] ?? ''}',
      logo: logoUrl ?? '',
      productCount: count is Map
          ? int.tryParse('${count['products'] ?? 0}') ?? 0
          : 0,
    );
  }
}
