import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/core/utils/sizer.dart';

class BottomNavigationScreen extends StatelessWidget {
  const BottomNavigationScreen({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const _destinations = [
    _NavDestination(Icons.home_outlined, Icons.home_rounded, 'Home'),
    _NavDestination(
      Icons.grid_view_outlined,
      Icons.grid_view_rounded,
      'Categories',
    ),
    _NavDestination(
      Icons.local_offer_outlined,
      Icons.local_offer_rounded,
      'Deals',
    ),
    _NavDestination(
      Icons.favorite_border_rounded,
      Icons.favorite_rounded,
      'Saved',
    ),
    _NavDestination(
      Icons.person_outline_rounded,
      Icons.person_rounded,
      'Account',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _showExitDialog(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            Positioned.fill(child: navigationShell),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Container(
                  margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
                  height: 66.h,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24.r),
                    border: Border.all(
                      color: AppColors.primaryBorder.withValues(alpha: .8),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.ink.withValues(alpha: .07),
                        blurRadius: 24,
                        spreadRadius: 2,
                        offset: const Offset(0, 8),
                      ),
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: .08),
                        blurRadius: 16,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final tabWidth =
                          constraints.maxWidth / _destinations.length;
                      final selectedIndex = navigationShell.currentIndex;

                      return Stack(
                        children: [
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 320),
                            curve: Curves.easeOutCubic,
                            left: tabWidth * selectedIndex,
                            top: 0,
                            bottom: 0,
                            width: tabWidth,
                            child: Container(
                              margin: EdgeInsets.symmetric(
                                horizontal: 4.w,
                                vertical: 2.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(18.r),
                                border: Border.all(
                                  color: AppColors.primary.withValues(
                                    alpha: .2,
                                  ),
                                  width: 1,
                                ),
                              ),
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: Container(
                                  width: 20.w,
                                  height: 3.h,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(3.r),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Row(
                            children: List.generate(
                              _destinations.length,
                              (index) =>
                                  _buildDestination(index, selectedIndex),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showExitDialog(BuildContext context) async {
    final shouldExit = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 16,
        insetPadding: EdgeInsets.symmetric(horizontal: 28.w),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28.r),
          side: BorderSide(color: AppColors.cartAction.withValues(alpha: .16)),
        ),
        titlePadding: EdgeInsets.fromLTRB(24.w, 26.h, 24.w, 0),
        title: Row(
          children: [
            Container(
              width: 54.r,
              height: 54.r,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.cartAction.withValues(alpha: .16),
                    AppColors.cartAction.withValues(alpha: .07),
                  ],
                ),
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(
                  color: AppColors.cartAction.withValues(alpha: .12),
                ),
              ),
              child: Icon(
                Icons.logout_rounded,
                color: AppColors.cartAction,
                size: 26.r,
              ),
            ),
            14.horizontalSpace,
            Expanded(
              child: Text(
                'Exit ShobNow?',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 19.sp,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.3,
                ),
              ),
            ),
          ],
        ),
        contentPadding: EdgeInsets.fromLTRB(24.w, 14.h, 24.w, 22.h),
        content: Text(
          'Would you like to stay in the app or exit now?',
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 13.sp,
            height: 1.5,
          ),
        ),
        actionsPadding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 24.h),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.cartAction.withValues(
                      alpha: .05,
                    ),
                    foregroundColor: AppColors.cartAction,
                    side: BorderSide(
                      color: AppColors.cartAction.withValues(alpha: .32),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                    minimumSize: Size.fromHeight(50.h),
                    textStyle: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text('Stay'),
                ),
              ),
              12.horizontalSpace,
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.cartAction,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shadowColor: AppColors.cartAction.withValues(alpha: .3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                    minimumSize: Size.fromHeight(50.h),
                    textStyle: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text('Exit'),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (shouldExit == true) await SystemNavigator.pop();
  }

  Widget _buildDestination(int index, int selectedIndex) {
    final destination = _destinations[index];
    final selected = index == selectedIndex;

    return Expanded(
      child: _BouncingNavItem(
        isSelected: selected,
        icon: selected ? destination.selectedIcon : destination.icon,
        label: destination.label,
        accentColor: AppColors.primary,
        mutedColor: AppColors.muted,
        onTap: () => navigationShell.goBranch(
          index,
          initialLocation: index == selectedIndex,
        ),
      ),
    );
  }
}

class _BouncingNavItem extends StatefulWidget {
  const _BouncingNavItem({
    required this.isSelected,
    required this.icon,
    required this.label,
    required this.accentColor,
    required this.mutedColor,
    required this.onTap,
  });

  final bool isSelected;
  final IconData icon;
  final String label;
  final Color accentColor;
  final Color mutedColor;
  final VoidCallback onTap;

  @override
  State<_BouncingNavItem> createState() => _BouncingNavItemState();
}

class _BouncingNavItemState extends State<_BouncingNavItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;
  late final Animation<double> _pressScale;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      reverseDuration: const Duration(milliseconds: 100),
    );
    _pressScale = Tween<double>(begin: 1, end: .92).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: widget.isSelected,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _pressController.forward(),
        onTapUp: (_) => _pressController.reverse(),
        onTapCancel: () => _pressController.reverse(),
        onTap: () {
          _pressController.reverse();
          HapticFeedback.selectionClick();
          widget.onTap();
        },
        child: ScaleTransition(
          scale: _pressScale,
          child: SizedBox.expand(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutBack,
                  scale: widget.isSelected ? 1.15 : 1,
                  child: Icon(
                    widget.icon,
                    size: 21.w,
                    color: widget.isSelected
                        ? widget.accentColor
                        : widget.mutedColor,
                  ),
                ),
                3.verticalSpace,
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: widget.isSelected
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: widget.isSelected
                        ? widget.accentColor
                        : widget.mutedColor,
                    letterSpacing: widget.isSelected ? .2 : 0,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(widget.label, maxLines: 1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavDestination {
  const _NavDestination(this.icon, this.selectedIcon, this.label);

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}
