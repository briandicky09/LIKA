import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_card.dart';
import '../../../../core/widgets/lika_image.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../authentication/presentation/providers/auth_session_provider.dart';
import '../providers/donation_provider.dart';

/// Mobile-first Donation screen replacing rigid 2.9 aspect-ratio grid with Wrap pills,
/// AppBottomSheet payment picker, and AppDialog confirmations.
class DonationScreen extends ConsumerStatefulWidget {
  const DonationScreen({super.key});

  @override
  ConsumerState<DonationScreen> createState() => _DonationScreenState();
}

class _DonationScreenState extends ConsumerState<DonationScreen> {
  final _customCtrl = TextEditingController();
  static const List<int> _nominals = [10000, 25000, 50000, 100000, 250000];
  static const List<({String name, String desc, IconData icon})> _methods = [
    (name: 'E-wallet', desc: 'GoPay / OVO / DANA', icon: LucideIcons.wallet),
    (name: 'QRIS', desc: 'Scan QR Nasional', icon: Icons.qr_code_2_rounded),
    (name: 'Transfer Bank', desc: 'VA Bank Lokal', icon: LucideIcons.landmark),
  ];

  @override
  void dispose() {
    _customCtrl.dispose();
    super.dispose();
  }

  void _openAllMethodsSheet(String currentMethod) {
    AppBottomSheet.show<void>(
      context,
      title: 'Pilih Metode Simulasi Donasi',
      subtitle: 'Semua transaksi dicatat secara offline di perangkat',
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: _methods
            .map(
              (m) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: LikaCard(
                  borderColor: currentMethod == m.name
                      ? AppColors.primaryBright
                      : AppColors.borderHairline,
                  onTap: () {
                    ref.read(donationProvider.notifier).selectMethod(m.name);
                    Navigator.of(ctx).pop();
                  },
                  child: Row(
                    children: [
                      Icon(m.icon, color: AppColors.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m.name, style: AppTypography.label),
                            Text(m.desc, style: AppTypography.caption),
                          ],
                        ),
                      ),
                      Icon(
                        currentMethod == m.name
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: currentMethod == m.name
                            ? AppColors.primary
                            : AppColors.inkMuted,
                      ),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Future<void> _submit() async {
    final state = ref.read(donationProvider);
    final rawCustom = _customCtrl.text.trim();
    int amount = state.selectedNominal;

    if (rawCustom.isNotEmpty) {
      final parsed = int.tryParse(rawCustom.replaceAll(RegExp(r'[^0-9]'), ''));
      if (parsed == null || parsed < DonationNotifier.minDonationAmount) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Nominal donasi minimal ${CurrencyFormatter.formatRp(DonationNotifier.minDonationAmount)}.',
            ),
          ),
        );
        return;
      }
      amount = parsed;
    }

    final confirmed = await AppDialog.confirm(
      context,
      title: 'Konfirmasi Donasi Simulasi',
      message:
          'Salurkan donasi simulasi offline sebesar ${CurrencyFormatter.formatRp(amount)} via ${state.selectedMethod}${state.anonymous ? ' (Anonim)' : ''}?',
      confirmLabel: 'Lanjutkan',
      icon: LucideIcons.handHeart,
    );
    if (!confirmed) return;

    final userName =
        ref.read(authSessionProvider).user?.name ?? 'Sobat Agro';
    final ok = await ref
        .read(donationProvider.notifier)
        .donate(amount, donorName: userName);
    if (!ok) return;

    _customCtrl.clear();
    if (!mounted) return;
    await AppDialog.info(
      context,
      title: 'Terima Kasih Sobat Agro!',
      message:
          'Simulasi donasi offline sebesar ${CurrencyFormatter.formatRp(amount)} melalui ${state.selectedMethod} berhasil dicatat di perangkat.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(donationProvider);
    final animDuration = AppMotion.durationOrZero(context, AppMotion.fast);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Donasi Petani Apel'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const LikaAssetImage(
                  asset: AppAssets.donasiOrchard,
                  aspectRatio: 16 / 9,
                  borderRadius: 20,
                ),
                const SizedBox(height: 14),

                LikaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const StatusBadge(
                        label: 'SIMULASI DONASI OFFLINE',
                        backgroundColor: AppColors.tileGreenBg,
                        textColor: AppColors.primary,
                      ),
                      const SizedBox(height: 10),
                      Text(state.title, style: AppTypography.headingMd),
                      const SizedBox(height: 8),
                      Text(state.description, style: AppTypography.bodySm),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              CurrencyFormatter.formatRp(state.raisedAmount),
                              style: AppTypography.headingSm.copyWith(
                                color: AppColors.accentBrown,
                              ),
                            ),
                          ),
                          Text(
                            'Target: Rp 20jt',
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: AppRadii.pillRadius,
                        child: LinearProgressIndicator(
                          value: state.progressRatio,
                          minHeight: 8,
                          backgroundColor: AppColors.surfaceMuted,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primaryBright,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${state.percentCollected}% Terkumpul',
                          style: AppTypography.caption.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Text('Pilih Nominal Donasi', style: AppTypography.headingSm),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _nominals.map((amount) {
                    final selected = state.selectedNominal == amount &&
                        _customCtrl.text.isEmpty;
                    return InkWell(
                      onTap: () {
                        _customCtrl.clear();
                        ref.read(donationProvider.notifier).selectNominal(amount);
                      },
                      borderRadius: AppRadii.pillRadius,
                      child: AnimatedContainer(
                        duration: animDuration,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primary : AppColors.surface,
                          borderRadius: AppRadii.pillRadius,
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : AppColors.borderSubtle,
                          ),
                        ),
                        child: Text(
                          CurrencyFormatter.formatRpCompact(amount),
                          style: AppTypography.label.copyWith(
                            fontSize: 13.5,
                            color:
                                selected ? Colors.white : AppColors.inkPrimary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: _customCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Masukkan nominal lain (min. Rp 5.000)',
                    prefixText: 'Rp  ',
                    prefixStyle: AppTypography.label,
                    fillColor: AppColors.surface,
                  ),
                ),
                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Metode Pembayaran',
                        style: AppTypography.headingSm,
                      ),
                    ),
                    LikaButton(
                      label: 'Lihat Semua',
                      variant: LikaButtonVariant.text,
                      size: LikaButtonSize.compact,
                      isFullWidth: false,
                      onPressed: () =>
                          _openAllMethodsSheet(state.selectedMethod),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: _methods.map((m) {
                    final selected = state.selectedMethod == m.name;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: LikaCard(
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 8,
                          ),
                          borderColor: selected
                              ? AppColors.primaryBright
                              : AppColors.borderHairline,
                          color: selected
                              ? AppColors.tileGreenBg
                              : AppColors.surface,
                          onTap: () => ref
                              .read(donationProvider.notifier)
                              .selectMethod(m.name),
                          child: Column(
                            children: [
                              Icon(m.icon, color: AppColors.primary, size: 22),
                              const SizedBox(height: 6),
                              Text(
                                m.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.inkPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),

                LikaCard(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Tampilkan nama saya',
                          style: AppTypography.bodyMd,
                        ),
                        activeThumbColor: AppColors.accentOrange,
                        value: state.showName,
                        onChanged: (v) =>
                            ref.read(donationProvider.notifier).setShowName(v),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Donasi sebagai anonim',
                          style: AppTypography.bodyMd,
                        ),
                        activeThumbColor: AppColors.primaryBright,
                        value: state.anonymous,
                        onChanged: (v) =>
                            ref.read(donationProvider.notifier).setAnonymous(v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                SafeArea(
                  top: false,
                  child: LikaButton(
                    label: 'Donasi Sekarang (Simulasi)',
                    isPill: true,
                    onPressed: _submit,
                  ),
                ),

                if (state.history.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  Text('Riwayat Donasi Simulasi', style: AppTypography.headingSm),
                  const SizedBox(height: 10),
                  ...state.history.take(5).map(
                        (h) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: LikaCard(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                const Icon(
                                  LucideIcons.heartHandshake,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        h.donorLabel,
                                        style: AppTypography.label,
                                      ),
                                      Text(
                                        '${h.method} • ${h.timeLabel}',
                                        style: AppTypography.caption,
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  CurrencyFormatter.formatRp(h.amount),
                                  style: AppTypography.label.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
