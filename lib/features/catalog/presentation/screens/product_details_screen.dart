import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:get/get.dart';
import 'package:shob_now_app/core/common/widgets/storefront_widgets.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/core/utils/sizer.dart';
import 'package:shob_now_app/features/cart/controllers/cart_controller.dart';
import 'package:shob_now_app/features/catalog/controllers/storefront_controller.dart';
import 'package:shob_now_app/features/catalog/models/store_product.dart';
import 'package:shob_now_app/features/wishlist/controllers/wishlist_controller.dart';
import 'package:shob_now_app/features/authentication/controllers/auth_controller.dart';
import 'package:shob_now_app/routes/app_routes.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({required this.slug, super.key});

  final String slug;

  @override
  Widget build(BuildContext context) {
    final store = Get.find<StorefrontController>();
    final product = store.productBySlug(slug);
    if (product != null) {
      return _buildProductDetails(
        context,
        store,
        product,
        Get.find<WishlistController>(),
        Get.find<CartController>(),
      );
    }

    return Obx(() {
      final loadedProduct = store.productBySlug(slug);
      if (loadedProduct != null) {
        return _buildProductDetails(
          context,
          store,
          loadedProduct,
          Get.find<WishlistController>(),
          Get.find<CartController>(),
        );
      }

      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const StorefrontHeader(showBack: true, title: 'Product details'),
              Expanded(
                child: Center(
                  child: store.isLoading.value
                      ? const CircularProgressIndicator(
                          color: AppColors.primary,
                        )
                      : Text(
                          'Product data is unavailable.',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 13.sp,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildProductDetails(
    BuildContext context,
    StorefrontController store,
    StoreProduct product,
    WishlistController wishlist,
    CartController cart,
  ) {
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
                    if (product.brand.isNotEmpty) ...[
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
                    ],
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
                    if (product.reviewCount > 0)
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
                        ],
                      ),
                    15.verticalSpace,
                    if (product.currentPrice > 0)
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
                                fontSize: 12.sp,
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
                    if (product.description.isNotEmpty) ...[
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
                    ],
                    if (store.products.length > 1) ...[
                      24.verticalSpace,
                      Text(
                        'More products',
                        style: TextStyle(
                          color: AppColors.ink,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      13.verticalSpace,
                    ],
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: store.products.length > 1 ? 350.h : 0,
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: 19.w),
                  scrollDirection: Axis.horizontal,
                  itemCount: store.products
                      .where((item) => item.id != product.id)
                      .length,
                  separatorBuilder: (_, __) => 11.horizontalSpace,
                  itemBuilder: (context, index) {
                    final recommendations = store.products
                        .where((item) => item.id != product.id)
                        .toList();
                    return ProductCard(product: recommendations[index]);
                  },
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
          child: SizedBox(
            height: 48.h,
            child: Row(
              children: [
                Expanded(
                  child: Obx(() {
                    final quantity = cart.items[product.id]?.quantity ?? 0;
                    if (quantity > 0) {
                      final canAddMore = product.stock == null
                          ? true
                          : quantity < product.stock!;
                      return Row(
                        children: [
                          _quantityButton(
                            icon: Icons.remove_rounded,
                            onPressed: () =>
                                cart.changeQuantity(product.id, -1),
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                '$quantity',
                                style: TextStyle(
                                  color: AppColors.ink,
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          _quantityButton(
                            icon: Icons.add_rounded,
                            onPressed: canAddMore
                                ? () => cart.add(product)
                                : null,
                          ),
                        ],
                      );
                    }

                    return OutlinedButton(
                      onPressed:
                          product.stock == null ||
                              product.stock! < 1 ||
                              product.currentPrice <= 0
                          ? null
                          : () {
                              cart.add(product);
                            },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.cartAction,
                        side: const BorderSide(color: AppColors.cartAction),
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
                    );
                  }),
                ),
                10.horizontalSpace,
                Expanded(
                  child: FilledButton(
                    onPressed:
                        product.stock == null ||
                            product.stock! < 1 ||
                            product.currentPrice <= 0
                        ? null
                        : () {
                            cart.add(product);
                            context.push(AppRoute.cartScreen);
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.cartAction,
                      foregroundColor: Colors.white,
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
      ),
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) => SizedBox(
    width: 34.h,
    height: 34.h,
    child: IconButton(
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        backgroundColor: onPressed == null
            ? AppColors.divider
            : AppColors.primaryLight,
        foregroundColor: onPressed == null
            ? AppColors.subtle
            : AppColors.cartAction,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
      ),
      icon: Icon(icon, size: 17.r),
    ),
  );
}
