import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scholarpath/core/constants/app_colors.dart';
import 'package:scholarpath/core/constants/app_text_styles.dart';

class ScaffoldWithBottomNav extends ConsumerWidget {
  const ScaffoldWithBottomNav({super.key, required this.child});

  final Widget child;

  int _selectedIndex(String location) {
    if (location.startsWith('/home') ||
        location.startsWith('/opportunities')) {
      return 0;
    }
    if (location.startsWith('/search')) return 1;
    if (location.startsWith('/saved')) return 2;
    if (location.startsWith('/tracker')) return 3;
    if (location.startsWith('/profile') ||
        location.startsWith('/notifications')) {
      return 4;
    }
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/home');
      case 1:
        context.go('/search');
      case 2:
        context.go('/saved');
      case 3:
        context.go('/tracker');
      case 4:
        context.go('/profile');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;
    final selectedIndex = _selectedIndex(location);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => _onTap(context, index),
        backgroundColor: AppColors.background,
        indicatorColor: AppColors.teal.withValues(alpha: 0.15),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, color: AppColors.textHint),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.teal),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined, color: AppColors.textHint),
            selectedIcon: Icon(Icons.search_rounded, color: AppColors.teal),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline, color: AppColors.textHint),
            selectedIcon: Icon(Icons.bookmark_rounded, color: AppColors.teal),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.track_changes_outlined, color: AppColors.textHint),
            selectedIcon: Icon(Icons.track_changes_rounded, color: AppColors.teal),
            label: 'Tracker',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline, color: AppColors.textHint),
            selectedIcon: Icon(Icons.person_rounded, color: AppColors.teal),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class SPBottomNavBar extends StatelessWidget {
  const SPBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textHint,
      selectedLabelStyle: AppTextStyles.labelMedium,
      unselectedLabelStyle: AppTextStyles.labelMedium,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
        BottomNavigationBarItem(
          icon: Icon(Icons.bookmark_outline),
          label: 'Saved',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.track_changes_outlined),
          label: 'Tracker',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: 'Profile',
        ),
      ],
    );
  }
}
