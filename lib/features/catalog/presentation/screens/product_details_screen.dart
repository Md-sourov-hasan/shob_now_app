import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:get/get.dart';
import 'package:shob_now_app/core/common/widgets/storefront_widgets.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/core/utils/sizer.dart';
import 'package:shob_now_app/features/cart/controllers/cart_controller.dart';
import 'package:shob_now_app/features/catalog/controllers/storefront_controller.dart';
import 'package:shob_now_app/features/wishlist/controllers/wishlist_controller.dart';
import 'package:shob_now_app/features/authentication/controllers/auth_controller.dart';
import 'package:shob_now_app/routes/app_routes.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({required this.slug, super.key});

  final String slug;

  @override
  Widget build(BuildContext context) {
    final store = Get.find<StorefrontController>();
    final product = store.productBySlug(slug) ?? store.products.first;
    final wishlist = Get.find<WishlistController>();
    final cart = Get.find<CartController>();
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: StorefrontHeader(showBack: true, title: 'Product details'),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(18.w, 4.h, 18.w, 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22.r),
                  child: Stack(
                    children: [
                      StoreImage(
                        path: product.image,
                        height: 338,
                        fit: BoxFit.cover,
                      ),
                      Positioned(
                        right: 12.w,
                        top: 12.h,
                        child: Obx(
                          () => Material(
                            color: Colors.white.withValues(alpha: .94),
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () {
                                if (Get.find<AuthController>().isSignedIn) {
                                  wishlist.toggle(product);
                                } else {
                                  wishlist.setPendingFavorite(product);
                                  context.push(
                                    '${AppRoute.loginScreen}?returnTo=${Uri.encodeComponent(AppRoute.wishlistScreen)}',
                                  );
                                }
                              },
                              child: Padding(
                                padding: EdgeInsets.all(10.r),
                                child: Icon(
                                  wishlist.contains(product.id)
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  color: AppColors.primary,
                                  size: 22.r,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (product.hasDiscount)
                        Positioned(
                          left: 12.w,
                          top: 12.h,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 6.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Text(
                              'SAVE ${product.discountPercent}%',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 19.h, 20.w, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.brand.toUpperCase(),
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 10.sp,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    7.verticalSpace,
                    Text(
                      product.name,
                      style: TextStyle(
                        color: const Color(0xFF101A3D),
                        fontSize: 23.sp,
                        height: 1.18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    9.verticalSpace,
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 18.r,
                          color: AppColors.accent,
                        ),
                        4.horizontalSpace,
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: TextStyle(
                            color: AppColors.text,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        5.horizontalSpace,
                        Text(
                          '(${product.reviewCount} reviews)',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 11.sp,
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.verified_outlined,
                          color: AppColors.success,
                          size: 16.r,
                        ),
                        4.horizontalSpace,
                        Text(
                          'Authenticity checked',
                          style: TextStyle(
                            color: AppColors.success,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    15.verticalSpace,
                    Row(
                      children: [
                        Text(
                          money(product.currentPrice),
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (product.hasDiscount) ...[
                          10.horizontalSpace,
                          Text(
                            money(product.price),
                            style: TextStyle(
                              color: AppColors.subtle,
                              fontSize: 13.sp,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          8.horizontalSpace,
                          Text(
                            'You save ${money(product.price - product.currentPrice)}',
                            style: TextStyle(
                              color: AppColors.success,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                    17.verticalSpace,
                    Container(
                      padding: EdgeInsets.all(14.r),
                      decoration: BoxDecoration(
                        color: AppColors.primaryPale,
                        borderRadius: BorderRadius.circular(15.r),
                        border: Border.all(color: AppColors.primaryBorder),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.local_shipping_outlined,
                            size: 20.r,
                            color: AppColors.primary,
                          ),
                          10.horizontalSpace,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Delivery across Bangladesh',
                                  style: TextStyle(
                                    color: AppColors.text,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                3.verticalSpace,
                                Text(
                                  'Free delivery on orders over ৳2,500',
                                  style: TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 10.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    22.verticalSpace,
                    Text(
                      'About this product',
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    8.verticalSpace,
                    Text(
                      product.description,
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 12.sp,
                        height: 1.55,
                      ),
                    ),
                    21.verticalSpace,
                    Text(
                      'Why shop with ShobNow',
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    12.verticalSpace,
                    _benefit(
                      Icons.verified_outlined,
                      'Authenticity checked products',
                    ),
                    _benefit(Icons.lock_outline_rounded, 'Secure checkout'),
                    _benefit(
                      Icons.replay_rounded,
                      'Helpful after-sales support',
                    ),
                    24.verticalSpace,
                    Text(
                      'You may also like',
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    13.verticalSpace,
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 320.h,
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: 19.w),
                  scrollDirection: Axis.horizontal,
                  itemCount: store.products.length,
                  separatorBuilder: (_, __) => 11.horizontalSpace,
                  itemBuilder: (context, index) =>
                      ProductCard(product: store.products[index]),
                ),
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(height: 105.h)),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 12.h),
          decoration: BoxDecoration(
            color: AppColors.surface,
            boxShadow: [
              BoxShadow(
                color: AppColors.ink.withValues(alpha: .07),
                blurRadius: 15,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    cart.add(product);
                    Get.snackbar(
                      'Added to bag',
                      product.name,
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    minimumSize: Size(0, 48.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                  ),
                  child: Text(
                    'Add to bag',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              10.horizontalSpace,
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    cart.add(product);
                    context.push(AppRoute.cartScreen);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: Size(0, 48.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                  ),
                  child: Text(
                    'Buy now',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _benefit(IconData icon, String label) => Padding(
    padding: EdgeInsets.only(bottom: 9.h),
    child: Row(
      children: [
        Icon(icon, size: 17.r, color: AppColors.primary),
        9.horizontalSpace,
        Text(
          label,
          style: TextStyle(
            color: AppColors.text,
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}
