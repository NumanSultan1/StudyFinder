import 'package:flutter/material.dart';

class BottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({super.key, required this.selectedIndex, required this.onTap});

  static const List<IconData> _icons = [
    Icons.home,
    Icons.group,
    Icons.chat,
    Icons.person,
  ];

  static const List<String> _labels = ['Home', 'Groups', 'Chat', 'Profile'];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_icons.length, (index) {
          final bool isActive = index == selectedIndex;
          return GestureDetector(
            onTap: () => onTap(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: isActive
                  ? BoxDecoration(
                      color: const Color(0xFF6C63FF).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    )
                  : null,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_icons[index], color: isActive ? const Color(0xFF6C63FF) : Colors.grey),
                  const SizedBox(height: 4),
                  Text(
                    _labels[index],
                    style: TextStyle(fontSize: 10, color: isActive ? const Color(0xFF6C63FF) : Colors.grey),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
