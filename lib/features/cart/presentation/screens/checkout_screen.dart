import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:get/get.dart';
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
      body: SafeArea(
        child: Column(
          children: [
            const StorefrontHeader(showBack: true, title: 'Checkout'),
            Expanded(
              child: Obx(() {
                if (cart.items.isEmpty) return _emptyCart(context);
                return Form(
                  key: _formKey,
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(19.w, 5.h, 19.w, 130.h),
                    children: [
                      _sectionTitle(
                        'Delivery details',
                        Icons.location_on_outlined,
                      ),
                      12.verticalSpace,
                      _field(_name, 'Full name', validator: _required),
                      _field(
                        _phone,
                        'Phone number',
                        keyboard: TextInputType.phone,
                        validator: _phoneValidator,
                      ),
                      _field(
                        _email,
                        'Email (optional)',
                        keyboard: TextInputType.emailAddress,
                        validator: _emailValidator,
                      ),
                      _field(
                        _address,
                        'Street address',
                        maxLines: 2,
                        validator: _required,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _field(_city, 'City', validator: _required),
                          ),
                          10.horizontalSpace,
                          Expanded(child: _field(_area, 'Area (optional)')),
                        ],
                      ),
                      14.verticalSpace,
                      _sectionTitle(
                        'Payment method',
                        Icons.account_balance_wallet_outlined,
                      ),
                      10.verticalSpace,
                      _paymentChoice(
                        'CALL_CONFIRMATION',
                        'Call to confirm',
                        'Pay after we confirm your order',
                        Icons.phone_in_talk_outlined,
                      ),
                      _paymentChoice(
                        'BKASH',
                        'bKash',
                        'Mobile financial service',
                        Icons.account_balance_wallet_outlined,
                      ),
                      _paymentChoice(
                        'NAGAD',
                        'Nagad',
                        'Mobile financial service',
                        Icons.account_balance_wallet_outlined,
                      ),
                      _paymentChoice(
                        'ROCKET',
                        'Rocket',
                        'Mobile financial service',
                        Icons.account_balance_wallet_outlined,
                      ),
                      18.verticalSpace,
                      Container(
                        padding: EdgeInsets.all(15.r),
                        decoration: BoxDecoration(
                          color: AppColors.primaryPale,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Column(
                          children: [
                            _priceRow('Items', money(cart.subtotal)),
                            9.verticalSpace,
                            _priceRow(
                              'Delivery',
                              cart.delivery == 0
                                  ? 'FREE'
                                  : money(cart.delivery),
                            ),
                            const Divider(
                              height: 22,
                              color: AppColors.primaryBorder,
                            ),
                            _priceRow('Total', money(cart.total), bold: true),
                          ],
                        ),
                      ),
                      16.verticalSpace,
                      Obx(
                        () => SizedBox(
                          height: 50.h,
                          child: FilledButton(
                            onPressed: _checkout.isSubmitting.value
                                ? null
                                : _submit,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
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
                                    'Place order · ${money(cart.total)}',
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
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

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
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Explore categories'),
          ),
        ],
      ),
    ),
  );

  Widget _sectionTitle(String text, IconData icon) => Row(
    children: [
      Icon(icon, color: AppColors.primary, size: 19.r),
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
        fillColor: Colors.white,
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
          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
    ),
  );

  Widget _paymentChoice(
    String value,
    String title,
    String subtitle,
    IconData icon,
  ) => Obx(() {
    final selected = _checkout.selectedPayment.value == value;
    return GestureDetector(
      onTap: () => _checkout.selectedPayment.value = value,
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryPale : Colors.white,
          borderRadius: BorderRadius.circular(13.r),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 20.r),
            10.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  3.verticalSpace,
                  Text(
                    subtitle,
                    style: TextStyle(color: AppColors.muted, fontSize: 9.sp),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? AppColors.primary : AppColors.subtle,
              size: 18.r,
            ),
          ],
        ),
      ),
    );
  });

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
          color: bold ? AppColors.primary : AppColors.text,
          fontSize: bold ? 15.sp : 11.sp,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}
