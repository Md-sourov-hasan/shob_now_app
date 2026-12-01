import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:get/get.dart';
import 'package:shob_now_app/core/common/widgets/storefront_widgets.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/core/utils/sizer.dart';
import 'package:shob_now_app/features/catalog/controllers/storefront_controller.dart';
import 'package:shob_now_app/routes/app_routes.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Get.find<StorefrontController>();
    return Scaffold(
      body: SafeArea(child: CustomScrollView(slivers: [
        const SliverToBoxAdapter(child: StorefrontHeader(title: 'Categories')),
        SliverToBoxAdapter(child: Padding(padding: EdgeInsets.fromLTRB(20.w, 2.h, 20.w, 17.h), child: const SearchBarButton())),
        SliverToBoxAdapter(child: _CategoryHero(onTap: () => context.go(AppRoute.dealsScreen))),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(19.w, 22.h, 19.w, 20.h),
          sliver: Obx(() => SliverGrid.builder(
            itemCount: store.categories.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12.h, crossAxisSpacing: 12.w, childAspectRatio: .92),
            itemBuilder: (context, index) {
              final category = store.categories[index];
              return GestureDetector(
                onTap: () {
                  final slug = category.slug.isEmpty ? category.id : category.slug;
                  if (slug.isNotEmpty) context.push(AppRoute.categoryPath(slug));
                },
                child: Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18.r), border: Border.all(color: AppColors.primaryBorder), boxShadow: [BoxShadow(color: AppColors.ink.withValues(alpha: .035), blurRadius: 12, offset: const Offset(0, 4))]),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: ClipRRect(borderRadius: BorderRadius.vertical(top: Radius.circular(17.r)), child: Container(color: _tone(index), width: double.infinity, padding: EdgeInsets.all(12.r), child: StoreImage(path: category.image, height: 125, fit: BoxFit.contain)))),
                    Padding(padding: EdgeInsets.fromLTRB(12.w, 10.h, 8.w, 12.h), child: Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(category.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.sp, color: AppColors.ink, fontWeight: FontWeight.w800)), 4.verticalSpace, Text('${category.productCount} products', style: TextStyle(fontSize: 10.sp, color: AppColors.muted))])),
                      Icon(Icons.arrow_forward_rounded, color: AppColors.primary, size: 18.r),
                    ])),
                  ]),
                ),
              );
            },
          )),
        ),
      ])),
    );
  }

  Color _tone(int index) {
    const tones = [Color(0xFFFFE6F0), Color(0xFFE7F4EE), Color(0xFFFFF1E5), Color(0xFFE8F1FC), Color(0xFFF3EAFE), Color(0xFFFFF4D8)];
    return tones[index % tones.length];
  }
}

class _CategoryHero extends StatelessWidget {
  const _CategoryHero({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 142.h,
          padding: EdgeInsets.all(17.r),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20.r), gradient: const LinearGradient(colors: [Color(0xFF5B1738), Color(0xFF9E174D)]), image: const DecorationImage(image: AssetImage('assets/images/categories/category-explorer-hero.png'), fit: BoxFit.cover, opacity: .42)),
          child: Align(alignment: Alignment.centerLeft, child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('A world of beauty', style: TextStyle(color: Colors.white, fontSize: 19.sp, fontWeight: FontWeight.w800)),
            5.verticalSpace,
            Text('Find your next everyday favourite.', style: TextStyle(color: Colors.white.withValues(alpha: .9), fontSize: 11.sp)),
            10.verticalSpace,
            Row(children: [Text('Explore offers', style: TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.w700)), Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 15.r)]),
          ])),
        ),
      ),
    );
  }
}
