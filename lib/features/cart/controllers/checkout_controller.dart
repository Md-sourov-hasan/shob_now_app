import 'package:get/get.dart';
import 'package:shob_now_app/core/constants/api_endpoints.dart';
import 'package:shob_now_app/core/services/api_client.dart';
import 'package:shob_now_app/features/authentication/controllers/auth_controller.dart';
import 'package:shob_now_app/features/cart/controllers/cart_controller.dart';

class CheckoutController extends GetxController {
  CheckoutController(this.cart);

  final CartController cart;
  final ApiClient _api = ApiClient();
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
      final token = Get.find<AuthController>().accessToken.value;
      final result = await _api.post(
        ApiEndpoints.createOrder,
        {
          'items': cart.items.values
              .map(
                (line) => {
                  'productId': line.product.id,
                  'quantity': line.quantity,
                },
              )
              .toList(),
          'recipientName': name.trim(),
          'recipientPhone': phone.trim(),
          if (email != null && email.trim().isNotEmpty)
            'recipientEmail': email.trim(),
          'addressLine': address.trim(),
          'city': city.trim(),
          if (area != null && area.trim().isNotEmpty) 'area': area.trim(),
          'paymentMethod': selectedPayment.value,
        },
        token: token.isEmpty ? null : token,
        showApiErrors: false,
      );
      orderNumber.value = _readOrderNumber(result);
      cart.clear();
      return null;
    } catch (error) {
      return error.toString().replaceFirst('Exception: ', '');
    } finally {
      isSubmitting.value = false;
    }
  }

  String _readOrderNumber(dynamic result) {
    if (result is! Map) return '';
    final data = result['data'];
    if (data is Map) {
      final order = data['order'];
      if (order is Map) {
        return '${order['orderNumber'] ?? order['id'] ?? ''}';
      }
      return '${data['orderNumber'] ?? data['id'] ?? ''}';
    }
    return '${result['orderNumber'] ?? ''}';
  }

  @override
  void onClose() {
    _api.close();
    super.onClose();
  }
}
