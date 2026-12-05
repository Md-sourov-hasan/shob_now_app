import 'package:get/get.dart';
import 'package:shob_now_app/features/catalog/models/store_product.dart';

class WishlistController extends GetxController {
  final RxMap<String, StoreProduct> products = <String, StoreProduct>{}.obs;
  StoreProduct? _pendingFavorite;

  bool contains(String productId) => products.containsKey(productId);

  void setPendingFavorite(StoreProduct product) {
    _pendingFavorite = product;
  }

  void savePendingFavorite() {
    final product = _pendingFavorite;
    _pendingFavorite = null;
    if (product != null) products[product.id] = product;
  }

  void toggle(StoreProduct product) {
    if (contains(product.id)) {
      products.remove(product.id);
    } else {
      products[product.id] = product;
    }
  }
}
