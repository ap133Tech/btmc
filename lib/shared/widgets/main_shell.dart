// lib/shared/widgets/main_shell.dart

import 'package:flutter/material.dart';

import '../../core/navigation/app_routes.dart';
import '../../features/duty/presentation/screens/duty_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/leaves/presentation/screens/leaves_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';

/// Bottom-navigation container hosting the four primary tabs.
///
/// Replaces GoRouter's `ShellRoute`: an [IndexedStack] keeps each tab's state
/// alive while switching, and the selected index is local widget state.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialTab = ShellTab.home});

  final ShellTab initialTab;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex = widget.initialTab.index;

  static const _tabs = <Widget>[
    HomeScreen(),
    DutyScreen(),
    LeavesScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _tabs),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF0F172A),
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.assignment), label: 'Duty'),
          BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month), label: 'Leaves'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
