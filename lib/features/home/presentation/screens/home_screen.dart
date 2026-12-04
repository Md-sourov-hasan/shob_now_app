import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:get/get.dart';
import 'package:shob_now_app/core/common/widgets/storefront_widgets.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/core/utils/sizer.dart';
import 'package:shob_now_app/features/catalog/controllers/storefront_controller.dart';
import 'package:shob_now_app/features/home/models/store_brand.dart';
import 'package:shob_now_app/routes/app_routes.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _bannerController = PageController(
    viewportFraction: .91,
  );
  final RxInt _activeBanner = 0.obs;
  Timer? _bannerTimer;

  @override
  void initState() {
    super.initState();
    _bannerTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      final banners = Get.find<StorefrontController>().banners;
      if (banners.length < 2 || !_bannerController.hasClients) return;
      final next = (_activeBanner.value % banners.length + 1) % banners.length;
      _bannerController.animateToPage(
        next,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    _activeBanner.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = Get.find<StorefrontController>();
    return Scaffold(
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: 74.h),
        child: FloatingActionButton(
          tooltip: 'AI Assistant',
          shape: const CircleBorder(),
          onPressed: () => context.push(AppRoute.assistantScreen),
          child: const Icon(Icons.auto_awesome_rounded),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: store.loadStorefront,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: StorefrontHeader()),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: SearchBarButton(),
                ),
              ),
              SliverToBoxAdapter(child: _buildGreeting()),
              SliverToBoxAdapter(child: _buildBannerCarousel(store)),
              SliverToBoxAdapter(child: _buildCategoryRow(store)),
              SliverToBoxAdapter(child: _buildDealSection(store)),
              SliverToBoxAdapter(child: _buildTopSelling(store)),
              SliverToBoxAdapter(child: _buildBrandRow(store)),
              SliverToBoxAdapter(child: SizedBox(height: 120.h)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGreeting() => Padding(
    padding: EdgeInsets.fromLTRB(20.w, 17.h, 20.w, 0),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Beauty, picked for you',
                style: TextStyle(
                  color: const Color(0xFF000000),
                  fontSize: 21.sp,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.5,
                ),
              ),
              4.verticalSpace,
              Text(
                'Your everyday glow starts here.',
                style: TextStyle(color: AppColors.muted, fontSize: 12.sp),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildBannerCarousel(StorefrontController store) => Obx(() {
    final banners = store.banners;
    if (banners.isEmpty) return const SizedBox.shrink();
    final activeIndex = _activeBanner.value % banners.length;

    return Column(
      children: [
        SizedBox(
          height: 188.h,
          child: PageView.builder(
            key: ValueKey(banners.length),
            controller: _bannerController,
            itemCount: banners.length,
            onPageChanged: (index) => _activeBanner.value = index,
            itemBuilder: (context, index) {
              final banner = banners[index];
              return Padding(
                padding: EdgeInsets.only(left: 4.w, right: 7.w, top: 16.h),
                child: GestureDetector(
                  onTap: () => _openBannerTarget(context, banner.targetUrl),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(21.r),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        StoreImage(
                          path: banner.image,
                          height: 172,
                          fit: BoxFit.cover,
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Color(0xCC160B10)],
                              stops: [.25, 1],
                            ),
                          ),
                        ),
                        if (banner.title.isNotEmpty ||
                            banner.subtitle.isNotEmpty)
                          Positioned(
                            left: 17.w,
                            right: 17.w,
                            bottom: 14.h,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (banner.title.isNotEmpty)
                                  Text(
                                    banner.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18.sp,
                                      height: 1.1,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                if (banner.subtitle.isNotEmpty) ...[
                                  5.verticalSpace,
                                  Text(
                                    banner.subtitle,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: .92,
                                      ),
                                      fontSize: 10.sp,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (banners.length > 1) ...[
          9.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              banners.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: EdgeInsets.symmetric(horizontal: 3.w),
                width: activeIndex == index ? 20.w : 6.w,
                height: 6.h,
                decoration: BoxDecoration(
                  color: activeIndex == index
                      ? AppColors.primary
                      : const Color(0xFFF2CEDD),
                  borderRadius: BorderRadius.circular(6.r),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  });

  void _openBannerTarget(BuildContext context, String targetUrl) {
    if (targetUrl.startsWith('/')) context.push(targetUrl);
  }

  Widget _buildCategoryRow(StorefrontController store) => Obx(() {
    if (store.categories.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(
          title: 'Shop by category',
          titleColor: const Color(0xFF000000),
          action: 'See all',
          onTap: () => context.go(AppRoute.categoriesScreen),
        ),
        SizedBox(
          height: 104.h,
          child: Obx(
            () => ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 19.w),
              scrollDirection: Axis.horizontal,
              itemCount: store.categories.length,
              separatorBuilder: (_, __) => 13.horizontalSpace,
              itemBuilder: (context, index) {
                final category = store.categories[index];
                return GestureDetector(
                  onTap: () =>
                      context.push(AppRoute.categoryPath(category.slug)),
                  child: SizedBox(
                    width: 67.w,
                    child: Column(
                      children: [
                        Container(
                          width: 62.w,
                          height: 62.w,
                          padding: EdgeInsets.all(7.r),
                          decoration: BoxDecoration(
                            color: _categoryTone(index),
                            shape: BoxShape.circle,
                          ),
                          child: ClipOval(
                            child: StoreImage(
                              path: category.image,
                              height: 50,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        7.verticalSpace,
                        Text(
                          category.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.text,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  });

  Widget _buildDealSection(StorefrontController store) => Obx(() {
    final items = store.dealProducts;
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(
          title: "Today's deals ✨",
          titleColor: const Color(0xFF000000),
          action: 'View all',
          onTap: () => context.go(AppRoute.dealsScreen),
        ),
        SizedBox(
          height: 350.h,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 19.w),
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => 11.horizontalSpace,
            itemBuilder: (context, index) => ProductCard(product: items[index]),
          ),
        ),
      ],
    );
  });

  Widget _buildBrandRow(StorefrontController store) => Obx(() {
    if (store.brands.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(
          title: 'Shop by brand',
          titleColor: const Color(0xFF000000),
          action: 'Shop all',
          onTap: () => context.push('/shop'),
        ),
        SizedBox(
          height: 132.h,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 19.w),
            scrollDirection: Axis.horizontal,
            itemCount: store.brands.length,
            separatorBuilder: (_, __) => 11.horizontalSpace,
            itemBuilder: (context, index) {
              final brand = store.brands[index];
              return _BrandCard(
                brand: brand,
                onTap: () => context.push(
                  '/shop?brand=${Uri.encodeQueryComponent(brand.name)}',
                ),
              );
            },
          ),
        ),
      ],
    );
  });

  Widget _buildTopSelling(StorefrontController store) => Obx(() {
    if (store.products.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(
          title: 'Best sellers',
          titleColor: const Color(0xFF000000),
          action: 'Shop all',
          onTap: () => context.go('/shop'),
        ),
        SizedBox(
          height: 350.h,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 19.w),
            scrollDirection: Axis.horizontal,
            itemCount: store.products.length,
            separatorBuilder: (_, __) => 11.horizontalSpace,
            itemBuilder: (context, index) =>
                ProductCard(product: store.products[index]),
          ),
        ),
      ],
    );
  });

  Color _categoryTone(int index) {
    const tones = [
      Color(0xFFFFE6F0),
      Color(0xFFFFF1E5),
      Color(0xFFF2E9FF),
      Color(0xFFE4F6EF),
      Color(0xFFE8F1FC),
      Color(0xFFFFF5D9),
    ];
    return tones[index % tones.length];
  }
}

class _BrandCard extends StatelessWidget {
  const _BrandCard({required this.brand, required this.onTap});

  final StoreBrand brand;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 112.w,
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17.r),
        child: Container(
          padding: EdgeInsets.fromLTRB(9.w, 11.h, 9.w, 8.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17.r),
            border: Border.all(color: AppColors.primaryBorder),
          ),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: brand.logo.isEmpty
                      ? Container(
                          width: double.infinity,
                          color: AppColors.primaryLight,
                          alignment: Alignment.center,
                          child: Text(
                            _brandInitials(brand.name),
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 19.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        )
                      : Image.network(
                          brand.logo,
                          width: double.infinity,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Container(
                            color: AppColors.primaryLight,
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.storefront_outlined,
                              color: AppColors.primary,
                              size: 25.r,
                            ),
                          ),
                        ),
                ),
              ),
              7.verticalSpace,
              Text(
                brand.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              2.verticalSpace,
              Text(
                '${brand.productCount} products',
                maxLines: 1,
                style: TextStyle(color: AppColors.muted, fontSize: 9.sp),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  String _brandInitials(String name) {
    final words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty);
    return words.take(2).map((word) => word[0].toUpperCase()).join();
  }
}
