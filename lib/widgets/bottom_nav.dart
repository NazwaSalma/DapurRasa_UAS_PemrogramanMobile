import 'package:flutter/material.dart';

typedef PageNavigator = void Function(String page);

class BottomNav extends StatelessWidget {
  final String active;
  final PageNavigator onNavigate;

  const BottomNav({super.key, required this.active, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final items = [
      _NavItem(
        id: 'home',
        label: 'Beranda',
        icon: Icons.home_outlined,
        activeIcon: Icons.home,
      ),
      _NavItem(
        id: 'kategori',
        label: 'Kategori',
        icon: Icons.grid_view_outlined,
        activeIcon: Icons.grid_view,
      ),
      _NavItem(
        id: 'resepku',
        label: 'Resepku',
        icon: Icons.menu_book_outlined,
        activeIcon: Icons.menu_book,
      ),
      _NavItem(
        id: 'favorit',
        label: 'Favorit',
        icon: Icons.favorite_border,
        activeIcon: Icons.favorite,
      ),
      _NavItem(
        id: 'profil',
        label: 'Profil',
        icon: Icons.person_outline,
        activeIcon: Icons.person,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: Color(0xFFF5F5F5), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items.map((item) {
              final isActive = active == item.id;

              Color iconColor;
              Color labelColor;

              if (isActive) {
                if (item.id == 'favorit') {
                  iconColor = const Color(0xFFf28a3f);
                  labelColor = const Color(0xFFf28a3f);
                } else if (item.id == 'resepku') {
                  iconColor = const Color(0xFFf28a3f);
                  labelColor = const Color(0xFFf28a3f);
                } else {
                  iconColor = const Color(0xFF2b8905);
                  labelColor = const Color(0xFF2b8905);
                }
              } else {
                iconColor = const Color(0xFF726d6d);
                labelColor = const Color(0xFF605a5a);
              }

              return Expanded(
                child: GestureDetector(
                  onTap: () => onNavigate(item.id),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isActive ? item.activeIcon : item.icon,
                        size: 24,
                        color: iconColor,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 10,
                          fontFamily: 'Montserrat',
                          color: labelColor,
                          fontWeight:
                              isActive ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final String id;
  final String label;
  final IconData icon;
  final IconData activeIcon;

  _NavItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}
