import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:get/get.dart';
import 'package:shob_now_app/core/common/widgets/storefront_widgets.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/core/utils/sizer.dart';
import 'package:shob_now_app/features/authentication/controllers/auth_controller.dart';
import 'package:shob_now_app/routes/app_routes.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Scaffold(body: SafeArea(child: CustomScrollView(slivers: [
      const SliverToBoxAdapter(child: StorefrontHeader(title: 'My account')),
      SliverToBoxAdapter(child: Padding(padding: EdgeInsets.fromLTRB(19.w, 5.h, 19.w, 15.h), child: Obx(() {
        final signedIn = auth.isSignedIn;
        return Container(padding: EdgeInsets.all(17.r), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFFF4F8), Color(0xFFFFE6F0)]), borderRadius: BorderRadius.circular(20.r), border: Border.all(color: AppColors.primaryBorder)), child: Row(children: [
          Container(width: 54.w, height: 54.w, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: Icon(signedIn ? Icons.person_rounded : Icons.person_outline_rounded, color: AppColors.primary, size: 28.r)),
          12.horizontalSpace,
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(signedIn ? 'Welcome, ${auth.userName.value}' : 'Welcome to ShobNow', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.ink, fontSize: 15.sp, fontWeight: FontWeight.w800)), 4.verticalSpace, Text(signedIn ? 'Your beauty favourites, all in one place.' : 'Sign in for a more personal experience.', style: TextStyle(color: AppColors.muted, fontSize: 10.sp))])),
          if (!signedIn) IconButton(onPressed: () => context.push(AppRoute.loginScreen), icon: Icon(Icons.arrow_forward_rounded, color: AppColors.primary, size: 20.r)),
        ]));
      }))),
      SliverToBoxAdapter(child: Padding(padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 8.h), child: Text('YOUR SHOPPING', style: TextStyle(color: AppColors.muted, fontSize: 10.sp, fontWeight: FontWeight.w800, letterSpacing: 1)))),
      SliverToBoxAdapter(child: _menu(context, Icons.receipt_long_outlined, 'My orders', 'Track orders and view your purchases', () => context.push('/orders'))),
      SliverToBoxAdapter(child: _menu(context, Icons.location_on_outlined, 'Delivery addresses', 'Manage where we deliver', () => _showMessage('Add an address during checkout.'))),
      SliverToBoxAdapter(child: _menu(context, Icons.favorite_border_rounded, 'Saved favourites', 'Products you have saved', () => auth.isSignedIn ? context.go(AppRoute.wishlistScreen) : context.push('${AppRoute.loginScreen}?returnTo=${Uri.encodeComponent(AppRoute.wishlistScreen)}'))),
      SliverToBoxAdapter(child: Padding(padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 8.h), child: Text('HELP & SUPPORT', style: TextStyle(color: AppColors.muted, fontSize: 10.sp, fontWeight: FontWeight.w800, letterSpacing: 1)))),
      SliverToBoxAdapter(child: _menu(context, Icons.chat_bubble_outline_rounded, 'Customer support', 'We’re happy to help', () => _showMessage('Contact support@shobnow.com'))),
      SliverToBoxAdapter(child: _menu(context, Icons.security_outlined, 'Privacy & security', 'Your account and personal information', () => _showMessage('Your information is protected.'))),
      SliverToBoxAdapter(child: _menu(context, Icons.info_outline_rounded, 'About ShobNow', 'Beauty, skincare and jewelry', () => _showMessage('ShobNow — beauty picked for you.'))),
      SliverToBoxAdapter(child: Obx(() => auth.isSignedIn ? Padding(padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 130.h), child: OutlinedButton.icon(onPressed: () async { final error = await auth.signOut(); if (error != null) return; Get.snackbar('Signed out', 'You have been signed out.', snackPosition: SnackPosition.BOTTOM); }, style: OutlinedButton.styleFrom(foregroundColor: AppColors.primary, minimumSize: Size(double.infinity, 46.h), side: const BorderSide(color: AppColors.primaryBorder), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13.r))), icon: const Icon(Icons.logout_rounded), label: const Text('Sign out'))) : SizedBox(height: 130.h))),
    ])));
  }

  Widget _menu(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) => Padding(padding: EdgeInsets.symmetric(horizontal: 19.w, vertical: 5.h), child: Material(color: Colors.white, borderRadius: BorderRadius.circular(15.r), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(15.r), child: Container(padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 13.h), decoration: BoxDecoration(borderRadius: BorderRadius.circular(15.r), border: Border.all(color: AppColors.primaryBorder.withValues(alpha: .75))), child: Row(children: [Container(width: 39.w, height: 39.w, decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12.r)), child: Icon(icon, color: AppColors.primary, size: 20.r)), 11.horizontalSpace, Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: TextStyle(color: AppColors.ink, fontSize: 12.sp, fontWeight: FontWeight.w700)), 4.verticalSpace, Text(subtitle, style: TextStyle(color: AppColors.muted, fontSize: 9.sp))])), Icon(Icons.chevron_right_rounded, color: AppColors.subtle, size: 20.r)])))));

  void _showMessage(String message) => Get.snackbar('ShobNow', message, snackPosition: SnackPosition.BOTTOM, margin: EdgeInsets.all(14.r));
}
