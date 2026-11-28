import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_card.dart';
import '../../../../core/widgets/lika_logo.dart';
import '../../../../core/widgets/lika_text_field.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../providers/auth_session_provider.dart';

/// Mobile-first Login screen with keyboard-safe scroll, LIKA branding, and easy Sign Up discovery.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _keepSignedIn = true;
  bool _submitting = false;

  @override
  void dispose() {
    _identifierCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    final result = await ref.read(authSessionProvider.notifier).signIn(
          identifier: _identifierCtrl.text.trim(),
          password: _passwordCtrl.text,
          keepSignedIn: _keepSignedIn,
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? 'Login gagal. Periksa data kamu.'),
        ),
      );
      return;
    }
    context.go(RoutePaths.beranda);
  }

  Future<void> _demoLogin() async {
    setState(() => _submitting = true);
    await ref.read(authSessionProvider.notifier).signIn(
          identifier: 'sobat.agro@lika.id',
          keepSignedIn: true,
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    context.go(RoutePaths.beranda);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(RoutePaths.welcome);
            }
          },
        ),
        title: const Text('Masuk Akun'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: ResponsiveContent(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(
                    child: LikaLogo(
                      variant: LikaLogoVariant.horizontal,
                      height: 44,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Selamat Datang Sobat Agro Malang',
                    textAlign: TextAlign.center,
                    style: AppTypography.headingLg,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Masuk untuk memesan tiket kebun, belanja Pasar Rakyat, dan pantau pesanan.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySm,
                  ),
                  const SizedBox(height: 22),
                  LikaTextField(
                    label: 'Email atau Nomor Telepon',
                    hint: 'Masukkan Email atau Telefon',
                    controller: _identifierCtrl,
                    prefixIcon: Icons.email_outlined,
                    validator: Validators.emailOrPhone,
                  ),
                  const SizedBox(height: 14),
                  LikaTextField(
                    label: 'Kata Sandi',
                    hint: 'Masukkan Password',
                    controller: _passwordCtrl,
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: true,
                    validator: Validators.password,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: _keepSignedIn,
                            activeColor: AppColors.primary,
                            onChanged: (v) =>
                                setState(() => _keepSignedIn = v ?? true),
                          ),
                          GestureDetector(
                            onTap: () =>
                                setState(() => _keepSignedIn = !_keepSignedIn),
                            child: Text(
                              'Keep me signed in',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.inkPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      LikaButton(
                        label: 'Lupa kata sandi?',
                        variant: LikaButtonVariant.text,
                        size: LikaButtonSize.compact,
                        isFullWidth: false,
                        onPressed: () =>
                            context.push(RoutePaths.forgotPassword),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  LikaButton(
                    label: 'Sign In',
                    isLoading: _submitting,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 10),
                  LikaButton(
                    label: 'Masuk Cepat (Akun Demo Sobat Agro)',
                    variant: LikaButtonVariant.outline,
                    onPressed: _submitting ? null : _demoLogin,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'Masuk Cepat Demo',
                          style: AppTypography.caption,
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    alignment: WrapAlignment.spaceEvenly,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      LikaSocialAuthButton(
                        icon: Icons.g_mobiledata_rounded,
                        label: 'Google',
                        onTap: _submitting ? null : _demoLogin,
                      ),
                      LikaSocialAuthButton(
                        icon: Icons.facebook_rounded,
                        label: 'Facebook',
                        onTap: _submitting ? null : _demoLogin,
                      ),
                      LikaSocialAuthButton(
                        icon: Icons.apple_rounded,
                        label: 'Apple',
                        onTap: _submitting ? null : _demoLogin,
                      ),
                      LikaSocialAuthButton(
                        icon: Icons.phone_android_rounded,
                        label: 'Demo HP',
                        onTap: _submitting ? null : _demoLogin,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('Belum punya akun? ', style: AppTypography.bodySm),
                      LikaButton(
                        label: 'Daftar Akun',
                        variant: LikaButtonVariant.text,
                        size: LikaButtonSize.compact,
                        isFullWidth: false,
                        onPressed: () => context.push(RoutePaths.register),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Mobile-first Register screen with local validation & AppBottomSheet terms modal.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_passCtrl.text != _confirmCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Konfirmasi kata sandi tidak cocok')),
      );
      return;
    }
    setState(() => _loading = true);
    final result = await ref.read(authSessionProvider.notifier).register(
          name: _nameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          password: _passCtrl.text,
        );
    if (!mounted) return;
    setState(() => _loading = false);
    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? 'Pendaftaran gagal.'),
        ),
      );
      return;
    }
    context.go(RoutePaths.registerSuccess);
  }

  void _showTermsSheet() {
    AppBottomSheet.show<void>(
      context,
      title: 'Syarat & Kebijakan Privasi LIKA',
      subtitle: 'Penyimpanan Data Lokal Offline',
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'LIKA Mobile berjalan dalam mode offline-first untuk demonstrasi ekosistem agrowisata Desa Bumiaji & Kota Batu. Data akun, keranjang, pesanan, donasi, dan progres game disimpan secara lokal di perangkat Anda melalui SharedPreferences dan tidak dikirim ke server eksternal.',
            style: AppTypography.bodySm.copyWith(height: 1.55),
          ),
          const SizedBox(height: 18),
          LikaButton(
            label: 'Saya Mengerti',
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Daftar Akun'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: ResponsiveContent(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Buat Akun Pengguna',
                    textAlign: TextAlign.center,
                    style: AppTypography.headingLg,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Mari jelajahi kebun dan dukung UMKM petani di platform LIKA.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySm,
                  ),
                  const SizedBox(height: 20),
                  LikaTextField(
                    label: 'Nama Lengkap',
                    hint: 'Contoh: Budi Santoso',
                    controller: _nameCtrl,
                    prefixIcon: Icons.person_outline_rounded,
                    validator: (v) =>
                        Validators.requiredField(v, label: 'Nama lengkap'),
                  ),
                  const SizedBox(height: 14),
                  LikaTextField(
                    label: 'Email',
                    hint: 'nama@email.com',
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.email_outlined,
                    validator: Validators.email,
                  ),
                  const SizedBox(height: 14),
                  LikaTextField(
                    label: 'Nomor Telepon',
                    hint: '08xxxxxxxxxx',
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    prefixIcon: Icons.phone_outlined,
                    validator: (v) =>
                        Validators.requiredField(v, label: 'Nomor telepon'),
                  ),
                  const SizedBox(height: 14),
                  LikaTextField(
                    label: 'Kata Sandi',
                    hint: 'Minimal 6 karakter',
                    controller: _passCtrl,
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: true,
                    validator: Validators.password,
                  ),
                  const SizedBox(height: 14),
                  LikaTextField(
                    label: 'Konfirmasi Kata Sandi',
                    hint: 'Ulangi kata sandi',
                    controller: _confirmCtrl,
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: true,
                    validator: Validators.password,
                  ),
                  const SizedBox(height: 20),
                  LikaButton(
                    label: 'Buat Akun Sekarang',
                    isLoading: _loading,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: LikaButton(
                      label: 'Lihat Syarat & Kebijakan Privasi',
                      variant: LikaButtonVariant.text,
                      size: LikaButtonSize.compact,
                      isFullWidth: false,
                      onPressed: _showTermsSheet,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('Sudah punya akun? ', style: AppTypography.bodySm),
                      LikaButton(
                        label: 'Sign In',
                        variant: LikaButtonVariant.text,
                        size: LikaButtonSize.compact,
                        isFullWidth: false,
                        onPressed: () => context.go(RoutePaths.login),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Account created confirmation screen.
class RegisterSuccessScreen extends StatelessWidget {
  const RegisterSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reduceMotion = AppMotion.reduceMotion(context);
    final badge = Container(
      width: 96,
      height: 96,
      decoration: const BoxDecoration(
        color: AppColors.tileGreenBg,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.check_circle_rounded,
        size: 56,
        color: AppColors.primaryBright,
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ResponsiveContent(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              reduceMotion
                  ? badge
                  : TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.72, end: 1.0),
                      duration: AppMotion.entrance,
                      curve: AppMotion.emphasized,
                      builder: (context, scale, child) =>
                          Transform.scale(scale: scale, child: child),
                      child: badge,
                    ),
              const SizedBox(height: 24),
              Text(
                'Akun Berhasil Dibuat!',
                style: AppTypography.headingLg,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Akun lokal kamu sudah aktif dan tersimpan di perangkat. Jelajahi kebun, belanja hasil panen segar, dan tangkap Apelmon!',
                style: AppTypography.bodySm,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              LikaButton(
                label: 'Masuk ke Beranda',
                onPressed: () => context.go(RoutePaths.beranda),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Forgot Password screen (simulated offline demo flow).
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Lupa Kata Sandi'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: ResponsiveContent(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _StepProgressBar(currentStep: 1),
                  const SizedBox(height: 20),
                  LikaCard(
                    color: AppColors.tileGreenBg,
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      'Mode Simulasi Offline: Tidak ada email asli yang dikirim. Kode verifikasi lokal akan ditampilkan di langkah berikutnya.',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Masukkan email akun LIKA kamu untuk memulai simulasi reset kata sandi lokal.',
                    style: AppTypography.bodySm,
                  ),
                  const SizedBox(height: 20),
                  LikaTextField(
                    label: 'Email Terdaftar',
                    hint: 'nama@email.com',
                    controller: _emailCtrl,
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                  ),
                  const SizedBox(height: 24),
                  LikaButton(
                    label: 'Lanjutkan Verifikasi',
                    onPressed: () {
                      if (!(_formKey.currentState?.validate() ?? false)) return;
                      ref
                          .read(authSessionProvider.notifier)
                          .setPendingResetEmail(_emailCtrl.text.trim());
                      context.push(RoutePaths.verifyEmail);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Email OTP simulation screen.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  final _otpCtrl = TextEditingController();

  @override
  void dispose() {
    _otpCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authSessionProvider);
    final email = auth.pendingResetEmail;

    if (email == null || email.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Verifikasi Email')),
        body: ResponsiveContent(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Sesi reset kata sandi belum dimulai.',
                style: AppTypography.headingSm,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              LikaButton(
                label: 'Kembali ke Lupa Kata Sandi',
                onPressed: () => context.go(RoutePaths.forgotPassword),
              ),
            ],
          ),
        ),
      );
    }

    final demoCode = auth.pendingOtpCode ?? AuthSessionNotifier.demoOtpCode;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Verifikasi Simulasi'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _StepProgressBar(currentStep: 2),
                const SizedBox(height: 20),
                LikaCard(
                  color: AppColors.tileGreenBg,
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kode Simulasi Offline ($email)',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Kode demo: $demoCode',
                              style: AppTypography.headingSm.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      LikaButton(
                        label: 'Isi Kode',
                        variant: LikaButtonVariant.secondary,
                        size: LikaButtonSize.compact,
                        isFullWidth: false,
                        onPressed: () =>
                            setState(() => _otpCtrl.text = demoCode),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                LikaTextField(
                  label: 'Kode Verifikasi 4 Digit',
                  hint: 'Masukkan $demoCode',
                  controller: _otpCtrl,
                  keyboardType: TextInputType.number,
                  prefixIcon: Icons.pin_outlined,
                ),
                const SizedBox(height: 24),
                LikaButton(
                  label: 'Konfirmasi Kode',
                  onPressed: () {
                    final ok = ref
                        .read(authSessionProvider.notifier)
                        .verifyOtp(_otpCtrl.text);
                    if (!ok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Kode verifikasi salah. Gunakan kode simulasi $demoCode.',
                          ),
                        ),
                      );
                      return;
                    }
                    context.push(RoutePaths.createPassword);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Create New Password screen.
class CreatePasswordScreen extends ConsumerStatefulWidget {
  const CreatePasswordScreen({super.key});

  @override
  ConsumerState<CreatePasswordScreen> createState() =>
      _CreatePasswordScreenState();
}

class _CreatePasswordScreenState extends ConsumerState<CreatePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  @override
  void dispose() {
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authSessionProvider);
    if (!auth.otpVerified || auth.pendingResetEmail == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Buat Kata Sandi Baru')),
        body: ResponsiveContent(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Selesaikan verifikasi kode simulasi terlebih dahulu.',
                style: AppTypography.headingSm,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              LikaButton(
                label: 'Kembali ke Login',
                onPressed: () => context.go(RoutePaths.login),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Buat Kata Sandi Baru'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: ResponsiveContent(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _StepProgressBar(currentStep: 3),
                  const SizedBox(height: 24),
                  LikaTextField(
                    label: 'Kata Sandi Baru',
                    hint: 'Minimal 6 karakter',
                    controller: _passCtrl,
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: true,
                    validator: Validators.password,
                  ),
                  const SizedBox(height: 16),
                  LikaTextField(
                    label: 'Konfirmasi Kata Sandi',
                    hint: 'Ulangi kata sandi baru',
                    controller: _confirmCtrl,
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: true,
                    validator: Validators.password,
                  ),
                  const SizedBox(height: 24),
                  LikaButton(
                    label: 'Simpan Kata Sandi',
                    onPressed: () async {
                      if (!(_formKey.currentState?.validate() ?? false)) return;
                      if (_passCtrl.text != _confirmCtrl.text) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Konfirmasi kata sandi belum sama'),
                          ),
                        );
                        return;
                      }
                      await ref
                          .read(authSessionProvider.notifier)
                          .resetPassword(_passCtrl.text);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Kata sandi lokal berhasil diperbarui! Silakan masuk.',
                          ),
                        ),
                      );
                      context.go(RoutePaths.login);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StepProgressBar extends StatelessWidget {
  const _StepProgressBar({required this.currentStep});

  final int currentStep;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(3, (index) {
        final active = index < currentStep;
        return Expanded(
          child: Container(
            height: 5,
            margin: EdgeInsets.only(right: index < 2 ? 8 : 0),
            decoration: BoxDecoration(
              color: active ? AppColors.primaryBright : AppColors.borderSubtle,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        );
      }),
    );
  }
}
