import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_text_field.dart';
import '../providers/auth_session_provider.dart';

/// Login screen matching Figma node 4:378 ("Selamat Datang Sobat Agro Malang").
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
    await ref.read(authSessionProvider.notifier).signIn(
          identifier: _identifierCtrl.text.trim(),
          keepSignedIn: _keepSignedIn,
        );
    if (!mounted) return;
    setState(() => _submitting = false);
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Selamat Datang\nSobat Agro Malang',
                  textAlign: TextAlign.center,
                  style: AppTypography.headingLg.copyWith(fontSize: 23),
                ),
                const SizedBox(height: 6),
                Text(
                  'Silahkan Login untuk Menjelajah!',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySm,
                ),
                const SizedBox(height: 16),
                Center(
                  child: Image.asset(
                    AppAssets.logoLika,
                    height: 135,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 20),
                LikaTextField(
                  label: 'Silahkan Masukkan Email Atau Telefon',
                  hint: 'Masukkan Email atau Telefon',
                  controller: _identifierCtrl,
                  prefixIcon: Icons.email_outlined,
                  validator: Validators.emailOrPhone,
                ),
                const SizedBox(height: 16),
                LikaTextField(
                  label: 'Kata sandi',
                  hint: 'Masukkan Password',
                  controller: _passwordCtrl,
                  prefixIcon: Icons.lock_outline_rounded,
                  obscureText: true,
                  validator: Validators.password,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Checkbox(
                      value: _keepSignedIn,
                      activeColor: AppColors.primaryBright,
                      onChanged: (v) => setState(() => _keepSignedIn = v ?? true),
                    ),
                    Text('Keep me signed in', style: AppTypography.caption),
                    const Spacer(),
                    TextButton(
                      onPressed: () => context.push(RoutePaths.forgotPassword),
                      child: Text(
                        'Forgot password',
                        style: AppTypography.label.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LikaButton(
                  label: 'Sign In',
                  isLoading: _submitting,
                  onPressed: _submit,
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: _submitting ? null : _demoLogin,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    side: const BorderSide(color: AppColors.primary),
                  ),
                  child: Text(
                    'Masuk Cepat (Akun Demo Sobat Agro)',
                    style: AppTypography.label.copyWith(color: AppColors.primary),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text('Sign In', style: AppTypography.caption),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _SocialTile(icon: Icons.g_mobiledata_rounded, onTap: _demoLogin),
                    _SocialTile(icon: Icons.facebook_rounded, onTap: _demoLogin),
                    _SocialTile(icon: Icons.apple_rounded, onTap: _demoLogin),
                    _SocialTile(icon: Icons.phone_android_rounded, onTap: _demoLogin),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Don't have an account? ", style: AppTypography.bodySm),
                    GestureDetector(
                      onTap: () => context.push(RoutePaths.register),
                      child: Text(
                        'Sign Up',
                        style: AppTypography.label.copyWith(
                          color: AppColors.primaryBright,
                          fontSize: 13,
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
    );
  }
}

class _SocialTile extends StatelessWidget {
  const _SocialTile({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 66,
        height: 46,
        decoration: BoxDecoration(
          color: AppColors.canvas,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Icon(icon, size: 26, color: AppColors.inkPrimary),
      ),
    );
  }
}

/// Register screen matching Figma node 4:429 ("Buat Akun Pengguna").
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
    await ref.read(authSessionProvider.notifier).register(
          name: _nameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
        );
    if (!mounted) return;
    setState(() => _loading = false);
    context.go(RoutePaths.registerSuccess);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(backgroundColor: AppColors.surface),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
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
                  'Mari Jelajahi dan Bermain di Platform LIKA',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySm,
                ),
                const SizedBox(height: 22),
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
                const SizedBox(height: 24),
                LikaButton(
                  label: 'Continue',
                  isLoading: _loading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 18),
                Text(
                  'By using Lika, you agree to the\nTerms and Privacy Policy.',
                  textAlign: TextAlign.center,
                  style: AppTypography.caption,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Account created confirmation matching Figma node 4:2212 ("Successfully").
class RegisterSuccessScreen extends StatelessWidget {
  const RegisterSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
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
              ),
              const SizedBox(height: 24),
              Text(
                'Akun Berhasil Dibuat!',
                style: AppTypography.headingLg,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Selamat datang di platform agrowisata LIKA. Jelajahi kebun, belanja hasil panen segar, dan tangkap Apelmon!',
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

/// Forgot Password screen matching Figma node 4:444.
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
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _StepProgressBar(currentStep: 1),
                const SizedBox(height: 24),
                Text(
                  'Masukkan email akun LIKA kamu untuk menerima kode verifikasi reset kata sandi.',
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
                  label: 'Kirim',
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
    );
  }
}

/// Email OTP verification screen matching Figma node 4:457.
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
    final email =
        ref.watch(authSessionProvider).pendingResetEmail ?? 'email kamu';
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Verifikasi Email'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _StepProgressBar(currentStep: 2),
              const SizedBox(height: 24),
              Text(
                'Masukkan 4 digit kode keamanan yang kami kirim ke $email.',
                style: AppTypography.bodySm,
              ),
              const SizedBox(height: 20),
              LikaTextField(
                label: 'Kode Verifikasi',
                hint: 'Contoh: 1234',
                controller: _otpCtrl,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.pin_outlined,
              ),
              const SizedBox(height: 24),
              LikaButton(
                label: 'Konfirmasi Email',
                onPressed: () {
                  if (_otpCtrl.text.trim().length < 4) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Masukkan minimal 4 digit kode OTP'),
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
    );
  }
}

/// Create New Password screen matching Figma node 4:473.
class CreatePasswordScreen extends StatefulWidget {
  const CreatePasswordScreen({super.key});

  @override
  State<CreatePasswordScreen> createState() => _CreatePasswordScreenState();
}

class _CreatePasswordScreenState extends State<CreatePasswordScreen> {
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
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Buat Kata Sandi Baru'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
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
                  onPressed: () {
                    if (!(_formKey.currentState?.validate() ?? false)) return;
                    if (_passCtrl.text != _confirmCtrl.text) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Konfirmasi kata sandi belum sama'),
                        ),
                      );
                      return;
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Kata sandi berhasil diperbarui!'),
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
