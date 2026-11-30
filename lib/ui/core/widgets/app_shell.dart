import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/social_repository.dart';

/// Main 5-slot app navigation shell (Feed, Reels, Center + Drop, Circles, Profile).
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.repository,
    required this.currentIndex,
    required this.onSelectTab,
    required this.pages,
  });

  final SocialRepository repository;
  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final List<Widget> pages;

  @override
  Widget build(BuildContext context) {
    final pendingCount = repository.pendingVeilsCount;

    return Scaffold(
      extendBody: currentIndex == 1,
      body: IndexedStack(
        index: currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: currentIndex == 1
              ? Colors.black.withValues(alpha: 0.85)
              : AppColors.bgSurface,
          border: const Border(
            top: BorderSide(color: AppColors.bgCardStroke, width: 0.8),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: <Widget>[
                _NavButton(
                  icon: Icons.auto_awesome_mosaic_rounded,
                  label: 'Feed',
                  selected: currentIndex == 0,
                  badgeCount: pendingCount,
                  onTap: () => onSelectTab(0),
                ),
                _NavButton(
                  icon: Icons.play_circle_fill_rounded,
                  label: 'Reels',
                  selected: currentIndex == 1,
                  onTap: () => onSelectTab(1),
                ),
                _CenterDropButton(
                  selected: currentIndex == 2,
                  onTap: () => onSelectTab(2),
                ),
                _NavButton(
                  icon: Icons.groups_2_rounded,
                  label: 'Circles',
                  selected: currentIndex == 3,
                  onTap: () => onSelectTab(3),
                ),
                _NavButton(
                  icon: Icons.person_rounded,
                  label: 'Profile',
                  selected: currentIndex == 4,
                  onTap: () => onSelectTab(4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.textPrimary : AppColors.textMuted;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Icon(
                  icon,
                  size: 24,
                  color: selected ? AppColors.veilPurple : color,
                ),
                if (badgeCount > 0)
                  Positioned(
                    right: -8,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.neonCoral,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$badgeCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterDropButton extends StatelessWidget {
  const _CenterDropButton({
    required this.selected,
    required this.onTap,
  });

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const Key('nav_create_drop'),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 50,
        height: 44,
        decoration: BoxDecoration(
          gradient: selected ? AppColors.unlockGradient : AppColors.brandGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.neonCoral.withValues(alpha: 0.35),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(
          Icons.add_rounded,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }
}
