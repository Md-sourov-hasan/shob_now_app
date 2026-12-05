import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shob_now_app/core/common/widgets/storefront_widgets.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/core/utils/sizer.dart';
import 'package:shob_now_app/features/wishlist/controllers/wishlist_controller.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wishlist = Get.find<WishlistController>();
    return Scaffold(body: SafeArea(child: Column(children: [
      const StorefrontHeader(title: 'Your wishlist'),
      Expanded(child: Obx(() {
        final products = wishlist.products.values.toList();
        if (products.isEmpty) return Center(child: Padding(padding: EdgeInsets.all(30.r), child: Column(mainAxisSize: MainAxisSize.min, children: [Container(width: 80.w, height: 80.w, decoration: const BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle), child: Icon(Icons.favorite_border_rounded, size: 38.r, color: AppColors.primary)), 17.verticalSpace, Text('Your saved favourites live here', textAlign: TextAlign.center, style: TextStyle(color: AppColors.ink, fontSize: 17.sp, fontWeight: FontWeight.w800)), 7.verticalSpace, Text('Tap the heart on a product to add it to your wishlist.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 12.sp))])));
        return GridView.builder(padding: EdgeInsets.fromLTRB(19.w, 6.h, 19.w, 130.h), gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 11.w, mainAxisSpacing: 12.h, childAspectRatio: .51), itemCount: products.length, itemBuilder: (context, index) => ProductCard(product: products[index], width: 166));
      })),
    ])));
  }
}
