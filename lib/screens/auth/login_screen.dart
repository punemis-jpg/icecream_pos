import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../config/app_theme.dart';
import 'register_screen.dart';
import 'otp_screen.dart';
import '../main_scaffold.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure = true;
  bool _isPhoneMode = false;
  final _phoneCtrl = TextEditingController();
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync:this, duration:const Duration(milliseconds:900));
    _fadeAnim = CurvedAnimation(parent:_animCtrl, curve:Curves.easeOut);
    _animCtrl.forward();
  }
  @override void dispose() { _animCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final lang   = context.watch<LanguageProvider>();
    final auth   = context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: AppColors.sidebarBg,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              const SizedBox(height: 40),
              // Logo
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.caramel, AppColors.strawberry],
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(color: AppColors.caramel.withValues(alpha: 0.45), blurRadius: 20, offset: const Offset(0,8))],
                ),
                child: const Center(child: Text('🍦', style: TextStyle(fontSize: 40))),
              ),
              const SizedBox(height: 20),
              Text('Ice Cream POS', style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.white)),
              const SizedBox(height: 6),
              const Text('Enterprise Edition', style: TextStyle(color: AppColors.caramel, fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 36),
              // Card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 24)],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(lang.t('login'), style: Theme.of(context).textTheme.displaySmall),
                    const SizedBox(height: 20),
                    // Toggle: Email vs Phone
                    Row(children: [
                      _toggleBtn('Email', !_isPhoneMode, () => setState(()=>_isPhoneMode=false)),
                      const SizedBox(width: 8),
                      _toggleBtn('📱 Phone OTP', _isPhoneMode, () => setState(()=>_isPhoneMode=true)),
                    ]),
                    const SizedBox(height: 18),
                    if (!_isPhoneMode) ...[
                      _field(lang.t('email'), _emailCtrl, icon: Icons.email_outlined,
                        type: TextInputType.emailAddress,
                        validator: (v) => v!.contains('@') ? null : 'Enter valid email'),
                      const SizedBox(height: 12),
                      _field(lang.t('password'), _passCtrl, icon: Icons.lock_outline,
                        obscure: _obscure,
                        suffix: IconButton(
                          icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, size: 20),
                          onPressed: () => setState(()=>_obscure=!_obscure),
                        ),
                        validator: (v) => v!.length >= 6 ? null : 'Min 6 characters'),
                    ] else ...[
                      _field(lang.t('mobile'), _phoneCtrl, icon: Icons.phone_outlined,
                        type: TextInputType.phone,
                        prefix: const Text('+91 ', style: TextStyle(fontWeight: FontWeight.w700)),
                        validator: (v) => v!.length == 10 ? null : 'Enter 10-digit mobile'),
                    ],
                    const SizedBox(height: 6),
                    if (!_isPhoneMode)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _forgotPassword,
                          child: Text(lang.t('forgot_password'), style: const TextStyle(color: AppColors.caramel, fontSize: 12)),
                        ),
                      ),
                    const SizedBox(height: 16),
                    // Error
                    if (auth.error != null)
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: AppColors.danger.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10)),
                        child: Text(auth.error!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
                      ),
                    const SizedBox(height: 12),
                    // Submit
                    ElevatedButton(
                      onPressed: auth.isLoading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: auth.isLoading
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Text(_isPhoneMode ? 'Send OTP' : lang.t('sign_in'),
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(height: 16),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(lang.t('no_account'), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                        child: Text(lang.t('sign_up'), style: const TextStyle(color: AppColors.caramel, fontWeight: FontWeight.w700, fontSize: 13)),
                      ),
                    ]),
                  ]),
                ),
              ),
              const SizedBox(height: 24),
              // Trial note
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.caramel.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.caramel.withValues(alpha: 0.3)),
                ),
                child: Row(children: [
                  const Text('🎁 ', style: TextStyle(fontSize: 18)),
                  Expanded(child: Text('14-day FREE trial — All Pro features unlocked!',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12, fontWeight: FontWeight.w600))),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _toggleBtn(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.caramel : AppColors.vanilla,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: TextStyle(
          color: active ? Colors.white : AppColors.muted,
          fontSize: 12, fontWeight: FontWeight.w700,
        )),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {
    IconData? icon, bool obscure=false, Widget? suffix, Widget? prefix,
    TextInputType? type, String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl, obscureText: obscure, keyboardType: type,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icon != null ? Icon(icon, color: AppColors.muted, size: 20) : null,
        prefixText: prefix is Text ? (prefix).data : null,
        suffixIcon: suffix,
      ),
    );
  }

  void _forgotPassword() async {
    if (_emailCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter your email first')));
      return;
    }
    final auth = context.read<AuthProvider>();
    final ok = await auth.resetPassword(_emailCtrl.text.trim());
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? 'Reset email sent!' : 'Failed to send reset email')));
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    if (_isPhoneMode) {
      await auth.sendOTP(
        mobile: _phoneCtrl.text.trim(),
        onSent: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => OTPScreen(mobile: _phoneCtrl.text.trim()))),
        onError: (e) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e))),
      );
    } else {
      final ok = await auth.login(email: _emailCtrl.text.trim(), password: _passCtrl.text);
      if (ok && mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainScaffold()));
    }
  }
}
