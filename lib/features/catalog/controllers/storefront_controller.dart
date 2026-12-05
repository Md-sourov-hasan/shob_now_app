import 'package:get/get.dart';
import 'package:shob_now_app/core/constants/api_endpoints.dart';
import 'package:shob_now_app/core/services/api_client.dart';
import 'package:shob_now_app/features/catalog/models/store_product.dart';
import 'package:shob_now_app/features/home/models/store_banner.dart';
import 'package:shob_now_app/features/home/models/store_brand.dart';

class StorefrontController extends GetxController {
  final ApiClient _api = ApiClient();
  final RxList<StoreProduct> products = <StoreProduct>[].obs;
  final RxList<StoreCategory> categories = <StoreCategory>[].obs;
  final RxList<StoreBrand> brands = <StoreBrand>[].obs;
  final RxList<StoreBanner> banners = <StoreBanner>[].obs;
  final RxBool isLoading = true.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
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

  List<StoreProduct> get dealProducts =>
      products.where((product) => product.hasDiscount).toList();

  StoreProduct? productBySlug(String slug) {
    for (final product in products) {
      if (product.slug == slug || product.id == slug || product.name == slug) {
        return product;
      }
    }
    return null;
  }

  Future<void> loadStorefront() async {
    isLoading.value = true;
    products.clear();
    categories.clear();
    brands.clear();
    banners.clear();
    try {
      final response = await _api.get(ApiEndpoints.bestSellingProducts);
      final data = response is Map ? response['data'] : null;
      if (data is List) {
        products.assignAll(
          data
              .whereType<Map>()
              .map((raw) {
                final json = Map<String, dynamic>.from(raw);
                final media = json['media'];
                final mediaItem =
                    media is List && media.isNotEmpty && media.first is Map
                    ? media.first as Map
                    : const {};
                final image = _api.resolveImage(
                  '${mediaItem['thumbnailUrl'] ?? mediaItem['imageUrl'] ?? ''}',
                );
                return StoreProduct.fromJson(json, image);
              })
              .where(
                (product) => product.id.isNotEmpty && product.name.isNotEmpty,
              ),
        );
      }
    } catch (_) {
      products.clear();
    }

    try {
      final response = await _api.get(ApiEndpoints.categories);
      final data = response is Map ? response['data'] : null;
      if (data is List) {
        categories.assignAll(
          data
              .whereType<Map>()
              .map((raw) {
                final json = Map<String, dynamic>.from(raw);
                final image = _api.resolveImage(json['image'] as String?);
                return StoreCategory.fromJson(json, image);
              })
              .where(
                (category) =>
                    category.id.isNotEmpty && category.name.isNotEmpty,
              ),
        );
      }
    } catch (_) {
      categories.clear();
    }

    try {
      final response = await _api.get(ApiEndpoints.brands);
      final data = response is Map ? response['data'] : null;
      if (data is List) {
        brands.assignAll(
          data
              .whereType<Map>()
              .map((raw) {
                final json = Map<String, dynamic>.from(raw);
                final logo = _api.resolveImage(json['logo'] as String?);
                return StoreBrand.fromJson(json, logo);
              })
              .where((brand) => brand.id.isNotEmpty && brand.name.isNotEmpty),
        );
      }
    } catch (_) {
      brands.clear();
    }

    try {
      final response = await _api.get(ApiEndpoints.primaryBanners);
      final data = response is Map ? response['data'] : null;
      if (data is List) {
        banners.assignAll(
          data
              .whereType<Map>()
              .map((raw) {
                final json = Map<String, dynamic>.from(raw);
                final image = _api.resolveImage(json['image'] as String?);
                return StoreBanner.fromJson(json, image);
              })
              .where((banner) => banner.id.isNotEmpty),
        );
      }
    } catch (_) {
      banners.clear();
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    _api.close();
    super.onClose();
  }
}
