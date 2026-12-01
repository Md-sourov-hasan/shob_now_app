import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/core/utils/sizer.dart';

class BottomNavigationScreen extends StatelessWidget {
  const BottomNavigationScreen({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: AppColors.divider)),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withValues(alpha: .04),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: NavigationBar(
          height: 67.h,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedIndex: navigationShell.currentIndex,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          indicatorColor: AppColors.primaryLight,
          onDestinationSelected: (index) {
            navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            );
          },
          destinations: [
            _destination(Icons.home_outlined, Icons.home_rounded, 'Home'),
            _destination(
              Icons.grid_view_outlined,
              Icons.grid_view_rounded,
              'Categories',
            ),
            _destination(
              Icons.local_offer_outlined,
              Icons.local_offer_rounded,
              'Deals',
            ),
            _destination(
              Icons.favorite_border_rounded,
              Icons.favorite_rounded,
              'Saved',
            ),
            _destination(
              Icons.person_outline_rounded,
              Icons.person_rounded,
              'Account',
            ),
          ],
        ),
      ),
    );
  }

  NavigationDestination _destination(
    IconData icon,
    IconData selectedIcon,
    String label,
  ) => NavigationDestination(
    icon: Icon(icon, size: 21.r),
    selectedIcon: Icon(selectedIcon, size: 21.r, color: AppColors.primary),
    label: label,
  );
}
