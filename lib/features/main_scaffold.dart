import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../home/home_screen.dart';
import '../library/library_screen.dart';
import '../profile/profile_screen.dart';
import '../search/search_screen.dart';

/// Scaffold utama dengan bottom nav 4 tab glass iOS-style dan IndexedStack
/// (state tiap tab terjaga saat berpindah).
class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _index = 0;

  static const List<Widget> _screens = <Widget>[
    HomeScreen(),
    SearchScreen(),
    LibraryScreen(),
    ProfileScreen(),
  ];

  static const List<String> _labels = <String>[
    'Home',
    'Search',
    'Library',
    'Profile',
  ];

  static const List<IconData> _icons = <IconData>[
    CupertinoIcons.house_fill,
    CupertinoIcons.search,
    CupertinoIcons.book_solid,
    CupertinoIcons.person_crop_circle_fill,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: IndexedStack(
        index: _index,
        children: _screens,
      ),
      bottomNavigationBar: _bottomNav(),
    );
  }

  Widget _bottomNav() {
    return Container(
      margin: const EdgeInsets.only(left: 12, right: 12, bottom: 14, top: 6),
      decoration: AppTheme.glassDecoration.copyWith(
        borderRadius: BorderRadius.circular(AppTheme.pillRadius),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.pillRadius),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (int index) => setState(() => _index = index),
          backgroundColor: Colors.transparent,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          items: List.generate(
            _screens.length,
            (int i) => BottomNavigationBarItem(
              icon: Icon(
                _icons[i],
                color: _index == i ? AppTheme.seed : AppTheme.textSecondary,
                size: 22,
              ),
              activeIcon: Icon(
                _icons[i],
                color: AppTheme.seed,
                size: 24,
              ),
              label: _labels[i],
            ),
          ),
          selectedItemColor: AppTheme.seed,
          unselectedItemColor: AppTheme.textSecondary,
          selectedLabelStyle: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppTheme.seed,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 11,
            color: AppTheme.textSecondary,
          ),
          showSelectedLabels: true,
          showUnselectedLabels: true,
        ),
      ),
    );
  }
}
