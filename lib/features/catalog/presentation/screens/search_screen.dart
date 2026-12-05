import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shob_now_app/core/common/widgets/storefront_widgets.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/core/utils/sizer.dart';
import 'package:shob_now_app/features/catalog/controllers/storefront_controller.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _query = TextEditingController();

  @override
  void dispose() {
    Get.find<StorefrontController>().searchQuery.value = '';
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = Get.find<StorefrontController>();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const StorefrontHeader(showBack: true, title: 'Search'),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 18.h),
              child: TextField(
                controller: _query,
                autofocus: true,
                onChanged: (value) => store.searchQuery.value = value,
                decoration: InputDecoration(
                  hintText: 'Search beauty, skincare, jewelry…',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.primary,
                  ),
                  suffixIcon: IconButton(
                    onPressed: () {
                      _query.clear();
                      store.searchQuery.value = '';
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
                  filled: true,
                  fillColor: AppColors.surfaceAlt,
                  contentPadding: EdgeInsets.symmetric(vertical: 15.h),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16.r),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16.r),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Obx(() {
                final query = store.searchQuery.value.trim();
                final results = store.visibleProducts;
                if (query.isEmpty) {
                  return Center(
                    child: Text(
                      'Search products by name, brand, or category.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted, fontSize: 12.sp),
                    ),
                  );
                }
                if (results.isEmpty)
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 42.r,
                          color: AppColors.primaryBorder,
                        ),
                        10.verticalSpace,
                        Text(
                          'No results for “$query”',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                return GridView.builder(
                  padding: EdgeInsets.fromLTRB(19.w, 0, 19.w, 130.h),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 11.w,
                    mainAxisSpacing: 12.h,
                    childAspectRatio: .51,
                  ),
                  itemCount: results.length,
                  itemBuilder: (context, index) =>
                      ProductCard(product: results[index], width: 166),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
