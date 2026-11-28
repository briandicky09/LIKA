import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_logo.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../authentication/presentation/providers/auth_session_provider.dart';

/// Clean mobile-first Welcome screen featuring LIKA's SVG brand mark and clear Sign Up / Sign In CTAs.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenH = MediaQuery.sizeOf(context).height;
    final isCompactH = screenH < 640;
    final logoSize = isCompactH
        ? (screenH * 0.18).clamp(96.0, 128.0)
        : (screenH * 0.22).clamp(132.0, 200.0);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Stack(
        children: [
          const Positioned.fill(
            child: LikaBrandPattern(color: AppColors.primary),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: EdgeInsets.symmetric(vertical: isCompactH ? 10 : 16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - (isCompactH ? 20 : 32),
                  ),
                  child: ResponsiveContent(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(top: isCompactH ? 2 : 8),
                          child: const StatusBadge(
                            label: 'Agrowisata & Pasar Petani Batu',
                            icon: LucideIcons.leaf,
                            backgroundColor: AppColors.tileGreenBg,
                            textColor: AppColors.primary,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: isCompactH ? 10 : 18,
                          ),
                          child: Column(
                            children: [
                              LikaLogo(
                                variant: LikaLogoVariant.vertical,
                                height: logoSize,
                              ),
                              SizedBox(height: isCompactH ? 10 : 14),
                              Text(
                                'Jelajahi Keindahan Kebun &\nProduk Segar Desa Bumiaji',
                                textAlign: TextAlign.center,
                                style: (isCompactH
                                        ? AppTypography.headingSm
                                        : AppTypography.headingMd)
                                    .copyWith(height: 1.3),
                              ),
                              SizedBox(height: isCompactH ? 6 : 8),
                              Text(
                                'Pesan paket petik apel, belanja hasil panen petani lokal, mainkan Apelmon, dan tanya Digro AI offline.',
                                textAlign: TextAlign.center,
                                maxLines: isCompactH ? 2 : 3,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.bodySm,
                              ),
                              if (!isCompactH) ...[
                                const SizedBox(height: 14),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  alignment: WrapAlignment.center,
                                  children: const [
                                    _FeaturePill(
                                      icon: LucideIcons.trees,
                                      label: 'Agrowisata',
                                    ),
                                    _FeaturePill(
                                      icon: LucideIcons.shoppingBasket,
                                      label: 'Pasar Rakyat',
                                    ),
                                    _FeaturePill(
                                      icon: LucideIcons.wifiOff,
                                      label: 'Mode Offline',
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            LikaButton(
                              label: 'Daftar Akun Baru',
                              variant: LikaButtonVariant.primarySolid,
                              size: isCompactH
                                  ? LikaButtonSize.regular
                                  : LikaButtonSize.large,
                              onPressed: () =>
                                  context.push(RoutePaths.register),
                            ),
                            const SizedBox(height: 8),
                            LikaButton(
                              label: 'Sign In',
                              variant: LikaButtonVariant.secondary,
                              size: isCompactH
                                  ? LikaButtonSize.regular
                                  : LikaButtonSize.large,
                              onPressed: () => context.push(RoutePaths.login),
                            ),
                            const SizedBox(height: 4),
                            TextButton(
                              onPressed: () async {
                                await ref
                                    .read(authSessionProvider.notifier)
                                    .signIn(
                                      identifier: 'sobat.agro@lika.id',
                                      keepSignedIn: true,
                                    );
                                if (context.mounted) {
                                  context.go(RoutePaths.beranda);
                                }
                              },
                              child: Text(
                                'Masuk Cepat Mode Demo Offline',
                                style: AppTypography.label.copyWith(
                                  color: AppColors.primary,
                                  decoration: TextDecoration.underline,
                                  decorationColor: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.pillRadius,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(label, style: AppTypography.caption.copyWith(
            color: AppColors.inkPrimary,
            fontWeight: FontWeight.w600,
          )),
        ],
      ),
    );
  }
}
