import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:get/get.dart';
import 'package:shob_now_app/core/common/widgets/app_snackbar.dart';
import 'package:shob_now_app/core/common/widgets/storefront_widgets.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/core/utils/sizer.dart';
import 'package:shob_now_app/features/cart/controllers/cart_controller.dart';
import 'package:shob_now_app/features/cart/controllers/checkout_controller.dart';
import 'package:shob_now_app/routes/app_routes.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _email = TextEditingController();
  final _area = TextEditingController();
  late final CheckoutController _checkout;

  @override
  void initState() {
    super.initState();
    _checkout = Get.put(CheckoutController(Get.find<CartController>()));
  }

  @override
  void dispose() {
    for (final field in [_name, _phone, _address, _city, _email, _area]) {
      field.dispose();
    }
    Get.delete<CheckoutController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const StorefrontHeader(showBack: true, title: 'Checkout'),
            _checkoutSteps(),
            Expanded(
              child: Obx(() {
                if (cart.items.isEmpty) return _emptyCart(context);
                return Form(
                  key: _formKey,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: ListView(
                    padding: EdgeInsets.fromLTRB(19.w, 12.h, 19.w, 28.h),
                    children: [
                      _deliveryCard(),
                      14.verticalSpace,
                      _cashOnDeliveryCard(),
                      18.verticalSpace,
                      _orderSummaryCard(cart),
                      16.verticalSpace,
                      Obx(
                        () => SizedBox(
                          height: 50.h,
                          child: FilledButton(
                            onPressed: _checkout.isSubmitting.value
                                ? null
                                : _submit,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.cartAction,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                            ),
                            child: _checkout.isSubmitting.value
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    'Place order - ${money(cart.total)}',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      10.verticalSpace,
                      Text(
                        'Your order will be reserved securely. Payment details are confirmed by our team.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 9.sp,
                          height: 1.3,
                        ),
                      ),
                    ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _checkoutSteps() => Padding(
    padding: EdgeInsets.fromLTRB(22.w, 2.h, 22.w, 10.h),
    child: Row(
      children: [
        _step('1', 'Bag', complete: true),
        Expanded(child: Container(height: 1, color: AppColors.cartAction.withValues(alpha: .35))),
        _step('2', 'Delivery', active: true),
        Expanded(child: Container(height: 1, color: AppColors.divider)),
        _step('3', 'Confirm'),
      ],
    ),
  );

  Widget _step(String number, String label, {bool active = false, bool complete = false}) =>
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 25.r,
            height: 25.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active || complete ? AppColors.cartAction : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: active || complete ? AppColors.cartAction : AppColors.divider,
              ),
            ),
            child: complete
                ? Icon(Icons.check_rounded, size: 15.r, color: Colors.white)
                : Text(number, style: TextStyle(color: active ? Colors.white : AppColors.muted, fontSize: 10.sp, fontWeight: FontWeight.w800)),
          ),
          6.horizontalSpace,
          Text(label, style: TextStyle(color: active ? AppColors.ink : AppColors.muted, fontSize: 10.sp, fontWeight: active ? FontWeight.w800 : FontWeight.w600)),
          8.horizontalSpace,
        ],
      );

  Widget _panel({required Widget child}) => Container(
    padding: EdgeInsets.all(16.r),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18.r),
      border: Border.all(color: AppColors.primaryBorder),
      boxShadow: [BoxShadow(color: AppColors.ink.withValues(alpha: .025), blurRadius: 16, offset: const Offset(0, 5))],
    ),
    child: child,
  );

  Widget _deliveryCard() => _panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Delivery details', Icons.location_on_outlined),
        5.verticalSpace,
        Text('Where should we deliver your order?', style: TextStyle(color: AppColors.muted, fontSize: 10.sp)),
        16.verticalSpace,
        _field(_name, 'Full name', validator: _required),
        _field(_phone, 'Phone number', keyboard: TextInputType.phone, validator: _phoneValidator),
        _field(_email, 'Email address (optional)', keyboard: TextInputType.emailAddress, validator: _emailValidator),
        _field(_address, 'Street address', maxLines: 2, validator: _required),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _field(_city, 'City', validator: _required)),
            10.horizontalSpace,
            Expanded(child: _field(_area, 'Area (optional)')),
          ],
        ),
      ],
    ),
  );

  Widget _cashOnDeliveryCard() => _panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Payment method', Icons.account_balance_wallet_outlined),
        5.verticalSpace,
        Text('One simple, secure way to pay.', style: TextStyle(color: AppColors.muted, fontSize: 10.sp)),
        14.verticalSpace,
        Container(
          padding: EdgeInsets.all(13.r),
          decoration: BoxDecoration(
            color: AppColors.cartAction.withValues(alpha: .055),
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.cartAction.withValues(alpha: .28)),
          ),
          child: Row(
            children: [
              Container(
                width: 42.r,
                height: 42.r,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12.r)),
                child: Icon(Icons.payments_outlined, color: AppColors.cartAction, size: 23.r),
              ),
              11.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cash on delivery', style: TextStyle(color: AppColors.ink, fontSize: 12.sp, fontWeight: FontWeight.w800)),
                    4.verticalSpace,
                    Text('Pay in cash when your order arrives', style: TextStyle(color: AppColors.muted, fontSize: 9.sp)),
                  ],
                ),
              ),
              Icon(Icons.check_circle_rounded, color: AppColors.cartAction, size: 21.r),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _orderSummaryCard(CartController cart) => _panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _sectionTitle('Order summary', Icons.shopping_bag_outlined),
            const Spacer(),
            Text('${cart.itemCount} ${cart.itemCount == 1 ? 'item' : 'items'}', style: TextStyle(color: AppColors.muted, fontSize: 10.sp)),
          ],
        ),
        14.verticalSpace,
        ...cart.items.values.map((line) => Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: Row(
            children: [
              Container(
                width: 34.r,
                height: 34.r,
                decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(10.r)),
                child: Icon(Icons.spa_outlined, size: 17.r, color: AppColors.cartAction),
              ),
              9.horizontalSpace,
              Expanded(
                child: Text('${line.product.name}  × ${line.quantity}', maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.text, fontSize: 10.sp, fontWeight: FontWeight.w600)),
              ),
              8.horizontalSpace,
              Text(money(line.total), style: TextStyle(color: AppColors.ink, fontSize: 10.sp, fontWeight: FontWeight.w700)),
            ],
          ),
        )),
        const Divider(height: 1, color: AppColors.divider),
        12.verticalSpace,
        _priceRow('Subtotal', money(cart.subtotal)),
        9.verticalSpace,
        _priceRow('Delivery', cart.delivery == 0 ? 'FREE' : money(cart.delivery)),
        const Divider(height: 22, color: AppColors.divider),
        _priceRow('Total to pay', money(cart.total), bold: true),
      ],
    ),
  );

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final error = await _checkout.placeOrder(
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      address: _address.text.trim(),
      city: _city.text.trim(),
      area: _area.text.trim(),
      email: _email.text.trim(),
    );
    if (!mounted) return;
    if (error != null) {
      AppSnackbar.showApiError(error, title: 'Could not place order');
      return;
    }
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.check_circle_rounded,
          color: AppColors.success,
          size: 46,
        ),
        title: const Text('Order placed'),
        content: Text(
          _checkout.orderNumber.value.isEmpty
              ? 'Thank you. Our team will contact you shortly.'
              : 'Order ${_checkout.orderNumber.value} is confirmed. Our team will contact you shortly.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              if (mounted) this.context.go(AppRoute.homeScreen);
            },
            child: const Text('Continue shopping'),
          ),
        ],
      ),
    );
  }

  String? _required(String? value) => value == null || value.trim().length < 2
      ? 'This field is required'
      : null;

  String? _phoneValidator(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    return digits.length >= 7 && digits.length <= 15
        ? null
        : 'Enter a valid phone number';
  }

  String? _emailValidator(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return null;
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)
        ? null
        : 'Enter a valid email address';
  }

  Widget _emptyCart(BuildContext context) => Center(
    child: Padding(
      padding: EdgeInsets.all(26.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            size: 48.r,
            color: AppColors.primary,
          ),
          14.verticalSpace,
          Text(
            'Your bag is empty',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 17.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          8.verticalSpace,
          Text(
            'Add products to your bag before checking out.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 12.sp),
          ),
          16.verticalSpace,
          FilledButton(
            onPressed: () => context.go(AppRoute.categoriesScreen),
            style: FilledButton.styleFrom(backgroundColor: AppColors.cartAction),
            child: const Text('Explore categories'),
          ),
        ],
      ),
    ),
  );

  Widget _sectionTitle(String text, IconData icon) => Row(
    children: [
      Container(
        width: 31.r,
        height: 31.r,
        decoration: BoxDecoration(
          color: AppColors.cartAction.withValues(alpha: .09),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Icon(icon, color: AppColors.cartAction, size: 17.r),
      ),
      8.horizontalSpace,
      Text(
        text,
        style: TextStyle(
          color: AppColors.ink,
          fontSize: 15.sp,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboard,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) => Padding(
    padding: EdgeInsets.only(bottom: 10.h),
    child: TextFormField(
      controller: controller,
      keyboardType: keyboard,
      maxLines: maxLines,
      validator: validator,
      style: TextStyle(fontSize: 12.sp, color: AppColors.text),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AppColors.muted, fontSize: 11.sp),
        filled: true,
        fillColor: AppColors.background,
        contentPadding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 13.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.cartAction, width: 1.4),
        ),
      ),
    ),
  );

  Widget _priceRow(String title, String amount, {bool bold = false}) => Row(
    children: [
      Text(
        title,
        style: TextStyle(
          color: bold ? AppColors.ink : AppColors.muted,
          fontSize: bold ? 13.sp : 11.sp,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
        ),
      ),
      const Spacer(),
      Text(
        amount,
        style: TextStyle(
          color: bold ? AppColors.cartAction : AppColors.text,
          fontSize: bold ? 15.sp : 11.sp,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}
