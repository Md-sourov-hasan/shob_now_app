import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shob_now_app/core/common/widgets/storefront_widgets.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/core/utils/sizer.dart';
import 'package:shob_now_app/features/catalog/controllers/storefront_controller.dart';
import 'package:shob_now_app/features/catalog/models/store_product.dart';

class ProductListingScreen extends StatelessWidget {
  const ProductListingScreen({super.key, this.categorySlug, this.brandName});

  final String? categorySlug;
  final String? brandName;

  @override
  Widget build(BuildContext context) {
    final store = Get.find<StorefrontController>();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            StorefrontHeader(showBack: true, title: _title(store)),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
              child: const SearchBarButton(),
            ),
            Expanded(
              child: Obx(() {
                final filtered = store.products
                    .where((product) => _matches(product, store.categories))
                    .toList();
                if (filtered.isEmpty)
                  return Center(
                    child: Text(
                      'No products found in this category yet.',
                      style: TextStyle(color: AppColors.muted, fontSize: 13.sp),
                    ),
                  );
                return GridView.builder(
                  padding: EdgeInsets.fromLTRB(19.w, 4.h, 19.w, 130.h),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 11.w,
                    mainAxisSpacing: 12.h,
                    childAspectRatio: .51,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) =>
                      ProductCard(product: filtered[index], width: 166),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  String _title(StorefrontController store) {
    if (brandName?.isNotEmpty == true) return brandName!;
    if (categorySlug == null) return 'Shop all';
    final category = store.categories.firstWhereOrNull(
      (item) => item.slug == categorySlug,
    );
    return category?.name ?? 'Shop';
  }

  bool _matches(StoreProduct product, List<StoreCategory> categories) {
    if (brandName?.isNotEmpty == true &&
        !product.brand.toLowerCase().contains(brandName!.toLowerCase())) {
      return false;
    }
    if (categorySlug == null || categorySlug!.isEmpty) return true;
    final category = categories.firstWhereOrNull(
      (item) => item.slug == categorySlug,
    );
    final searchTerm =
        category?.name.toLowerCase().split(' ').first ??
        categorySlug!.replaceAll('-', ' ').toLowerCase().split(' ').first;
    return product.category.toLowerCase().contains(searchTerm) ||
        product.slug.toLowerCase().contains(searchTerm);
  }
}
