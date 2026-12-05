import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shob_now_app/core/common/widgets/storefront_widgets.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/core/utils/sizer.dart';
import 'package:shob_now_app/features/catalog/controllers/storefront_controller.dart';

class DealsScreen extends StatelessWidget {
  const DealsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Get.find<StorefrontController>();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const StorefrontHeader(title: 'Deals & offers'),
            Expanded(
              child: Obx(() {
                final offers = store.dealProducts;
                if (offers.isEmpty) {
                  return Center(
                    child: Text(
                      'No deals available.',
                      style: TextStyle(color: AppColors.muted, fontSize: 13.sp),
                    ),
                  );
                }
                return GridView.builder(
                  padding: EdgeInsets.fromLTRB(19.w, 0, 19.w, 130.h),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 11.w,
                    mainAxisSpacing: 12.h,
                    childAspectRatio: .51,
                  ),
                  itemCount: offers.length,
                  itemBuilder: (context, index) =>
                      ProductCard(product: offers[index], width: 166),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
