import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:shob_now_app/app.dart';
import 'package:shob_now_app/firebase_options.dart';
import 'package:shob_now_app/core/services/connectivity_service.dart';
import 'package:shob_now_app/features/cart/controllers/cart_controller.dart';
import 'package:shob_now_app/features/catalog/controllers/storefront_controller.dart';
import 'package:shob_now_app/features/wishlist/controllers/wishlist_controller.dart';
import 'package:shob_now_app/features/authentication/controllers/auth_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  Get.put(ConnectivityService(), permanent: true);
  Get.put(StorefrontController(), permanent: true);
  Get.put(CartController(), permanent: true);
  Get.put(WishlistController(), permanent: true);
  Get.put(AuthController(), permanent: true);
  runApp(const ShobNowApp());
}
