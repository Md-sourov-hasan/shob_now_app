import 'package:get/get.dart';
import 'package:shob_now_app/core/constants/api_endpoints.dart';
import 'package:shob_now_app/core/services/api_client.dart';
import 'package:shob_now_app/features/cart/controllers/cart_controller.dart';

class CheckoutController extends GetxController {
  CheckoutController(this.cart);

  final CartController cart;
  final ApiClient _api = ApiClient();
  final RxBool isSubmitting = false.obs;
  final RxString selectedPayment = 'CALL_CONFIRMATION'.obs;
  final RxString orderNumber = ''.obs;

  Future<String?> placeOrder({required String name, required String phone, required String address, required String city, String? area, String? email}) async {
    if (cart.items.isEmpty) return 'Your bag is empty.';
    isSubmitting.value = true;
    try {
      final result = await _api.post(ApiEndpoints.orders, {
        'items': cart.items.values.map((line) => {'productId': line.product.id, 'quantity': line.quantity}).toList(),
        'recipientName': name,
        'recipientPhone': phone,
        if (email != null && email.trim().isNotEmpty) 'recipientEmail': email.trim(),
        'addressLine': address,
        'city': city,
        if (area != null && area.trim().isNotEmpty) 'area': area.trim(),
        'paymentMethod': selectedPayment.value,
      });
      final data = result is Map ? result['data'] : null;
      orderNumber.value = data is Map ? '${data['orderNumber'] ?? data['id'] ?? ''}' : '';
      cart.clear();
      return null;
    } catch (error) {
      return error.toString().replaceFirst('Exception: ', '');
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    _api.close();
    super.onClose();
  }
}
