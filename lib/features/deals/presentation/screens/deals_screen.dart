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
    return Scaffold(body: SafeArea(child: Column(children: [
      const StorefrontHeader(title: 'Deals & offers'),
      Padding(padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 17.h), child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(18.r),
        decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppColors.primary, Color(0xFFC90061)]), borderRadius: BorderRadius.circular(20.r)),
        child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('A little treat for you', style: TextStyle(color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.w800)), 5.verticalSpace, Text('Save on your everyday favourites.', style: TextStyle(color: Colors.white.withValues(alpha: .9), fontSize: 11.sp))])), Icon(Icons.local_offer_rounded, color: Colors.white.withValues(alpha: .9), size: 38.r)]),
      )),
      Expanded(child: Obx(() {
        final offers = store.dealProducts.isEmpty ? store.products : store.dealProducts;
        if (offers.isEmpty) return const Center(child: Text('No deals right now'));
        return GridView.builder(padding: EdgeInsets.fromLTRB(19.w, 0, 19.w, 24.h), gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 11.w, mainAxisSpacing: 12.h, childAspectRatio: .54), itemCount: offers.length, itemBuilder: (context, index) => ProductCard(product: offers[index], width: 166));
      })),
    ])));
  }
}
