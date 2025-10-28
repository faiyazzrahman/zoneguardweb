import 'package:flutter/material.dart';

class SideNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTabSelected;

  const SideNav({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      decoration: const BoxDecoration(
        color: Color(0xFF3A7BD5),
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(height: 20),
          _buildNavItem(context, Icons.dashboard, 'Dashboard', 0, '/dashboard'),
          _buildNavItem(context, Icons.map, 'Map', 1, '/map'),
          _buildNavItem(context, Icons.add_circle_outline, 'Post', 2, '/post'),
          _buildNavItem(context, Icons.inbox, 'Inbox', 3, '/inbox'),
          _buildNavItem(context, Icons.settings, 'Settings', 4, '/settings'),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildNavItem(
      BuildContext context, IconData icon, String label, int index, String route) {
    final bool isSelected = currentIndex == index;

    return InkWell(
      onTap: () {
        onTabSelected(index);
        Navigator.pushReplacementNamed(context, route);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14.0),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.white70,
              size: 28,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
