import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:get/get.dart';
import 'package:shob_now_app/core/common/widgets/storefront_widgets.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/core/utils/sizer.dart';
import 'package:shob_now_app/features/cart/controllers/cart_controller.dart';
import 'package:shob_now_app/features/catalog/controllers/storefront_controller.dart';
import 'package:shob_now_app/routes/app_routes.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();
    final store = Get.find<StorefrontController>();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const StorefrontHeader(showBack: true, title: 'Shopping bag'),
            Expanded(
              child: Obx(() {
                if (cart.items.isEmpty) return _emptyBag(context);
                return ListView(
                  padding: EdgeInsets.fromLTRB(19.w, 6.h, 19.w, 130.h),
                  children: [
                    _deliveryProgress(cart),
                    16.verticalSpace,
                    ...cart.items.values.map(
                      (line) => _cartLine(context, cart, line),
                    ),
                    8.verticalSpace,
                    _orderSummary(cart),
                    16.verticalSpace,
                    SizedBox(
                      height: 48.h,
                      child: FilledButton(
                        onPressed: () => context.push(AppRoute.checkoutScreen),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.cartAction,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Continue to checkout',
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            8.horizontalSpace,
                            const Icon(Icons.arrow_forward_rounded, size: 18),
                          ],
                        ),
                      ),
                    ),
                    12.verticalSpace,
                    Center(
                      child: Text(
                        'Secure checkout · Easy returns',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 10.sp,
                        ),
                      ),
                    ),
                    if (store.products.isNotEmpty) ...[
                      SectionHeading(
                        title: 'You might also like',
                        action: 'See deals',
                        onTap: () => context.go(AppRoute.dealsScreen),
                      ),
                      SizedBox(
                        height: 350.h,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: store.products.length,
                          separatorBuilder: (_, __) => 10.horizontalSpace,
                          itemBuilder: (context, index) =>
                              ProductCard(product: store.products[index]),
                        ),
                      ),
                    ],
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyBag(BuildContext context) => Center(
    child: Padding(
      padding: EdgeInsets.all(26.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 82.w,
            height: 82.w,
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.shopping_bag_outlined,
              size: 38.r,
              color: AppColors.primary,
            ),
          ),
          18.verticalSpace,
          Text(
            'Your bag is waiting',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          7.verticalSpace,
          Text(
            'Add a few products and they’ll show up here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 12.sp),
          ),
          18.verticalSpace,
          FilledButton(
            onPressed: () => context.go(AppRoute.categoriesScreen),
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Explore categories'),
          ),
        ],
      ),
    ),
  );

  Widget _deliveryProgress(CartController cart) => Container(
    padding: EdgeInsets.all(14.r),
    decoration: BoxDecoration(
      color: AppColors.cartAction.withValues(alpha: .07),
      borderRadius: BorderRadius.circular(15.r),
      border: Border.all(color: AppColors.cartAction.withValues(alpha: .2)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          cart.subtotal >= 2500
              ? 'You unlocked free delivery!'
              : 'You’re close to free delivery',
          style: TextStyle(
            color: AppColors.ink,
            fontSize: 11.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        9.verticalSpace,
        ClipRRect(
          borderRadius: BorderRadius.circular(10.r),
          child: LinearProgressIndicator(
            value: cart.freeDeliveryProgress,
            minHeight: 7.h,
            color: AppColors.cartAction,
            backgroundColor: AppColors.cartAction.withValues(alpha: .16),
          ),
        ),
        6.verticalSpace,
        Text(
          cart.subtotal >= 2500
              ? 'Your order ships free'
              : 'Add ${money(2500 - cart.subtotal)} for free delivery',
          style: TextStyle(color: AppColors.muted, fontSize: 9.sp),
        ),
      ],
    ),
  );

  Widget _cartLine(BuildContext context, CartController cart, CartLine line) =>
      Container(
        margin: EdgeInsets.only(bottom: 11.h),
        padding: EdgeInsets.all(10.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17.r),
          border: Border.all(color: AppColors.primaryBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: SizedBox(
                width: 82.w,
                height: 89.h,
                child: StoreImage(
                  path: line.product.image,
                  height: 89,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            11.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (line.product.brand.isNotEmpty) ...[
                    Text(
                      line.product.brand,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 9.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    4.verticalSpace,
                  ],
                  Text(
                    line.product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: 11.sp,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  8.verticalSpace,
                  Row(
                    children: [
                      Text(
                        money(line.product.currentPrice),
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      _qtyButton(
                        Icons.remove_rounded,
                        () => cart.changeQuantity(line.product.id, -1),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10.w),
                        child: Text(
                          '${line.quantity}',
                          style: TextStyle(
                            color: AppColors.ink,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      _qtyButton(
                        Icons.add_rounded,
                        line.quantity >= (line.product.stock ?? 0)
                            ? null
                            : () => cart.changeQuantity(line.product.id, 1),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => cart.remove(line.product.id),
              visualDensity: VisualDensity.compact,
              icon: Icon(
                Icons.delete_outline_rounded,
                color: AppColors.muted,
                size: 18.r,
              ),
            ),
          ],
        ),
      );

  Widget _qtyButton(IconData icon, VoidCallback? onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8.r),
    child: Container(
      width: 26.w,
      height: 26.w,
      decoration: BoxDecoration(
        color: onTap == null ? AppColors.divider : AppColors.primaryLight,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Icon(
        icon,
        color: onTap == null ? AppColors.subtle : AppColors.primary,
        size: 15.r,
      ),
    ),
  );

  Widget _orderSummary(CartController cart) => Container(
    padding: EdgeInsets.all(15.r),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17.r),
      border: Border.all(color: AppColors.primaryBorder),
    ),
    child: Column(
      children: [
        _summaryRow('Subtotal', money(cart.subtotal)),
        10.verticalSpace,
        _summaryRow(
          'Delivery',
          cart.delivery == 0 ? 'FREE' : money(cart.delivery),
          color: cart.delivery == 0 ? AppColors.success : null,
        ),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          child: const Divider(height: 1, color: AppColors.divider),
        ),
        _summaryRow('Total', money(cart.total), bold: true),
      ],
    ),
  );

  Widget _summaryRow(
    String title,
    String amount, {
    Color? color,
    bool bold = false,
  }) => Row(
    children: [
      Text(
        title,
        style: TextStyle(
          color: AppColors.muted,
          fontSize: 11.sp,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
        ),
      ),
      const Spacer(),
      Text(
        amount,
        style: TextStyle(
          color: color ?? AppColors.ink,
          fontSize: bold ? 15.sp : 11.sp,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}
