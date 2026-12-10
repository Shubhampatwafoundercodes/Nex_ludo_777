import 'package:flutter/material.dart';

class HomeBottomNavItem {
  final String label;
  final String iconPath;
  final IconData fallbackIcon;

  const HomeBottomNavItem({
    required this.label,
    required this.iconPath,
    required this.fallbackIcon,
  });
}

class HomeBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const HomeBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const List<HomeBottomNavItem> items = [
    HomeBottomNavItem(
      label: 'HOME',
      iconPath: 'assets/uiImage/icon/home.png',
      fallbackIcon: Icons.home_rounded,
    ),
    HomeBottomNavItem(
      label: 'TOURNAMENT',
      iconPath: 'assets/uiImage/icon/trophy.png',
      fallbackIcon: Icons.emoji_events_rounded,
    ),
    HomeBottomNavItem(
      label: 'MY ACCOUNT',
      iconPath: 'assets/uiImage/icon/people.png',
      fallbackIcon: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      margin: EdgeInsets.fromLTRB(16, 0, 16, bottomInset > 0 ? bottomInset + 4 : 12),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: const Color(0xFF536DFE).withOpacity(0.06),
            blurRadius: 15,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final isSelected = index == currentIndex;
          final item = items[index];

          return Expanded(
            child: GestureDetector(
              onTap: () => onTap(index),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF536DFE).withOpacity(0.08)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Top Accent Line Indicator for Selected Tab
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: isSelected ? 22 : 0,
                      height: 3,
                      margin: const EdgeInsets.only(bottom: 3),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF536DFE) : Colors.transparent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),

                    // Icon (Asset PNG with fallback to IconData)
                    Image.asset(
                      item.iconPath,
                      height: 22,
                      width: 22,
                      color: isSelected ? const Color(0xFF536DFE) : const Color(0xFF8E8EA9),
                      errorBuilder: (_, __, ___) => Icon(
                        item.fallbackIcon,
                        size: 22,
                        color: isSelected ? const Color(0xFF536DFE) : const Color(0xFF8E8EA9),
                      ),
                    ),

                    const SizedBox(height: 2),

                    // Label Text
                    Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isSelected ? const Color(0xFF536DFE) : const Color(0xFF8E8EA9),
                        fontSize: 10,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        fontFamily: 'Poppins',
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
