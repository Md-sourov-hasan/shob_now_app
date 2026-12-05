import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:get/get.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/core/utils/sizer.dart';
import 'package:shob_now_app/features/cart/controllers/cart_controller.dart';
import 'package:shob_now_app/features/catalog/models/store_product.dart';
import 'package:shob_now_app/features/wishlist/controllers/wishlist_controller.dart';
import 'package:shob_now_app/features/authentication/controllers/auth_controller.dart';
import 'package:shob_now_app/routes/app_routes.dart';

class StorefrontHeader extends StatelessWidget {
  const StorefrontHeader({super.key, this.showBack = false, this.title});

  final bool showBack;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 12.h),
      child: Row(
        children: [
          if (showBack)
            _RoundIconButton(
              icon: Icons.arrow_back_rounded,
              onTap: () => context.pop(),
            )
          else
            Image.asset(
              'assets/images/brand/background-removed-cropped.png',
              width: 94.w,
              height: 42.h,
              fit: BoxFit.contain,
            ),
          if (title != null) ...[
            Expanded(
              child: Text(
                title!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ),
          ] else ...[
            const Spacer(),
            _RoundIconButton(
              icon: Icons.favorite_border_rounded,
              iconColor: Colors.black.withValues(alpha: 0.5),
              onTap: () => _openWishlist(context),
            ),
            8.horizontalSpace,
            Obx(
              () => _RoundIconButton(
                icon: Icons.shopping_bag_outlined,
                iconColor: Colors.black.withValues(alpha: 0.5),
                badge: cart.itemCount == 0 ? null : '${cart.itemCount}',
                onTap: () => context.push(AppRoute.cartScreen),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _openWishlist(BuildContext context) {
    if (Get.find<AuthController>().isSignedIn) {
      context.go(AppRoute.wishlistScreen);
    } else {
      context.push(
        '${AppRoute.loginScreen}?returnTo=${Uri.encodeComponent(AppRoute.wishlistScreen)}',
      );
    }
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.onTap,
    this.badge,
    this.iconColor = AppColors.ink,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? badge;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42.w,
          height: 42.w,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Icon(icon, size: 22.r, color: iconColor),
              if (badge != null)
                Positioned(
                  right: 0,
                  top: -1,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 5.w,
                      vertical: 2.h,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      badge!,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9.sp,
                        fontWeight: FontWeight.w800,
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
}

class SearchBarButton extends StatelessWidget {
  const SearchBarButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF7F3F6),
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        onTap: onTap ?? () => context.push(AppRoute.searchScreen),
        borderRadius: BorderRadius.circular(16.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 14.h),
          child: Row(
            children: [
              Icon(Icons.search_rounded, size: 22.r, color: AppColors.ink),
              10.horizontalSpace,
              Expanded(
                child: Text(
                  'Search beauty, skincare, jewelry…',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13.sp, color: AppColors.muted),
                ),
              ),
              Icon(Icons.tune_rounded, size: 19.r, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({
    required this.title,
    super.key,
    this.action,
    this.onTap,
    this.titleColor = AppColors.ink,
  });

  final String title;
  final String? action;
  final VoidCallback? onTap;
  final Color titleColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 25.h, 20.w, 13.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 19.sp,
                fontWeight: FontWeight.w800,
                color: titleColor,
              ),
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onTap,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: EdgeInsets.zero,
              ),
              child: Row(
                children: [
                  Text(
                    action!,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.sp,
                    ),
                  ),
                  Icon(CupertinoIcons.arrow_right, size: 17.r),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard({
    required this.product,
    super.key,
    this.width = 168,
    this.compact = false,
  });

  final StoreProduct product;
  final double width;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final wishlist = Get.find<WishlistController>();
    final cart = Get.find<CartController>();
    return GestureDetector(
      onTap: () => context.push(
        AppRoute.productPath(product.slug.isEmpty ? product.id : product.slug),
      ),
      child: Container(
        width: width.w,
        padding: EdgeInsets.all(9.r),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(19.r),
          border: Border.all(
            color: AppColors.primaryBorder.withValues(alpha: .72),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withValues(alpha: .045),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14.r),
                  child: StoreImage(
                    path: product.image,
                    height: compact ? 125 : 145,
                    fit: BoxFit.cover,
                  ),
                ),
                if (product.hasDiscount)
                  Positioned(
                    left: 7.w,
                    top: 7.h,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF9F7CF0),
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      child: Text(
                        '-${product.discountPercent}%',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  right: 6.w,
                  top: 6.h,
                  child: Obx(() {
                    final saved = wishlist.contains(product.id);
                    return Material(
                      color: Colors.white.withValues(alpha: .92),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () =>
                            _toggleFavorite(context, wishlist, product),
                        child: Padding(
                          padding: EdgeInsets.all(7.r),
                          child: Icon(
                            saved
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: saved
                                ? const Color(0xFFE72C7E)
                                : Colors.black.withValues(alpha: 0.5),
                            size: 17.r,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
            9.verticalSpace,
            SizedBox(
              height: 12.h,
              child: product.brand.isEmpty
                  ? null
                  : Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        product.brand.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.muted,
                          letterSpacing: .7,
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
            ),
            4.verticalSpace,
            SizedBox(
              height: 18.h,
              child: Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 12.sp,
                  height: 1.22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            6.verticalSpace,
            SizedBox(
              height: 16.h,
              child: product.reviewCount <= 0
                  ? null
                  : Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 14.r,
                          color: AppColors.accent,
                        ),
                        3.horizontalSpace,
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          ' (${product.reviewCount})',
                          style: TextStyle(
                            fontSize: 9.sp,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
            ),
            8.verticalSpace,
            SizedBox(
              height: 20.h,
              child: product.currentPrice <= 0
                  ? null
                  : Row(
                      children: [
                        Expanded(
                          child: Text(
                            money(product.currentPrice),
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        if (product.hasDiscount)
                          Text(
                            money(product.price),
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: AppColors.subtle,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                      ],
                    ),
            ),
            SizedBox(
              height: 16.h,
              child: product.stock == null
                  ? null
                  : Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        product.stock! > 0 ? 'In stock' : 'Out of stock',
                        style: TextStyle(
                          color: product.stock! > 0
                              ? const Color(0xFF00BC7D)
                              : const Color(0xFFF97316),
                          fontSize: 9.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
            ),
            8.verticalSpace,
            SizedBox(
              width: double.infinity,
              height: 34.h,
              child: Obx(() {
                final quantity = cart.items[product.id]?.quantity ?? 0;
                if (quantity > 0) {
                  final canAddMore = product.stock == null
                      ? true
                      : quantity < product.stock!;
                  return Row(
                    children: [
                      _cartQuantityButton(
                        icon: Icons.remove_rounded,
                        onPressed: () => cart.changeQuantity(product.id, -1),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            '$quantity',
                            style: TextStyle(
                              color: AppColors.ink,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      _cartQuantityButton(
                        icon: Icons.add_rounded,
                        onPressed: canAddMore ? () => cart.add(product) : null,
                      ),
                    ],
                  );
                }

                return FilledButton.icon(
                  onPressed:
                      product.stock == null ||
                          product.stock! < 1 ||
                          product.currentPrice <= 0
                      ? null
                      : () {
                          cart.add(product);
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.cartAction,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11.r),
                    ),
                    padding: EdgeInsets.zero,
                  ),
                  icon: Icon(Icons.shopping_bag_outlined, size: 15.r),
                  label: Text(
                    'Add to cart',
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w700,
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

  Widget _cartQuantityButton({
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

  void _toggleFavorite(
    BuildContext context,
    WishlistController wishlist,
    StoreProduct product,
  ) {
    if (Get.find<AuthController>().isSignedIn) {
      wishlist.toggle(product);
    } else {
      wishlist.setPendingFavorite(product);
      context.push(
        '${AppRoute.loginScreen}?returnTo=${Uri.encodeComponent(AppRoute.wishlistScreen)}',
      );
    }
  }
}

class StoreImage extends StatelessWidget {
  const StoreImage({
    required this.path,
    required this.height,
    super.key,
    this.fit = BoxFit.cover,
  });

  final String path;
  final double height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final child = path.startsWith('http')
        ? Image.network(
            path,
            height: height.h,
            width: double.infinity,
            fit: fit,
            errorBuilder: (_, __, ___) => _fallback(),
          )
        : Image.asset(
            path,
            height: height.h,
            width: double.infinity,
            fit: fit,
            errorBuilder: (_, __, ___) => _fallback(),
          );
    return SizedBox(height: height.h, width: double.infinity, child: child);
  }

  Widget _fallback() => Container(
    height: height.h,
    color: AppColors.primaryLight,
    child: Icon(
      Icons.spa_outlined,
      color: AppColors.primary.withValues(alpha: .65),
      size: 32.r,
    ),
  );
}

class FloatingCartButton extends StatelessWidget {
  const FloatingCartButton({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();

    return AnimatedBuilder(
      animation: AppRoute.router.routeInformationProvider,
      builder: (context, _) {
        final path = AppRoute.router.routeInformationProvider.value.uri.path;
        return Obx(() {
          final itemCount = cart.itemCount;
          if (itemCount == 0 ||
              path == AppRoute.cartScreen ||
              path == AppRoute.checkoutScreen) {
            return const SizedBox.shrink();
          }

          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18.r),
              boxShadow: [
                BoxShadow(
                  color: AppColors.ink.withValues(alpha: .18),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Material(
              color: AppColors.cartAction,
              borderRadius: BorderRadius.circular(18.r),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => AppRoute.router.push(AppRoute.cartScreen),
                borderRadius: BorderRadius.circular(18.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 13.w,
                    vertical: 9.h,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 38.r,
                            height: 38.r,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.shopping_bag_outlined,
                              color: AppColors.cartAction,
                              size: 21.r,
                            ),
                          ),
                          Positioned(
                            right: -4.w,
                            top: -5.h,
                            child: Container(
                              constraints: BoxConstraints(minWidth: 18.r),
                              height: 18.r,
                              padding: EdgeInsets.symmetric(horizontal: 4.w),
                              decoration: BoxDecoration(
                                color: AppColors.ink,
                                borderRadius: BorderRadius.circular(10.r),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.5,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '$itemCount',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9.sp,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      9.horizontalSpace,
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$itemCount ${itemCount == 1 ? 'item' : 'items'} in bag',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          2.verticalSpace,
                          Text(
                            'View bag',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: .85),
                              fontSize: 9.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        });
      },
    );
  }
}

String money(num value) => '৳${value.round().toString()}';
