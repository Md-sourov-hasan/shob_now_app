import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:get/get.dart';
import 'package:shob_now_app/features/account/presentation/screens/account_screen.dart';
import 'package:shob_now_app/features/account/presentation/screens/orders_screen.dart';
import 'package:shob_now_app/features/assistant/presentation/screens/assistant_screen.dart';
import 'package:shob_now_app/features/authentication/presentation/screens/login_screen.dart';
import 'package:shob_now_app/features/authentication/controllers/auth_controller.dart';
import 'package:shob_now_app/features/bottom_navigation/presentation/screens/bottom_navigation_screen.dart';
import 'package:shob_now_app/features/cart/presentation/screens/cart_screen.dart';
import 'package:shob_now_app/features/cart/presentation/screens/checkout_screen.dart';
import 'package:shob_now_app/features/catalog/presentation/screens/categories_screen.dart';
import 'package:shob_now_app/features/catalog/presentation/screens/product_details_screen.dart';
import 'package:shob_now_app/features/catalog/presentation/screens/product_listing_screen.dart';
import 'package:shob_now_app/features/catalog/presentation/screens/search_screen.dart';
import 'package:shob_now_app/features/deals/presentation/screens/deals_screen.dart';
import 'package:shob_now_app/features/home/presentation/screens/home_screen.dart';
import 'package:shob_now_app/features/splash/presentation/screens/splash_screen.dart';
import 'package:shob_now_app/features/wishlist/presentation/screens/wishlist_screen.dart';

class AppRoute {
  static const String homeScreen = '/home';
  static const String categoriesScreen = '/categories';
  static const String dealsScreen = '/deals';
  static const String wishlistScreen = '/wishlist';
  static const String accountScreen = '/account';
  static const String searchScreen = '/search';
  static const String cartScreen = '/cart';
  static const String checkoutScreen = '/checkout';
  static const String loginScreen = '/login';
  static const String signInScreen = '/sign-in';
  static const String assistantScreen = '/assistant';
  static const String splashScreen = '/splash';

  static String productPath(String slug) => '/products/$slug';
  static String categoryPath(String slug) => '/category/$slug';

  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<NavigatorState> _shellNavigatorKey =
      GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: splashScreen,
    routes: [
      GoRoute(path: '/', redirect: (_, __) => homeScreen),
      GoRoute(path: splashScreen, builder: (_, __) => const SplashScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            BottomNavigationScreen(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            navigatorKey: _shellNavigatorKey,
            routes: [
              GoRoute(path: homeScreen, builder: (_, __) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: categoriesScreen,
                builder: (_, __) => const CategoriesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: dealsScreen,
                builder: (_, __) => const DealsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: wishlistScreen,
                redirect: (_, __) => Get.find<AuthController>().isSignedIn
                    ? null
                    : '$loginScreen?returnTo=${Uri.encodeComponent(wishlistScreen)}',
                builder: (_, __) => const WishlistScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: accountScreen,
                builder: (_, __) => const AccountScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: searchScreen,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const SearchScreen(),
      ),
      GoRoute(
        path: cartScreen,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const CartScreen(),
      ),
      GoRoute(
        path: checkoutScreen,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/orders',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const OrdersScreen(),
      ),
      GoRoute(
        path: assistantScreen,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (_, state) => NoTransitionPage<void>(
          key: state.pageKey,
          child: const AssistantScreen(),
        ),
      ),
      GoRoute(
        path: '/products/:slug',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) =>
            ProductDetailsScreen(slug: state.pathParameters['slug'] ?? ''),
      ),
      GoRoute(
        path: '/category/:slug',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) =>
            ProductListingScreen(categorySlug: state.pathParameters['slug']),
      ),
      GoRoute(
        path: '/shop',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) =>
            ProductListingScreen(brandName: state.uri.queryParameters['brand']),
      ),
      GoRoute(
        path: loginScreen,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) =>
            LoginScreen(returnTo: state.uri.queryParameters['returnTo']),
      ),
      GoRoute(
        path: signInScreen,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const LoginScreen(key: ValueKey('sign-in-screen')),
      ),
      GoRoute(
        path: '/verify-login',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => LoginScreen(
          email: state.uri.queryParameters['email'],
          challengeId: state.uri.queryParameters['challengeId'],
          returnTo: state.uri.queryParameters['returnTo'],
          verification: true,
        ),
      ),
    ],
  );
}
