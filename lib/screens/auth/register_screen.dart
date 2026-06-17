import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../config/app_theme.dart';
import '../main_scaffold.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey        = GlobalKey<FormState>();
  final _nameCtrl       = TextEditingController();
  final _bizCtrl        = TextEditingController();
  final _addrCtrl       = TextEditingController(); // ← shop address
  final _mobileCtrl     = TextEditingController();
  final _emailCtrl      = TextEditingController();
  final _passCtrl       = TextEditingController();
  final _confPassCtrl   = TextEditingController();
  bool _obscure         = true;
  bool _obscureConf     = true;
  bool _agreedTerms     = false;
  int _step             = 0; // 0=personal 1=business 2=account

  static const _stepLabels = ['Personal', 'Business', 'Account'];

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.sidebarBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context)),
        title: const Text('Create Account',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(children: [

            // Step indicator
            Row(children: List.generate(3, (i) => Expanded(child: Column(children: [
              Container(
                height: 4,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: i <= _step ? AppColors.caramel : Colors.white24,
                  borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 4),
              Text(_stepLabels[i],
                style: TextStyle(
                  fontSize: 9, fontWeight: FontWeight.w700,
                  color: i <= _step ? AppColors.caramel : Colors.white38)),
            ])))),
            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2), blurRadius: 24)],
              ),
              child: Form(
                key: _formKey,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                  Text(
                    _step == 0 ? 'Personal Details'
                      : _step == 1 ? 'Business Info'
                      : 'Create Account',
                    style: Theme.of(context).textTheme.displaySmall),
                  Text(
                    _step == 0 ? 'Tell us about yourself'
                      : _step == 1 ? 'Your business details'
                      : 'Set up your login',
                    style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                  const SizedBox(height: 22),

                  // ── Step 0: Personal ──────────────────────
                  if (_step == 0) ...[
                    _field(lang.t('name'), _nameCtrl,
                      icon: Icons.person_outline,
                      validator: (v) => v!.length >= 2 ? null : 'Enter your name'),
                    const SizedBox(height: 12),
                    _field(lang.t('mobile'), _mobileCtrl,
                      icon: Icons.phone_outlined,
                      type: TextInputType.phone, prefixText: '+91 ',
                      validator: (v) => v!.length == 10 ? null : '10-digit number required'),
                  ]

                  // ── Step 1: Business ──────────────────────
                  else if (_step == 1) ...[
                    _field(lang.t('business_name'), _bizCtrl,
                      icon: Icons.store_outlined,
                      validator: (v) => v!.length >= 2 ? null : 'Enter business name'),
                    const SizedBox(height: 12),
                    // Shop address — shown on invoice
                    _field('Shop Address', _addrCtrl,
                      icon: Icons.location_on_outlined,
                      maxLines: 2,
                      hint: 'e.g. 12, MG Road, Pune - 411001',
                      validator: (v) => v!.length >= 5
                          ? null : 'Enter your full shop address (shown on bills)'),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Business Type',
                        prefixIcon: Icon(Icons.category_outlined, size: 20)),
                      items: [
                        'Ice Cream Parlour', 'Café', 'Restaurant',
                        'Food Truck', 'Kiosk', 'Other',
                      ].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                      onChanged: (_) {},
                      validator: (v) => v != null ? null : 'Select type',
                    ),
                  ]

                  // ── Step 2: Account ───────────────────────
                  else ...[
                    _field(lang.t('email'), _emailCtrl,
                      icon: Icons.email_outlined,
                      type: TextInputType.emailAddress,
                      validator: (v) => v!.contains('@') ? null : 'Valid email required'),
                    const SizedBox(height: 12),
                    _field(lang.t('password'), _passCtrl,
                      icon: Icons.lock_outline, obscure: _obscure,
                      suffix: IconButton(
                        icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, size: 20),
                        onPressed: () => setState(() => _obscure = !_obscure)),
                      validator: (v) => v!.length >= 6 ? null : 'Min 6 characters'),
                    const SizedBox(height: 12),
                    _field(lang.t('confirm_password'), _confPassCtrl,
                      icon: Icons.lock_outline, obscure: _obscureConf,
                      suffix: IconButton(
                        icon: Icon(_obscureConf ? Icons.visibility_off : Icons.visibility, size: 20),
                        onPressed: () => setState(() => _obscureConf = !_obscureConf)),
                      validator: (v) => v == _passCtrl.text ? null : 'Passwords do not match'),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: () => setState(() => _agreedTerms = !_agreedTerms),
                      child: Row(children: [
                        Container(
                          width: 20, height: 20,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: _agreedTerms ? AppColors.caramel : AppColors.border,
                              width: 2),
                            borderRadius: BorderRadius.circular(5),
                            color: _agreedTerms ? AppColors.caramel : Colors.transparent),
                          child: _agreedTerms
                              ? const Icon(Icons.check, color: Colors.white, size: 13)
                              : null,
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: RichText(text: const TextSpan(
                          style: TextStyle(color: AppColors.muted, fontSize: 12),
                          children: [
                            TextSpan(text: 'I agree to the '),
                            TextSpan(text: 'Terms of Service',
                              style: TextStyle(
                                color: AppColors.caramel, fontWeight: FontWeight.w700)),
                            TextSpan(text: ' and '),
                            TextSpan(text: 'Privacy Policy',
                              style: TextStyle(
                                color: AppColors.caramel, fontWeight: FontWeight.w700)),
                          ],
                        ))),
                      ]),
                    ),
                  ],

                  if (auth.error != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10)),
                      child: Text(auth.error!,
                        style: const TextStyle(color: AppColors.danger, fontSize: 12)),
                    ),
                  ],

                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: auth.isLoading ? null : _next,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14)),
                    child: auth.isLoading
                        ? const SizedBox(width: 20, height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                        : Text(
                            _step < 2
                                ? 'Continue →'
                                : 'Create Account — Start Free Trial',
                            style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700)),
                  ),

                  if (_step > 0) ...[
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () => setState(() => _step--),
                      child: const Text('← Back',
                        style: TextStyle(color: AppColors.muted))),
                  ],
                ]),
              ),
            ),

            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16)),
              child: Column(children: [
                const Text('🎁  FREE 14-Day Pro Trial',
                  style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(height: 6),
                Text('All Pro features unlocked — no credit card needed',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
                  textAlign: TextAlign.center),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController ctrl, {
    IconData? icon,
    bool obscure = false,
    Widget? suffix,
    TextInputType? type,
    String? prefixText,
    String? hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      obscureText: obscure,
      keyboardType: type,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon, color: AppColors.muted, size: 20) : null,
        prefixText: prefixText,
        suffixIcon: suffix,
      ),
    );
  }

  void _next() async {
    if (!_formKey.currentState!.validate()) return;
    if (_step < 2) { setState(() => _step++); return; }
    if (!_agreedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please agree to Terms & Privacy Policy')));
      return;
    }
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      email:        _emailCtrl.text.trim(),
      password:     _passCtrl.text,
      name:         _nameCtrl.text.trim(),
      businessName: _bizCtrl.text.trim(),
      mobile:       _mobileCtrl.text.trim(),
      shopAddress:  _addrCtrl.text.trim(),
    );
    if (ok && mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainScaffold()),
        (_) => false,
      );
    }
  }
}