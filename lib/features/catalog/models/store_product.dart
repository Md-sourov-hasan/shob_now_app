class StoreProduct {
  const StoreProduct({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    this.slug = '',
    this.salePrice,
    this.category = '',
    this.brand = '',
    this.rating = 0,
    this.reviewCount = 0,
    this.stock,
    this.description = '',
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
  final int? stock;
  final bool isFeatured;

  double get currentPrice => salePrice ?? price;
  bool get hasDiscount => salePrice != null && salePrice! < price;
  int get discountPercent =>
      hasDiscount ? ((price - salePrice!) / price * 100).round() : 0;

  factory StoreProduct.fromJson(Map<String, dynamic> json, String? imageUrl) {
    final category = json['category'];
    final brand = json['brand'];
    final ratingSummary = json['reviewSummary'];
    final price = double.tryParse('${json['price'] ?? 0}') ?? 0;
    final salePrice = double.tryParse('${json['salePrice'] ?? ''}');

    return StoreProduct(
      id: '${json['id'] ?? json['slug'] ?? ''}',
      slug: '${json['slug'] ?? ''}',
      name: '${json['name'] ?? ''}',
      image: imageUrl ?? '',
      price: price,
      salePrice: salePrice,
      category: category is Map
          ? '${category['name'] ?? ''}'
          : '${category ?? ''}',
      brand: brand is Map ? '${brand['name'] ?? ''}' : '${brand ?? ''}',
      description: '${json['shortDescription'] ?? json['description'] ?? ''}',
      rating:
          double.tryParse(
            '${ratingSummary is Map ? ratingSummary['averageRating'] ?? '' : ''}',
          ) ??
          0,
      reviewCount:
          int.tryParse(
            '${ratingSummary is Map ? ratingSummary['reviewCount'] ?? 0 : 0}',
          ) ??
          0,
      stock: int.tryParse('${json['stock'] ?? json['stockQuantity'] ?? ''}'),
      isFeatured:
          json['isFeatured'] == true || json['displayType'] == 'FEATURED',
    );
  }
}

class StoreCategory {
  const StoreCategory({
    required this.id,
    required this.name,
    required this.slug,
    required this.image,
    this.productCount,
    this.subCategories = const [],
  });

  final String id;
  final String name;
  final String slug;
  final String image;
  final int? productCount;
  final List<StoreCategory> subCategories;

  factory StoreCategory.fromJson(Map<String, dynamic> json, String? imageUrl) {
    final count = json['_count'];
    final children = json['subCategories'] as List<dynamic>? ?? const [];
    return StoreCategory(
      id: '${json['id'] ?? json['slug'] ?? ''}',
      name: '${json['name'] ?? ''}',
      slug: '${json['slug'] ?? ''}',
      image: imageUrl ?? '',
      productCount: count is Map
          ? int.tryParse('${count['products'] ?? ''}')
          : null,
      subCategories: children.whereType<Map<String, dynamic>>().map((item) {
        return StoreCategory.fromJson(item, null);
      }).toList(),
    );
  }
}
