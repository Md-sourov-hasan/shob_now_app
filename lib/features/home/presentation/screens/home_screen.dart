import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:get/get.dart';
import 'package:shob_now_app/core/common/widgets/storefront_widgets.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/core/utils/sizer.dart';
import 'package:shob_now_app/features/catalog/controllers/storefront_controller.dart';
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

  static const List<String> _banners = [
    'assets/images/banners/banner-skincare.jpg',
    'assets/images/banners/banner-makeup.jpg',
    'assets/images/banners/banner-puja.jpg',
    'assets/images/banners/banner-august-deals.jpg',
  ];

  @override
  void initState() {
    super.initState();
    _bannerTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_bannerController.hasClients) return;
      final next = (_activeBanner.value + 1) % _banners.length;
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
              SliverToBoxAdapter(child: _buildBannerCarousel()),
              SliverToBoxAdapter(child: _buildCategoryRow(store)),
              SliverToBoxAdapter(child: _buildDealSection(store)),
              SliverToBoxAdapter(child: _buildCollectionBanner(context)),
              SliverToBoxAdapter(child: _buildTopSelling(store)),
              SliverToBoxAdapter(child: _buildBrands()),
              SliverToBoxAdapter(child: _buildTrustStrip()),
              SliverToBoxAdapter(child: SizedBox(height: 28.h)),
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

  Widget _buildBannerCarousel() => Column(
    children: [
      SizedBox(
        height: 178.h,
        child: PageView.builder(
          controller: _bannerController,
          itemCount: _banners.length,
          onPageChanged: (index) => _activeBanner.value = index,
          itemBuilder: (context, index) => Padding(
            padding: EdgeInsets.only(left: 4.w, right: 7.w, top: 16.h),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(21.r),
              child: Image.asset(
                _banners[index],
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _fallbackBanner(),
              ),
            ),
          ),
        ),
      ),
      9.verticalSpace,
      Obx(
        () => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _banners.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: EdgeInsets.symmetric(horizontal: 3.w),
              width: _activeBanner.value == index ? 20.w : 6.w,
              height: 6.h,
              decoration: BoxDecoration(
                color: _activeBanner.value == index
                    ? AppColors.primary
                    : const Color(0xFFF2CEDD),
                borderRadius: BorderRadius.circular(6.r),
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _fallbackBanner() => Container(
    color: AppColors.primaryDeep,
    child: Center(
      child: Text(
        'A little more glow, every day',
        style: TextStyle(
          color: Colors.white,
          fontSize: 20.sp,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );

  Widget _buildCategoryRow(StorefrontController store) => Column(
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
                onTap: () => context.push(AppRoute.categoryPath(category.slug)),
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

  Widget _buildDealSection(StorefrontController store) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SectionHeading(
        title: "Today's deals ✨",
        titleColor: const Color(0xFF000000),
        action: 'View all',
        onTap: () => context.go(AppRoute.dealsScreen),
      ),
      Obx(() {
        final items = store.dealProducts.isEmpty
            ? store.products
            : store.dealProducts;
        return SizedBox(
          height: 322.h,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 19.w),
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => 11.horizontalSpace,
            itemBuilder: (context, index) => ProductCard(product: items[index]),
          ),
        );
      }),
    ],
  );

  Widget _buildCollectionBanner(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(20.w, 25.h, 20.w, 0),
    child: GestureDetector(
      onTap: () => context.go(AppRoute.categoriesScreen),
      child: Container(
        height: 164.h,
        padding: EdgeInsets.all(19.r),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF671B35), Color(0xFF381B2A)],
          ),
          borderRadius: BorderRadius.circular(22.r),
          image: const DecorationImage(
            image: AssetImage('assets/images/banners/banner-skincare.jpg'),
            fit: BoxFit.cover,
            opacity: .37,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                'THE EDIT',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9.sp,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            10.verticalSpace,
            Text(
              'Find your feel-good\nskincare ritual',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20.sp,
                height: 1.14,
                fontWeight: FontWeight.w800,
              ),
            ),
            10.verticalSpace,
            Row(
              children: [
                Text(
                  'Explore the collection',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                5.horizontalSpace,
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 15.r,
                  color: Colors.white,
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildTopSelling(StorefrontController store) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SectionHeading(
        title: 'Loved by shoppers',
        titleColor: const Color(0xFF000000),
        action: 'Shop all',
        onTap: () => context.go(AppRoute.dealsScreen),
      ),
      SizedBox(
        height: 322.h,
        child: Obx(
          () => ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 19.w),
            scrollDirection: Axis.horizontal,
            itemCount: store.products.length,
            separatorBuilder: (_, __) => 11.horizontalSpace,
            itemBuilder: (context, index) => ProductCard(
              product: store.products[(index + 1) % store.products.length],
            ),
          ),
        ),
      ),
    ],
  );

  Widget _buildTrustStrip() => Padding(
    padding: EdgeInsets.fromLTRB(20.w, 26.h, 20.w, 0),
    child: Container(
      padding: EdgeInsets.symmetric(vertical: 15.h, horizontal: 9.w),
      decoration: BoxDecoration(
        color: AppColors.primaryPale,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.primaryBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _trustItem(Icons.verified_user_outlined, 'Authentic\nproducts'),
          _trustItem(
            Icons.local_shipping_outlined,
            'Fast delivery\nin Bangladesh',
          ),
          _trustItem(Icons.replay_rounded, 'Easy\nreturns'),
        ],
      ),
    ),
  );

  Widget _buildBrands() {
    const brands = [
      ('Anua', 'assets/images/brands/top-brand-anua.png'),
      ('COSRX', 'assets/images/brands/top-brand-cosrx.png'),
      (
        'Beauty of Joseon',
        'assets/images/brands/top-brand-beauty-of-joseon.png',
      ),
      ('SKIN1004', 'assets/images/brands/top-brand-skin1004.png'),
      ('Medicube', 'assets/images/brands/top-brand-medicube.png'),
      ('Axis-Y', 'assets/images/brands/top-brand-axis-y.png'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(
          title: 'Curated brands',
          titleColor: const Color(0xFF000000),
          action: 'Shop all',
          onTap: () => context.push(AppRoute.searchScreen),
        ),
        SizedBox(
          height: 92.h,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 19.w),
            scrollDirection: Axis.horizontal,
            itemCount: brands.length,
            separatorBuilder: (_, __) => 10.horizontalSpace,
            itemBuilder: (context, index) => Container(
              width: 105.w,
              padding: EdgeInsets.all(9.r),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: Image.asset(
                      brands[index].$2,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.spa_outlined,
                        color: AppColors.primary,
                        size: 25.r,
                      ),
                    ),
                  ),
                  4.verticalSpace,
                  Text(
                    brands[index].$1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _trustItem(IconData icon, String label) => Column(
    children: [
      Icon(icon, color: AppColors.primary, size: 19.r),
      5.verticalSpace,
      Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.text,
          fontSize: 9.sp,
          height: 1.2,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );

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
