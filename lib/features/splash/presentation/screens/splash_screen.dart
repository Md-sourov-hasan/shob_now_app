import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/routes/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _loadingController;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();
    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
    _navigationTimer = Timer(const Duration(milliseconds: 3100), () {
      if (mounted) context.go(AppRoute.homeScreen);
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _loadingController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          return Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFFFCFA),
                      Color(0xFFFFF4F7),
                      Color(0xFFFBE8F0),
                    ],
                    stops: [0, .52, 1],
                  ),
                ),
              ),
              Positioned(
                top: -width * .22,
                right: -width * .18,
                child: _glow(width * .76, const Color(0x30F59E0B)),
              ),
              Positioned(
                bottom: height * .13,
                left: -width * .3,
                child: _glow(width * .72, const Color(0x24C2185B)),
              ),
              _buildOrbit(width, height),
              SafeArea(
                child: Column(
                  children: [
                    const Spacer(flex: 2),
                    FadeTransition(
                      opacity: CurvedAnimation(
                        parent: _controller,
                        curve: const Interval(.05, .65, curve: Curves.easeOut),
                      ),
                      child: _buildEyebrow(),
                    ),
                    SizedBox(height: height * .025),
                    _buildBrandMark(width),
                    SizedBox(height: height * .035),
                    FadeTransition(
                      opacity: CurvedAnimation(
                        parent: _controller,
                        curve: const Interval(.5, 1, curve: Curves.easeOut),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Your everyday glow,',
                            style: TextStyle(
                              color: AppColors.ink,
                              fontSize: 23,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'just a tap away.',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 23,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.5,
                            ),
                          ),
                          const SizedBox(height: 11),
                          Text(
                            'A little joy, delivered with care.',
                            style: TextStyle(
                              color: AppColors.ink.withValues(alpha: .62),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              letterSpacing: .15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(flex: 2),
                    FadeTransition(
                      opacity: CurvedAnimation(
                        parent: _controller,
                        curve: const Interval(.7, 1, curve: Curves.easeOut),
                      ),
                      child: _buildLoading(),
                    ),
                    SizedBox(height: height * .045),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEyebrow() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .7),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: AppColors.primary.withValues(alpha: .09)),
    ),
    child: const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.auto_awesome_rounded, size: 13, color: AppColors.primary),
        SizedBox(width: 6),
        Text(
          'BEAUTY  /  CARE  /  EVERYDAY',
          style: TextStyle(
            color: AppColors.primaryDeep,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.15,
          ),
        ),
      ],
    ),
  );

  Widget _buildBrandMark(double width) => ScaleTransition(
    scale: Tween<double>(
      begin: .82,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut)),
    child: Container(
      width: width * .67,
      constraints: const BoxConstraints(maxWidth: 280),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .94),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: .11),
            blurRadius: 36,
            spreadRadius: 2,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Image.asset(
        'assets/images/brand/shobnow-logo.png',
        fit: BoxFit.contain,
        height: width * .28,
        semanticLabel: 'ShobNow',
      ),
    ),
  );

  Widget _buildOrbit(double width, double height) {
    final cardWidth = width * .19;
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            left: width * .075,
            top: height * .30,
            child: _floatingProduct(
              'assets/images/products/prod-bien-pink.jpg',
              cardWidth,
              -10,
              .2,
            ),
          ),
          Positioned(
            right: width * .08,
            top: height * .265,
            child: _floatingProduct(
              'assets/images/products/prod-green-jar.jpg',
              cardWidth,
              9,
              .7,
            ),
          ),
          Positioned(
            right: width * .12,
            top: height * .57,
            child: _floatingProduct(
              'assets/images/products/prod-peach-colvea.jpg',
              cardWidth * .82,
              8,
              1.1,
            ),
          ),
          Positioned(
            left: width * .12,
            top: height * .59,
            child: _floatingProduct(
              'assets/images/products/prod-red-jars.jpg',
              cardWidth * .78,
              -8,
              1.4,
            ),
          ),
          Positioned(
            left: width * .49,
            top: height * .245,
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 18,
              color: AppColors.accent.withValues(alpha: .9),
            ),
          ),
          Positioned(
            left: width * .22,
            top: height * .55,
            child: Icon(
              Icons.favorite_rounded,
              size: 14,
              color: AppColors.primary.withValues(alpha: .45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _floatingProduct(
    String asset,
    double width,
    double rotation,
    double phase,
  ) {
    final drift = Tween<Offset>(
      begin: Offset.zero,
      end: Offset(0, phase < 1 ? -7 : 7),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    return SlideTransition(
      position: drift,
      child: FadeTransition(
        opacity: CurvedAnimation(
          parent: _controller,
          curve: Interval(
            (phase * .17).clamp(0, .45).toDouble(),
            1,
            curve: Curves.easeOut,
          ),
        ),
        child: Transform.rotate(
          angle: rotation * 3.14159 / 180,
          child: Container(
            width: width,
            height: width * 1.08,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.ink.withValues(alpha: .12),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(asset, fit: BoxFit.cover),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoading() => Column(
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (index) {
          return AnimatedBuilder(
            animation: _loadingController,
            builder: (context, child) {
              final pulse =
                  (1 +
                          (Curves.easeInOut.transform(
                                    ((_loadingController.value * 1.7 +
                                            index * .22) %
                                        1),
                                  ) -
                                  .5) *
                              .55)
                      .clamp(.7, 1.3)
                      .toDouble();
              return Transform.scale(
                scale: pulse,
                child: Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(
                      alpha: .38 + index * .2,
                    ),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            },
          );
        }),
      ),
      const SizedBox(height: 9),
      Text(
        'MADE FOR YOUR EVERYDAY',
        style: TextStyle(
          color: AppColors.ink.withValues(alpha: .45),
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.35,
        ),
      ),
    ],
  );

  Widget _glow(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
    ),
  );
}
