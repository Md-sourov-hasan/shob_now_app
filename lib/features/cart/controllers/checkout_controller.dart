import 'package:get/get.dart';
import 'package:shob_now_app/core/data/static_store_data.dart';
import 'package:shob_now_app/features/cart/controllers/cart_controller.dart';

class CheckoutController extends GetxController {
  CheckoutController(this.cart);

  final CartController cart;
  final RxBool isSubmitting = false.obs;
  final RxString selectedPayment = 'CASH_ON_DELIVERY'.obs;
  final RxString orderNumber = ''.obs;

  Future<String?> placeOrder({
    required String name,
    required String phone,
    required String address,
    required String city,
    String? area,
    String? email,
  }) async {
    if (cart.items.isEmpty) return 'Your bag is empty.';
    if (isSubmitting.value) return 'Your order is already being submitted.';

    isSubmitting.value = true;
    try {
      orderNumber.value =
          'SN-STATIC-${DateTime.now().millisecondsSinceEpoch % 100000}';
      StaticStoreData.addOrder(number: orderNumber.value, total: cart.total);
      cart.clear();
      return null;
    } finally {
      isSubmitting.value = false;
    }
  }
}
