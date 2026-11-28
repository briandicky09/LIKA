import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_image.dart';
import '../../../../core/widgets/lika_logo.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../authentication/presentation/providers/auth_session_provider.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.title,
    required this.description,
    required this.badge,
    required this.asset,
    required this.icon,
  });

  final String title;
  final String description;
  final String badge;
  final String asset;
  final IconData icon;
}

const List<_OnboardingSlide> _slides = [
  _OnboardingSlide(
    title: 'Layanan Interaktif Kusuma Agro',
    description:
        'Platform digital dari Desa Bumiaji yang menghadirkan solusi modern untuk agrowisata apel Batu dan pemberdayaan UMKM petani lokal.',
    badge: 'EKOSISTEM AGROWISATA',
    asset: AppAssets.paketApelHero,
    icon: LucideIcons.sprout,
  ),
  _OnboardingSlide(
    title: 'Petik Apel & Wisata Kebun',
    description:
        'Temukan kebun apel organik terbaik di Kota Batu & Malang, klaim paket promo keluarga, dan pesan tiket langsung tanpa antre.',
    badge: 'JELAJAH KEBUN',
    asset: AppAssets.kebunCakka,
    icon: LucideIcons.trees,
  ),
  _OnboardingSlide(
    title: 'Pasar Rakyat Hasil Bumi Segar',
    description:
        'Belanja apel Batu, stroberi, dan sayur organik langsung dari kebun petani dengan pelacakan status pesanan offline-ready.',
    badge: 'PANEN SEGAR',
    asset: AppAssets.marketApel,
    icon: LucideIcons.shoppingBasket,
  ),
  _OnboardingSlide(
    title: 'Mainkan Game & Tangkap Apelmon',
    description:
        'Jelajahi kebun sambil mengumpulkan Apelmon, tingkatkan levelmu, dan tukarkan XP menjadi voucher wisata serta belanja!',
    badge: 'GAMIFIKASI SERU',
    asset: AppAssets.gameOrchardBg,
    icon: LucideIcons.gamepad2,
  ),
  _OnboardingSlide(
    title: 'Dukung Petani Apel Lokal',
    description:
        'Ikut serta dalam program donasi peremajaan bibit dan pupuk organik agar agrowisata Malang Raya terus lestari.',
    badge: 'PEDULI PETANI',
    asset: AppAssets.donasiOrchard,
    icon: LucideIcons.handHeart,
  ),
];

/// Responsive, scrollable multi-step onboarding optimized for 320dp–tablet viewports.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _controller = PageController();
  int _pageIndex = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(authSessionProvider.notifier).completeOnboarding();
    if (!mounted) return;
    context.go(RoutePaths.welcome);
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _pageIndex == _slides.length - 1;
    final animDuration = AppMotion.durationOrZero(context, AppMotion.normal);
    final screenH = MediaQuery.sizeOf(context).height;
    final maxHeroHeight = (screenH * 0.34).clamp(150.0, 260.0);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: ResponsiveContent(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              // Compact top bar with symbol mark + step counter + skip
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 12, 4),
                child: Row(
                  children: [
                    const LikaLogo(variant: LikaLogoVariant.symbol, height: 32),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.tileGreenBg,
                        borderRadius: AppRadii.pillRadius,
                      ),
                      child: Text(
                        '${_pageIndex + 1} / ${_slides.length}',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _finish,
                      child: Text(
                        'Lewati',
                        style: AppTypography.label.copyWith(
                          color: AppColors.primary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Scrollable Slide Body prevents overflow on 320x568 & landscape
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _pageIndex = i),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 24,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                constraints: BoxConstraints(
                                  maxHeight: maxHeroHeight,
                                  maxWidth: 360,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: AppColors.borderHairline,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.08),
                                      blurRadius: 18,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Stack(
                                  children: [
                                    LikaAssetImage(
                                      asset: slide.asset,
                                      width: double.infinity,
                                      height: maxHeroHeight,
                                      borderRadius: 24,
                                    ),
                                    Positioned(
                                      left: 12,
                                      bottom: 12,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.surface
                                              .withValues(alpha: 0.94),
                                          borderRadius: AppRadii.pillRadius,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              slide.icon,
                                              size: 14,
                                              color: AppColors.primary,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              slide.badge,
                                              style: AppTypography.caption
                                                  .copyWith(
                                                color: AppColors.primary,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 10,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 22),
                              Text(
                                slide.title,
                                textAlign: TextAlign.center,
                                style: AppTypography.headingLg,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                slide.description,
                                textAlign: TextAlign.center,
                                style: AppTypography.bodySm.copyWith(
                                  height: 1.55,
                                  color: AppColors.inkSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Bottom Pager Dots & One-Handed Navigation Controls
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_slides.length, (i) {
                        final active = i == _pageIndex;
                        return AnimatedContainer(
                          duration: animDuration,
                          curve: AppMotion.easeOut,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          height: 7,
                          width: active ? 24 : 7,
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.primary
                                : AppColors.borderSubtle,
                            borderRadius: AppRadii.pillRadius,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        if (_pageIndex > 0) ...[
                          Expanded(
                            child: LikaButton(
                              label: 'Kembali',
                              variant: LikaButtonVariant.outline,
                              onPressed: () => _controller.previousPage(
                                duration: animDuration,
                                curve: AppMotion.easeOut,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          flex: 2,
                          child: LikaButton(
                            label: isLast ? 'Mulai Sekarang' : 'Lanjut',
                            variant: LikaButtonVariant.primarySolid,
                            onPressed: () {
                              if (isLast) {
                                _finish();
                              } else {
                                _controller.nextPage(
                                  duration: animDuration,
                                  curve: AppMotion.easeOut,
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
