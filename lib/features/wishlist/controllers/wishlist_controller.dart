import 'package:get/get.dart';
import 'package:shob_now_app/features/catalog/models/store_product.dart';

class WishlistController extends GetxController {
  final RxMap<String, StoreProduct> products = <String, StoreProduct>{}.obs;

  bool contains(String productId) => products.containsKey(productId);

  void toggle(StoreProduct product) {
    if (contains(product.id)) {
      products.remove(product.id);
    } else {
      products[product.id] = product;
    }
  }
}
