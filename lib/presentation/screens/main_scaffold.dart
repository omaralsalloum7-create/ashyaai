import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainScaffold extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainScaffold({required this.navigationShell, super.key});

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  Widget _buildSelectedIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF97316).withOpacity(0.5),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Icon(icon, color: const Color(0xFFF97316), size: 28),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: _onTap,
          indicatorColor: Colors.transparent, // Disable default indicator for custom glow
          backgroundColor: const Color(0xFF1a1a1a),
          elevation: 0,
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: Colors.grey[600]),
              selectedIcon: _buildSelectedIcon(Icons.home),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.search_outlined, color: Colors.grey[600]),
              selectedIcon: _buildSelectedIcon(Icons.search),
              label: 'بحث',
            ),
            NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline_rounded, color: Colors.grey[600]),
              selectedIcon: _buildSelectedIcon(Icons.chat_bubble_rounded),
              label: 'الدردشة',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded, color: Colors.grey[600]),
              selectedIcon: _buildSelectedIcon(Icons.person),
              label: 'حسابي',
            ),
          ],
        ),
      ),
    );
  }
}
