import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_card.dart';
import '../providers/donation_provider.dart';

/// Donation screen matching Figma node 4:2354 ("Donasi Petani Apel").
class DonationScreen extends ConsumerStatefulWidget {
  const DonationScreen({super.key});

  @override
  ConsumerState<DonationScreen> createState() => _DonationScreenState();
}

class _DonationScreenState extends ConsumerState<DonationScreen> {
  final _customCtrl = TextEditingController();
  static const List<int> _nominals = [10000, 25000, 50000, 100000];
  static const List<({String name, IconData icon})> _methods = [
    (name: 'E-wallet', icon: LucideIcons.wallet),
    (name: 'QRIS', icon: Icons.qr_code_2_rounded),
    (name: 'Transfer Bank', icon: LucideIcons.landmark),
  ];

  @override
  void dispose() {
    _customCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final customAmount = int.tryParse(
      _customCtrl.text.replaceAll(RegExp(r'[^0-9]'), ''),
    );
    final state = ref.read(donationProvider);
    final amount =
        (customAmount != null && customAmount > 0) ? customAmount : state.selectedNominal;

    await ref.read(donationProvider.notifier).donate(amount);
    _customCtrl.clear();

    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Terima Kasih Sobat Agro!'),
        content: Text(
          'Donasi sebesar ${CurrencyFormatter.formatRp(amount)} melalui ${state.selectedMethod} berhasil disalurkan untuk petani apel Batu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(donationProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: Column(
          children: [
            Text('Donasi Petani Apel', style: AppTypography.headingMd),
            Text(
              'Dukung petani apel di Batu, Malang',
              style: AppTypography.caption,
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              AppAssets.donasiOrchard,
              height: 175,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 14),

          LikaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(state.title, style: AppTypography.headingMd),
                const SizedBox(height: 8),
                Text(state.description, style: AppTypography.bodySm),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      CurrencyFormatter.formatRp(state.raisedAmount),
                      style: AppTypography.headingSm.copyWith(
                        color: AppColors.accentBrown,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Target: Rp 20jt',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: state.progressRatio,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFE7EAE8),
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
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.9,
            children: _nominals.map((amount) {
              final selected =
                  state.selectedNominal == amount && _customCtrl.text.isEmpty;
              return InkWell(
                onTap: () {
                  _customCtrl.clear();
                  ref.read(donationProvider.notifier).selectNominal(amount);
                },
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: selected ? AppColors.bannerGradient : null,
                    color: selected ? null : AppColors.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: selected
                          ? Colors.transparent
                          : AppColors.borderHairline,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      CurrencyFormatter.formatRpCompact(amount),
                      style: AppTypography.headingSm.copyWith(
                        fontSize: 15,
                        color: selected ? Colors.white : AppColors.inkPrimary,
                      ),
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
              hintText: 'Masukkan nominal lain',
              prefixText: 'Rp  ',
              prefixStyle: AppTypography.label,
              fillColor: const Color(0xFFEAECEB),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(999),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(999),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 22),

          Row(
            children: [
              Text('Metode Pembayaran', style: AppTypography.headingSm),
              const Spacer(),
              Text(
                'Lihat Semua',
                style: AppTypography.label.copyWith(
                  color: AppColors.accentBrown,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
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
                    color: selected ? AppColors.tileGreenBg : AppColors.surface,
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
          const SizedBox(height: 16),

          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Tampilkan nama saya', style: AppTypography.bodyMd),
            activeThumbColor: AppColors.accentOrange,
            value: state.showName,
            onChanged: (v) =>
                ref.read(donationProvider.notifier).setShowName(v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Donasi sebagai anonim', style: AppTypography.bodyMd),
            activeThumbColor: AppColors.primaryBright,
            value: state.anonymous,
            onChanged: (v) =>
                ref.read(donationProvider.notifier).setAnonymous(v),
          ),
          const SizedBox(height: 16),

          LikaButton(
            label: 'Donasi Sekarang',
            borderRadius: 999,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
