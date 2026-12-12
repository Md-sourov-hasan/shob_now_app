import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/core/utils/sizer.dart';
import 'package:shob_now_app/features/authentication/controllers/auth_controller.dart';
import 'package:shob_now_app/routes/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const String _logoPath =
      'assets/images/brand/background-removed-cropped.png';

  /// Logo aspect ratio (height / width) of the cropped brand asset.
  static const double _logoAspect = 770 / 1600;

  /// Horizontal share of the logo that holds the bag icon (the rest is text).
  static const double _iconFraction = .445;

  static const Duration _introDuration = Duration(milliseconds: 3200);
  static const Duration _holdDuration = Duration(milliseconds: 3700);

  static const List<IconData> _orbitIcons = [
    Icons.spa_outlined,
    Icons.diamond_outlined,
    Icons.favorite_border_rounded,
    Icons.shopping_bag_outlined,
    Icons.auto_awesome_rounded,
    Icons.face_retouching_natural_rounded,
  ];

  static const List<Color> _orbitColors = [
    AppColors.cartAction,
    AppColors.accent,
    AppColors.primary,
    AppColors.cartAction,
    AppColors.accent,
    AppColors.primary,
  ];

  /// One-shot entrance choreography.
  late final AnimationController _intro;

  /// Seamless ambient loop (blobs, waves, ripples, orbit, sparkles).
  late final AnimationController _loop;

  /// Exit transition before routing to home.
  late final AnimationController _exit;

  bool _precached = false;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(vsync: this, duration: _introDuration)
      ..forward();
    _loop = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _exit = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
    );
    _routeAfterSplash();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      precacheImage(const AssetImage(_logoPath), context);
    }
  }

  Future<void> _routeAfterSplash() async {
    Get.find<AuthController>().restoreSession();
    await Future<void>.delayed(_holdDuration);
    if (!mounted) return;
    await _exit.forward();
    if (!mounted) return;
    context.go(AppRoute.homeScreen);
  }

  @override
  void dispose() {
    _intro.dispose();
    _loop.dispose();
    _exit.dispose();
    super.dispose();
  }

  Animation<double> _phase(
    double begin,
    double end, [
    Curve curve = Curves.easeOutCubic,
  ]) {
    return CurvedAnimation(
      parent: _intro,
      curve: Interval(begin, end, curve: curve),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.background,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: AnimatedBuilder(
          animation: _exit,
          builder: (context, child) {
            final t = Curves.easeInCubic.transform(_exit.value);
            return Opacity(
              opacity: 1 - t,
              child: Transform.scale(scale: 1 + t * .1, child: child),
            );
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                child: CustomPaint(painter: _AmbientPainter(_loop)),
              ),
              RepaintBoundary(
                child: CustomPaint(
                  painter: _SparklePainter(
                    loop: _loop,
                    reveal: _phase(.2, .7, Curves.easeOut),
                  ),
                ),
              ),
              RepaintBoundary(
                child: CustomPaint(
                  painter: _WavePainter(
                    loop: _loop,
                    reveal: _phase(.3, .85, Curves.easeOutCubic),
                  ),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    const Spacer(flex: 3),
                    _buildEyebrow(),
                    14.verticalSpace,
                    _buildHero(),
                    14.verticalSpace,
                    _buildTagline(),
                    const Spacer(flex: 4),
                    _buildLoader(),
                    62.verticalSpace,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Sections
  // ---------------------------------------------------------------------------

  Widget _buildEyebrow() {
    final anim = _phase(.34, .6);
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, -.9),
          end: Offset.zero,
        ).animate(anim),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .82),
            borderRadius: BorderRadius.circular(30.r),
            border: Border.all(
              color: AppColors.cartAction.withValues(alpha: .16),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.cartAction.withValues(alpha: .1),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 13.r,
                color: AppColors.accent,
              ),
              7.horizontalSpace,
              Text(
                'BEAUTY  •  CARE  •  EVERYDAY',
                style: TextStyle(
                  color: AppColors.primaryDeep,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHero() {
    final logoWidth = 232.w;
    final logoHeight = logoWidth * _logoAspect;
    final rx = 146.w;
    final ry = 100.h;
    final heroHeight = ry * 2 + 44.h;

    return SizedBox(
      width: double.infinity,
      height: heroHeight,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Shockwave + continuous ripple rings.
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _RipplePainter(
                  loop: _loop,
                  reveal: _phase(.3, .65, Curves.easeOut),
                  burst: _phase(.06, .5, Curves.linear),
                  baseRadius: logoWidth * .5,
                  maxRadius: rx * 1.2,
                ),
              ),
            ),
          ),
          // Soft white halo behind the logo.
          FadeTransition(
            opacity: _phase(.05, .3, Curves.easeOut),
            child: Container(
              width: logoWidth * 1.5,
              height: logoWidth * 1.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white,
                    Colors.white.withValues(alpha: .65),
                    Colors.white.withValues(alpha: 0),
                  ],
                  stops: const [0, .42, 1],
                ),
              ),
            ),
          ),
          _buildOrbit(front: false, rx: rx, ry: ry),
          _buildLogo(logoWidth, logoHeight),
          _buildOrbit(front: true, rx: rx, ry: ry),
        ],
      ),
    );
  }

  /// The logo is drawn as two clipped halves (bag icon + wordmark) so each
  /// part can animate on its own: icon pops in, wordmark glides in.
  Widget _buildLogo(double width, double height) {
    final iconAnim = _phase(.08, .4, Curves.easeOutBack);
    final iconFade = _phase(.08, .24, Curves.easeOut);
    final textAnim = _phase(.28, .54, Curves.easeOutCubic);
    final shine = _phase(.52, .78, Curves.easeInOut);
    final cacheWidth = (width * MediaQuery.devicePixelRatioOf(context)).round();

    Widget image() => Image.asset(
      _logoPath,
      width: width,
      height: height,
      cacheWidth: cacheWidth,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'ShobNow',
    );

    final iconPart = ClipRect(
      child: Align(
        alignment: Alignment.centerLeft,
        widthFactor: _iconFraction,
        child: image(),
      ),
    );
    final textPart = ClipRect(
      child: Align(
        alignment: Alignment.centerRight,
        widthFactor: 1 - _iconFraction,
        child: image(),
      ),
    );

    return AnimatedBuilder(
      animation: Listenable.merge([_intro, _loop]),
      builder: (context, _) {
        final iconT = iconAnim.value;
        final textT = textAnim.value.clamp(0.0, 1.0).toDouble();
        final fadeT = iconFade.value.clamp(0.0, 1.0).toDouble();
        final float = math.sin(_loop.value * 2 * math.pi * 2) * 4.h * fadeT;

        Widget row = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Opacity(
              opacity: fadeT,
              child: Transform.rotate(
                angle: (1 - iconT) * -.5,
                child: Transform.scale(
                  scale: (.25 + .75 * iconT).clamp(0.0, 1.4).toDouble(),
                  child: iconPart,
                ),
              ),
            ),
            Opacity(
              opacity: textT,
              child: Transform.translate(
                offset: Offset((1 - textT) * 42.w, 0),
                child: textPart,
              ),
            ),
          ],
        );

        final s = shine.value;
        if (s > 0 && s < 1) row = _applyShine(s, row);

        return Transform.translate(offset: Offset(0, float), child: row);
      },
    );
  }

  Widget _applyShine(double progress, Widget child) {
    final center = -1.8 + progress * 3.6;
    return ShaderMask(
      blendMode: BlendMode.srcATop,
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment(center - 1, -.6),
        end: Alignment(center + 1, .6),
        colors: [
          Colors.white.withValues(alpha: 0),
          Colors.white.withValues(alpha: .9),
          Colors.white.withValues(alpha: 0),
        ],
        stops: const [.38, .5, .62],
      ).createShader(bounds),
      child: child,
    );
  }

  /// Small beauty badges orbiting the logo on a tilted ellipse. Badges on the
  /// far side (behind the logo) are smaller and fainter for a 3D feel.
  Widget _buildOrbit({
    required bool front,
    required double rx,
    required double ry,
  }) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: Listenable.merge([_intro, _loop]),
        builder: (context, _) {
          final children = <Widget>[];
          final count = _orbitIcons.length;
          for (var i = 0; i < count; i++) {
            final start = .4 + i * .045;
            final raw = ((_intro.value - start) / .22).clamp(0.0, 1.0);
            final t = raw.toDouble();
            if (t <= 0) continue;

            final angle = 2 * math.pi * (i / count + _loop.value);
            final depth = math.sin(angle);
            if ((depth > 0) != front) continue;

            final radiusFactor = .5 + .5 * Curves.easeOutCubic.transform(t);
            final x = math.cos(angle) * rx * radiusFactor;
            final y = depth * ry * radiusFactor;
            final near = (depth + 1) / 2;
            final scale =
                (.7 + .3 * near) *
                Curves.easeOutBack.transform(t).clamp(0, 1.2);
            final alpha = t * (.5 + .5 * near);

            children.add(
              Transform.translate(
                offset: Offset(x, y),
                child: Transform.scale(
                  scale: scale.toDouble(),
                  child: _OrbitBadge(
                    icon: _orbitIcons[i],
                    color: _orbitColors[i],
                    alpha: alpha,
                  ),
                ),
              ),
            );
          }
          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: children,
          );
        },
      ),
    );
  }

  Widget _buildTagline() {
    return Column(
      children: [
        _wordRow(
          const ['Your', 'everyday', 'glow,'],
          start: .5,
          color: AppColors.ink,
        ),
        2.verticalSpace,
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppColors.primary, AppColors.cartAction, AppColors.accent],
            stops: [0, .6, 1],
          ).createShader(bounds),
          child: _wordRow(
            const ['just', 'a', 'tap', 'away.'],
            start: .64,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _wordRow(
    List<String> words, {
    required double start,
    required Color color,
  }) {
    final children = <Widget>[];
    for (var i = 0; i < words.length; i++) {
      if (i > 0) children.add(7.horizontalSpace);
      children.add(_word(words[i], start + i * .05, color));
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: children,
    );
  }

  /// A single word that rises out of an invisible mask.
  Widget _word(String text, double start, Color color) {
    final anim = _phase(start, start + .2);
    return ClipRect(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 3.h),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1.2),
            end: Offset.zero,
          ).animate(anim),
          child: FadeTransition(
            opacity: anim,
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 24.sp,
                fontWeight: FontWeight.w800,
                letterSpacing: -.6,
                height: 1.12,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoader() {
    final appear = _phase(.58, .8);
    final progress = _phase(.1, 1, Curves.easeInOutCubic);
    final barWidth = 150.w;
    final barHeight = (4.h).clamp(3.0, 6.0).toDouble();
    final dot = barHeight * 2.6;

    return FadeTransition(
      opacity: appear,
      child: Column(
        children: [
          SizedBox(
            width: barWidth,
            height: dot,
            child: AnimatedBuilder(
              animation: progress,
              builder: (context, _) {
                final p = progress.value.clamp(0.0, 1.0).toDouble();
                return Stack(
                  alignment: Alignment.centerLeft,
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: barHeight,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .85),
                        borderRadius: BorderRadius.circular(barHeight),
                        border: Border.all(
                          color: AppColors.cartAction.withValues(alpha: .12),
                        ),
                      ),
                    ),
                    Container(
                      width: barWidth * p,
                      height: barHeight,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(barHeight),
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.cartAction],
                        ),
                      ),
                    ),
                    Positioned(
                      left: (barWidth * p - dot / 2).clamp(0.0, barWidth),
                      child: Container(
                        width: dot,
                        height: dot,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.cartAction,
                            width: 1.6,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.cartAction.withValues(
                                alpha: .45,
                              ),
                              blurRadius: 9,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          12.verticalSpace,
          Text(
            'MADE FOR YOUR EVERYDAY',
            style: TextStyle(
              color: AppColors.ink.withValues(alpha: .45),
              fontSize: 9.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Widgets
// -----------------------------------------------------------------------------

class _OrbitBadge extends StatelessWidget {
  const _OrbitBadge({
    required this.icon,
    required this.color,
    required this.alpha,
  });

  final IconData icon;
  final Color color;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    final a = alpha.clamp(0.0, 1.0).toDouble();
    return Container(
      width: 34.r,
      height: 34.r,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .92 * a),
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: .22 * a)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: .2 * a),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(
        icon,
        size: 17.r,
        color: color.withValues(alpha: a),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Painters
// -----------------------------------------------------------------------------

/// Soft gradient base with slowly drifting colour blobs.
class _AmbientPainter extends CustomPainter {
  _AmbientPainter(this.loop) : super(repaint: loop);

  final Animation<double> loop;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFCFA), Color(0xFFFFF3F7), Color(0xFFFCE5EE)],
          stops: [0, .55, 1],
        ).createShader(rect),
    );

    final a = loop.value * 2 * math.pi;
    final w = size.width;
    final h = size.height;
    _blob(
      canvas,
      Offset(w * (.88 + .06 * math.cos(a)), h * (.07 + .035 * math.sin(a))),
      w * .66,
      const Color(0x40F59E0B),
    );
    _blob(
      canvas,
      Offset(w * (.06 + .08 * math.sin(a)), h * (.74 + .04 * math.cos(a))),
      w * .74,
      const Color(0x36E72C7E),
    );
    _blob(
      canvas,
      Offset(
        w * (.55 + .12 * math.cos(a + 2.1)),
        h * (.46 + .03 * math.sin(a + 2.1)),
      ),
      w * .58,
      const Color(0x1AA20E4C),
    );
  }

  void _blob(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(covariant _AmbientPainter oldDelegate) =>
      oldDelegate.loop != loop;
}

/// Layered liquid waves rising at the bottom of the screen.
class _WavePainter extends CustomPainter {
  _WavePainter({required this.loop, required this.reveal})
    : super(repaint: Listenable.merge([loop, reveal]));

  final Animation<double> loop;
  final Animation<double> reveal;

  // base (fraction of height), amplitude, temporal speed (integer = seamless),
  // phase offset, colour.
  static const List<(double, double, int, double, Color)> _layers = [
    (.935, 10, 1, 0, Color(0x1AE72C7E)),
    (.95, 13, 2, 1.7, Color(0x16F59E0B)),
    (.967, 9, 3, 3.1, Color(0x14A20E4C)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final visibility = reveal.value;
    if (visibility <= 0) return;
    final a = loop.value * 2 * math.pi;
    final rise = (1 - visibility) * size.height * .14;

    for (final layer in _layers) {
      final (base, amplitude, speed, phase, color) = layer;
      final path = Path()..moveTo(0, size.height + 2);
      for (double x = 0; x <= size.width + 6; x += 6) {
        final y =
            size.height * base +
            rise +
            amplitude *
                math.sin(
                  x / size.width * 2 * math.pi * 1.4 + speed * a + phase,
                );
        path.lineTo(x, y);
      }
      path
        ..lineTo(size.width + 6, size.height + 2)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) => false;
}

/// An opening shockwave plus concentric rings that expand from the logo.
class _RipplePainter extends CustomPainter {
  _RipplePainter({
    required this.loop,
    required this.reveal,
    required this.burst,
    required this.baseRadius,
    required this.maxRadius,
  }) : super(repaint: Listenable.merge([loop, reveal, burst]));

  final Animation<double> loop;
  final Animation<double> reveal;
  final Animation<double> burst;
  final double baseRadius;
  final double maxRadius;

  static const int _rings = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);

    final b = burst.value;
    if (b > 0 && b < 1) {
      final eased = Curves.easeOutCubic.transform(b);
      final radius = baseRadius * .35 + maxRadius * 2.6 * eased;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 + (1 - b) * 7
          ..color = AppColors.cartAction.withValues(alpha: (1 - b) * .32),
      );
      canvas.drawCircle(
        center,
        radius * .82,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5 + (1 - b) * 3
          ..color = AppColors.accent.withValues(alpha: (1 - b) * .28),
      );
    }

    final visibility = reveal.value;
    if (visibility <= 0) return;
    for (var i = 0; i < _rings; i++) {
      // 3 cycles per loop keep the animation seamless.
      final p = (loop.value * 3 + i / _rings) % 1;
      final eased = Curves.easeOut.transform(p);
      final radius = baseRadius + (maxRadius - baseRadius) * eased;
      final alpha = (1 - p) * .26 * visibility;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3 + (1 - p) * 1.1
          ..color = AppColors.cartAction.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RipplePainter oldDelegate) =>
      oldDelegate.baseRadius != baseRadius ||
      oldDelegate.maxRadius != maxRadius;
}

class _Sparkle {
  const _Sparkle({
    required this.x,
    required this.phase,
    required this.speed,
    required this.size,
    required this.twinkle,
    required this.color,
    required this.isStar,
    required this.sway,
  });

  final double x;
  final double phase;
  final int speed;
  final double size;
  final int twinkle;
  final Color color;
  final bool isStar;
  final double sway;
}

/// Floating, twinkling sparkles rising softly through the background.
class _SparklePainter extends CustomPainter {
  _SparklePainter({required this.loop, required this.reveal})
    : super(repaint: Listenable.merge([loop, reveal]));

  final Animation<double> loop;
  final Animation<double> reveal;

  static final List<_Sparkle> _sparkles = _generate();

  static List<_Sparkle> _generate() {
    final random = math.Random(11);
    const colors = [
      AppColors.cartAction,
      AppColors.accent,
      AppColors.primary,
      Color(0xFFFF8FB8),
    ];
    return List.generate(18, (i) {
      return _Sparkle(
        x: random.nextDouble(),
        phase: random.nextDouble(),
        // Integer cycles per loop keep the animation seamless.
        speed: 1 + random.nextInt(2),
        size: 2 + random.nextDouble() * 5,
        twinkle: 2 + random.nextInt(3),
        color: colors[i % colors.length],
        isStar: i % 3 == 0,
        sway: 6 + random.nextDouble() * 14,
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final visibility = reveal.value;
    if (visibility <= 0) return;
    final t = loop.value;
    final paint = Paint();

    for (final s in _sparkles) {
      final travel = (t * s.speed + s.phase) % 1;
      final y = size.height * (1.05 - travel * 1.15);
      final x =
          size.width * s.x +
          math.sin((t * s.speed + s.phase) * 2 * math.pi) * s.sway;
      final twinkle =
          (math.sin((t * s.twinkle + s.phase) * 2 * math.pi) + 1) / 2;
      // Fade in near the bottom and out near the top.
      final edgeFade = math.sin(travel * math.pi);
      final alpha = (.25 + .6 * twinkle) * edgeFade * visibility;
      if (alpha <= .01) continue;

      paint.color = s.color.withValues(alpha: alpha.clamp(0, 1).toDouble());
      final center = Offset(x, y);
      if (s.isStar) {
        canvas.drawPath(_star(center, s.size * (1.4 + twinkle * .6)), paint);
      } else {
        canvas.drawCircle(center, s.size * .5, paint);
      }
    }
  }

  Path _star(Offset c, double r) {
    return Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) => false;
}
