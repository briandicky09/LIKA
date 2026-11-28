import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/market/presentation/providers/market_provider.dart';
import '../../features/orders/presentation/providers/orders_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Docked mobile-first 5-tab navigation shell with SafeArea & zero content overlap.
class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const List<({String label, IconData icon, IconData activeIcon})>
      _items = [
    (
      label: 'Beranda',
      icon: LucideIcons.house,
      activeIcon: Icons.home_rounded,
    ),
    (
      label: 'Jelajah',
      icon: LucideIcons.compass,
      activeIcon: LucideIcons.compass,
    ),
    (
      label: 'Pasar',
      icon: LucideIcons.shoppingBag,
      activeIcon: LucideIcons.shoppingBag,
    ),
    (
      label: 'Pesanan',
      icon: LucideIcons.receiptText,
      activeIcon: LucideIcons.receiptText,
    ),
    (
      label: 'Bisnis',
      icon: LucideIcons.store,
      activeIcon: LucideIcons.store,
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartCount = ref.watch(marketProvider).totalItems;
    final activeOrderCount = ref
        .watch(ordersProvider)
        .where((o) => o.status != OrderStatus.completed)
        .length;
    final animDuration = AppMotion.durationOrZero(context, AppMotion.fast);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.borderHairline, width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 66,
            child: Row(
              children: List.generate(_items.length, (index) {
                final item = _items[index];
                final isSelected = navigationShell.currentIndex == index;
                final badge = index == 2
                    ? cartCount
                    : (index == 3 ? activeOrderCount : 0);

                return Expanded(
                  child: InkWell(
                    onTap: () => navigationShell.goBranch(
                      index,
                      initialLocation: index == navigationShell.currentIndex,
                    ),
                    splashColor: AppColors.tileGreenBg,
                    highlightColor: Colors.transparent,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 6,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              AnimatedContainer(
                                duration: animDuration,
                                curve: AppMotion.easeOut,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.tileGreenBg
                                      : Colors.transparent,
                                  borderRadius: AppRadii.pillRadius,
                                ),
                                child: Icon(
                                  isSelected ? item.activeIcon : item.icon,
                                  size: 20,
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.inkSecondary,
                                ),
                              ),
                              if (badge > 0)
                                Positioned(
                                  right: 4,
                                  top: -2,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4.5,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.accentOrange,
                                      borderRadius: AppRadii.pillRadius,
                                      border: Border.all(
                                        color: AppColors.surface,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      badge > 9 ? '9+' : '$badge',
                                      style: AppTypography.caption.copyWith(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                        height: 1.1,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption.copyWith(
                              fontSize: 11,
                              fontWeight:
                                  isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
