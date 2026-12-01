class StoreProduct {
  const StoreProduct({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    this.slug = '',
    this.salePrice,
    this.category = 'Beauty',
    this.brand = 'ShobNow Studio',
    this.rating = 4.8,
    this.reviewCount = 0,
    this.stock = 20,
    this.description = 'A customer favourite from ShobNow.',
    this.isFeatured = false,
  });

  final String id;
  final String slug;
  final String name;
  final String image;
  final String category;
  final String brand;
  final String description;
  final double price;
  final double? salePrice;
  final double rating;
  final int reviewCount;
  final int stock;
  final bool isFeatured;

  double get currentPrice => salePrice ?? price;
  bool get hasDiscount => salePrice != null && salePrice! < price;
  int get discountPercent => hasDiscount ? ((price - salePrice!) / price * 100).round() : 0;

  factory StoreProduct.fromJson(Map<String, dynamic> json, String? imageUrl) {
    final media = json['media'] as List<dynamic>? ?? const [];
    final firstMedia = media.isNotEmpty && media.first is Map<String, dynamic>
        ? media.first as Map<String, dynamic>
        : const <String, dynamic>{};
    final category = json['category'];
    final brand = json['brand'];
    final ratingSummary = json['reviewSummary'];
    final price = double.tryParse('${json['price'] ?? 0}') ?? 0;
    final salePrice = double.tryParse('${json['salePrice'] ?? ''}');

    return StoreProduct(
      id: '${json['id'] ?? json['slug'] ?? json['name'] ?? 'item'}',
      slug: '${json['slug'] ?? ''}',
      name: '${json['name'] ?? 'ShobNow Product'}',
      image: imageUrl ?? '',
      price: price,
      salePrice: salePrice,
      category: category is Map ? '${category['name'] ?? 'Beauty'}' : 'Beauty',
      brand: brand is Map ? '${brand['name'] ?? 'ShobNow Studio'}' : 'ShobNow Studio',
      description: '${json['shortDescription'] ?? json['description'] ?? 'Discover your next favourite from ShobNow.'}',
      rating: double.tryParse('${ratingSummary is Map ? ratingSummary['averageRating'] ?? 4.8 : 4.8}') ?? 4.8,
      reviewCount: int.tryParse('${ratingSummary is Map ? ratingSummary['reviewCount'] ?? 0 : 0}') ?? 0,
      stock: int.tryParse('${json['stock'] ?? json['stockQuantity'] ?? 0}') ?? 0,
      isFeatured: json['isFeatured'] == true || json['displayType'] == 'FEATURED',
    );
  }
}

class StoreCategory {
  const StoreCategory({
    required this.id,
    required this.name,
    required this.slug,
    required this.image,
    this.productCount = 0,
    this.subCategories = const [],
  });

  final String id;
  final String name;
  final String slug;
  final String image;
  final int productCount;
  final List<StoreCategory> subCategories;

  factory StoreCategory.fromJson(Map<String, dynamic> json, String? imageUrl) {
    final count = json['_count'];
    final children = json['subCategories'] as List<dynamic>? ?? const [];
    return StoreCategory(
      id: '${json['id'] ?? json['slug'] ?? json['name']}',
      name: '${json['name'] ?? 'Category'}',
      slug: '${json['slug'] ?? ''}',
      image: imageUrl ?? '',
      productCount: count is Map ? int.tryParse('${count['products'] ?? 0}') ?? 0 : 0,
      subCategories: children.whereType<Map<String, dynamic>>().map((item) {
        return StoreCategory.fromJson(item, null);
      }).toList(),
    );
  }
}
