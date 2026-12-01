import 'package:get/get.dart';
import 'package:shob_now_app/features/catalog/models/store_product.dart';

class CartLine {
  CartLine({required this.product, this.quantity = 1});

  final StoreProduct product;
  int quantity;
  double get total => product.currentPrice * quantity;
}

class CartController extends GetxController {
  final RxMap<String, CartLine> items = <String, CartLine>{}.obs;

  int get itemCount => items.values.fold(0, (total, line) => total + line.quantity);
  double get subtotal => items.values.fold(0, (total, line) => total + line.total);
  double get delivery => subtotal >= 2500 || subtotal == 0 ? 0 : 80;
  double get total => subtotal + delivery;
  double get freeDeliveryProgress => (subtotal / 2500).clamp(0, 1).toDouble();

  void add(StoreProduct product) {
    final line = items[product.id];
    if (line == null) {
      items[product.id] = CartLine(product: product);
    } else {
      line.quantity += 1;
      items.refresh();
    }
  }

  void changeQuantity(String id, int amount) {
    final line = items[id];
    if (line == null) return;
    line.quantity += amount;
    if (line.quantity < 1) {
      items.remove(id);
    } else {
      items.refresh();
    }
  }

  void remove(String id) => items.remove(id);
  void clear() => items.clear();
}
