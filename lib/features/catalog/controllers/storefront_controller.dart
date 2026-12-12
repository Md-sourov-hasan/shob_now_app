import 'package:get/get.dart';
import 'package:shob_now_app/core/data/static_store_data.dart';
import 'package:shob_now_app/features/catalog/models/store_product.dart';
import 'package:shob_now_app/features/home/models/store_banner.dart';
import 'package:shob_now_app/features/home/models/store_brand.dart';

class StorefrontController extends GetxController {
  final RxList<StoreProduct> products = <StoreProduct>[].obs;
  final RxList<StoreCategory> categories = <StoreCategory>[].obs;
  final RxList<StoreBrand> brands = <StoreBrand>[].obs;
  final RxList<StoreBanner> banners = <StoreBanner>[].obs;
  final RxBool isLoading = false.obs;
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
    products.assignAll(StaticStoreData.products);
    categories.assignAll(StaticStoreData.categories);
    brands.assignAll(StaticStoreData.brands);
    banners.assignAll(StaticStoreData.banners);
    isLoading.value = false;
  }
}
