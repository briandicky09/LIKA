import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../authentication/presentation/providers/auth_session_provider.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.title,
    required this.description,
    required this.asset,
  });

  final String title;
  final String description;
  final String asset;
}

const List<_OnboardingSlide> _slides = [
  _OnboardingSlide(
    title: 'Layanan Interaktif Kusuma Agro',
    description:
        'Platform digital dari Desa Bumiaji yang menghadirkan solusi modern untuk UMKM apel Batu. LIKA bukan sekadar aplikasi, tapi gerakan untuk menjadikan agrowisata lebih interaktif dan berdaya.',
    asset: AppAssets.mascotLika,
  ),
  _OnboardingSlide(
    title: 'Petik Apel & Wisata Kebun',
    description:
        'Temukan kebun apel organik terbaik di Kota Batu dan Malang, klaim paket promo keluarga, dan pesan tiket langsung dari aplikasi.',
    asset: AppAssets.logoLika,
  ),
  _OnboardingSlide(
    title: 'Pasar Rakyat Hasil Bumi Segar',
    description:
        'Belanja apel Batu, stroberi, jeruk madu, dan sayur organik langsung dari petani lokal dengan pelacakan pengiriman real-time.',
    asset: AppAssets.mascotLika,
  ),
  _OnboardingSlide(
    title: 'Mainkan Game & Tangkap Apelmon',
    description:
        'Jelajahi kebun sambil mengumpulkan Apelmon, tingkatkan levelmu, dan tukarkan poin menjadi voucher wisata serta belanja!',
    asset: AppAssets.logoLika,
  ),
  _OnboardingSlide(
    title: 'Dukung Petani Apel Lokal',
    description:
        'Ikut serta dalam program donasi peremajaan bibit dan pupuk organik agar agrowisata Malang Raya terus lestari.',
    asset: AppAssets.mascotLika,
  ),
];

/// Multi-step onboarding matching Figma Splash 1 - Splash 5 frames.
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

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.splashGradient),
        child: Stack(
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: 0.16,
                child: Image.asset(
                  AppAssets.appleWatermark,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_pageIndex + 1}/${_slides.length}',
                          style: AppTypography.label.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        TextButton(
                          onPressed: _finish,
                          child: Text(
                            'Lewati',
                            style: AppTypography.label.copyWith(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: _slides.length,
                      onPageChanged: (i) => setState(() => _pageIndex = i),
                      itemBuilder: (context, index) {
                        final slide = _slides[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                slide.title,
                                textAlign: TextAlign.center,
                                style: AppTypography.headingLg.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Image.asset(
                                slide.asset,
                                height: 260,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 24),
                              Text(
                                slide.description,
                                textAlign: TextAlign.center,
                                style: AppTypography.bodySm.copyWith(
                                  color: Colors.white.withValues(alpha: 0.95),
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (i) {
                      final active = i == _pageIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 8,
                        width: active ? 24 : 8,
                        decoration: BoxDecoration(
                          color: active
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      );
                    }),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(28, 22, 28, 28),
                    child: LikaButton(
                      label: isLast ? 'Mulai Sekarang' : 'Lanjutkan',
                      variant: LikaButtonVariant.cream,
                      onPressed: () {
                        if (isLast) {
                          _finish();
                        } else {
                          _controller.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
