import 'package:get/get.dart';
import 'package:shob_now_app/core/constants/api_endpoints.dart';
import 'package:shob_now_app/core/services/api_client.dart';
import 'package:shob_now_app/features/catalog/models/store_product.dart';

class StorefrontController extends GetxController {
  final ApiClient _api = ApiClient();
  final RxList<StoreProduct> products = <StoreProduct>[].obs;
  final RxList<StoreCategory> categories = <StoreCategory>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool hasApiData = false.obs;
  final RxString searchQuery = ''.obs;

  static const List<String> _fallbackProducts = [
    'assets/images/products/prod-bien-pink.jpg',
    'assets/images/products/prod-green-jar.jpg',
    'assets/images/products/prod-peach-colvea.jpg',
    'assets/images/products/prod-red-jars.jpg',
  ];

  static const List<Map<String, String>> _categoryAssets = [
    {'name': 'Skin Care', 'slug': 'skin-care', 'image': 'assets/images/categories/cat-skincare.png'},
    {'name': 'Personal Care', 'slug': 'personal-care', 'image': 'assets/images/categories/cat-personalcare.png'},
    {'name': 'Makeup', 'slug': 'makeup', 'image': 'assets/images/categories/cat-makeup.png'},
    {'name': 'Lip Care', 'slug': 'lip-care', 'image': 'assets/images/categories/cat-lipcare.png'},
    {'name': 'Hair Care', 'slug': 'hair-care', 'image': 'assets/images/categories/cat-haircare.png'},
    {'name': 'Fragrance', 'slug': 'fragrance', 'image': 'assets/images/categories/cat-fragrance.png'},
    {'name': 'Food & Supplements', 'slug': 'food-supps', 'image': 'assets/images/categories/cat-foodsupps.png'},
    {'name': 'Combo Set', 'slug': 'combo-set', 'image': 'assets/images/categories/cat-comboset.png'},
    {'name': 'Body Care', 'slug': 'body-care', 'image': 'assets/images/categories/cat-bodycare.png'},
    {'name': 'Bags', 'slug': 'bags', 'image': 'assets/images/categories/cat-bags.png'},
    {'name': 'Baby Care', 'slug': 'baby-products', 'image': 'assets/images/categories/cat-babyproducts.png'},
    {'name': 'Jewelry', 'slug': 'jewelry', 'image': 'assets/images/categories/cat-accessories.png'},
  ];

  @override
  void onInit() {
    super.onInit();
    _setFallbackData();
    loadStorefront();
  }

  List<StoreProduct> get visibleProducts {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return products;
    return products.where((product) {
      return product.name.toLowerCase().contains(query) ||
          product.brand.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);
    }).toList();
  }

  List<StoreProduct> get dealProducts => products.where((product) => product.hasDiscount).toList();

  StoreProduct? productBySlug(String slug) {
    for (final product in products) {
      if (product.slug == slug || product.id == slug || product.name == slug) return product;
    }
    return null;
  }

  Future<void> loadStorefront() async {
    isLoading.value = true;
    try {
      final values = await Future.wait([
        _api.get(ApiEndpoints.bestSellingProducts),
        _api.get(ApiEndpoints.categories),
      ]);
      final productData = values[0] is Map ? (values[0] as Map)['data'] : null;
      final categoryData = values[1] is Map ? (values[1] as Map)['data'] : null;
      if (productData is List && productData.isNotEmpty) {
        final parsed = productData.whereType<Map<String, dynamic>>().toList().asMap().entries.map((entry) {
          final json = entry.value;
          final media = json['media'] as List<dynamic>? ?? const [];
          final mediaItem = media.isNotEmpty && media.first is Map ? media.first as Map : const {};
          final image = _api.resolveImage('${mediaItem['thumbnailUrl'] ?? mediaItem['imageUrl'] ?? ''}');
          final fallback = _fallbackProducts[entry.key % _fallbackProducts.length];
          final product = StoreProduct.fromJson(json, image);
          if (product.image.isNotEmpty) return product;
          return StoreProduct(
            id: product.id,
            slug: product.slug,
            name: product.name,
            image: fallback,
            price: product.price,
            salePrice: product.salePrice,
            category: product.category,
            brand: product.brand,
            rating: product.rating,
            reviewCount: product.reviewCount,
            stock: product.stock,
            description: product.description,
            isFeatured: product.isFeatured,
          );
        }).toList();
        products.assignAll(parsed);
        hasApiData.value = true;
      }
      if (categoryData is List && categoryData.isNotEmpty) {
        final parsedCategories = categoryData.whereType<Map<String, dynamic>>().toList().asMap().entries.map((entry) {
          final json = entry.value;
          final slug = '${json['slug'] ?? ''}'.toLowerCase();
          final fallback = _categoryAssets.firstWhere(
            (item) => slug.contains(item['slug']!) || '${json['name']}'.toLowerCase().contains(item['name']!.toLowerCase().split(' ').first),
            orElse: () => _categoryAssets[entry.key % _categoryAssets.length],
          )['image']!;
          final remoteImage = _api.resolveImage(json['image'] as String?);
          final category = StoreCategory.fromJson(json, remoteImage ?? fallback);
          if (category.image.isNotEmpty) return category;
          return StoreCategory(id: category.id, name: category.name, slug: category.slug, image: fallback, productCount: category.productCount, subCategories: category.subCategories);
        }).toList();
        categories.assignAll(parsedCategories);
        hasApiData.value = true;
      }
    } catch (_) {
      hasApiData.value = false;
    } finally {
      isLoading.value = false;
    }
  }

  void _setFallbackData() {
    products.assignAll([
      StoreProduct(id: 'bien-pink', slug: 'bien-peony-rose-cream', name: 'Bien Peony & Rose Face Cream', price: 1890, salePrice: 1490, image: _fallbackProducts[0], category: 'Skin Care', rating: 4.9, reviewCount: 128, isFeatured: true),
      StoreProduct(id: 'green-jar', slug: 'daily-barrier-moisturizer', name: 'Daily Barrier Moisturizer', price: 1650, salePrice: 1320, image: _fallbackProducts[1], category: 'Skin Care', rating: 4.8, reviewCount: 86, isFeatured: true),
      StoreProduct(id: 'peach-colvea', slug: 'peach-glow-serum', name: 'Peach Glow Repair Serum', price: 2100, salePrice: 1780, image: _fallbackProducts[2], category: 'Serums', rating: 4.7, reviewCount: 64),
      StoreProduct(id: 'red-jars', slug: 'calming-cream-set', name: 'Calming Cream Duo Set', price: 2450, salePrice: 1990, image: _fallbackProducts[3], category: 'Combo Set', rating: 4.9, reviewCount: 73),
    ]);
    categories.assignAll(_categoryAssets.map((item) => StoreCategory(
      id: item['slug']!,
      name: item['name']!,
      slug: item['slug']!,
      image: item['image']!,
      productCount: 12,
    )));
  }

  @override
  void onClose() {
    _api.close();
    super.onClose();
  }
}
