import 'package:flutter/material.dart';
import 'package:roomrise/constants/app_colors.dart';
import 'package:roomrise/screens/dashboard/dashboard_screen.dart';
import 'package:roomrise/screens/quest/quest_screen.dart';
import 'package:roomrise/screens/companion/companion_screen.dart';
import 'package:roomrise/screens/streak/streak_screen.dart';
import 'package:roomrise/screens/leaderboard/leaderboard_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _idx = 0;
  int _streakRebuildKey = 0;
  int _leaderboardRebuildKey = 0;
  int _dashboardRebuildKey = 0;
  int _companionRebuildKey = 0;

  void _onTap(int i) {
    setState(() {
      _idx = i;
      if (i == 0) _dashboardRebuildKey++;
      if (i == 2) _companionRebuildKey++;
      if (i == 3) _streakRebuildKey++;
      if (i == 4) _leaderboardRebuildKey++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(key: ValueKey('dash_$_dashboardRebuildKey')),
      const QuestScreen(),
      CompanionScreen(key: ValueKey('comp_$_companionRebuildKey')),
      StreakScreen(key: ValueKey('streak_$_streakRebuildKey')),
      LeaderboardScreen(key: ValueKey('lb_$_leaderboardRebuildKey')),
    ];

    return Scaffold(
      body: IndexedStack(index: _idx, children: screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
        ),
        child: BottomNavigationBar(
          currentIndex: _idx,
          onTap: _onTap,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: Colors.grey,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined),
              activeIcon: Icon(Icons.assignment_rounded),
              label: 'Quest',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.spa_outlined),
              activeIcon: Icon(Icons.spa_rounded),
              label: 'Companion',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.local_fire_department_outlined),
              activeIcon: Icon(Icons.local_fire_department_rounded),
              label: 'Streak',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_outlined),
              activeIcon: Icon(Icons.bar_chart_rounded),
              label: 'Leaderboard',
            ),
          ],
        ),
      ),
    );
  }
}