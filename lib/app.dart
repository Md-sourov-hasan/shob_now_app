import 'package:flutter/material.dart';
import 'package:shob_now_app/core/common/widgets/storefront_widgets.dart';
import 'package:shob_now_app/core/common/widgets/app_snackbar.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/core/utils/sizer.dart';
import 'package:shob_now_app/routes/app_routes.dart';

class ShobNowApp extends StatelessWidget {
  const ShobNowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      scaffoldMessengerKey: AppSnackbar.messengerKey,
      title: 'ShobNow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.accent,
          surface: AppColors.surface,
          error: AppColors.error,
        ),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.ink,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      routerConfig: AppRoute.router,
      builder: (context, child) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          AppSnackbar.flushPending();
        });
        return ResponsiveWrapper(child: child ?? const SizedBox.shrink());
      },
    );
  }
}

class ResponsiveWrapper extends StatelessWidget {
  const ResponsiveWrapper({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    Sizer.init(context);
    if (MediaQuery.sizeOf(context).width > 720) {
      return const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(28),
            child: Text(
              'ShobNow is designed for mobile screens. Please open it on a phone-sized display.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.ink, fontSize: 16),
            ),
          ),
        ),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(child: child),
        Positioned(
          left: 16.w,
          bottom: 108.h,
          child: const FloatingCartButton(),
        ),
        Positioned(
          right: 16.w,
          bottom: 108.h,
          // No `tooltip` here: this widget lives above the Navigator, so there
          // is no Overlay for a Tooltip and it would throw (red error box).
          child: FloatingActionButton(
            heroTag: null,
            shape: const CircleBorder(),
            onPressed: () {
              if (AppRoute.router.routeInformationProvider.value.uri.path ==
                  AppRoute.assistantScreen) {
                return;
              }
              AppRoute.router.push(AppRoute.assistantScreen);
            },
            child: const Icon(Icons.auto_awesome_rounded),
          ),
        ),
      ],
    );
  }
}
