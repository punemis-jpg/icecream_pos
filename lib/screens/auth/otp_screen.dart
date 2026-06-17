import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../config/app_theme.dart';
import '../main_scaffold.dart';

class OTPScreen extends StatefulWidget {
  final String mobile;
  const OTPScreen({super.key, required this.mobile});
  @override State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  final List<TextEditingController> _ctls = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _nodes = List.generate(6, (_) => FocusNode());
  final _nameCtrl = TextEditingController();
  final _bizCtrl  = TextEditingController();
  bool _step2 = false;

  @override
  void dispose() { for (final c in _ctls) {
    c.dispose();
  } for (final n in _nodes) {
    n.dispose();
  } super.dispose(); }

  String get _otp => _ctls.map((c) => c.text).join();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final lang = context.watch<LanguageProvider>();
    return Scaffold(
      backgroundColor: AppColors.sidebarBg,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context))),
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const SizedBox(height: 32),
          Container(width: 70, height: 70, decoration: BoxDecoration(
            color: AppColors.caramel.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
            child: const Center(child: Text('📱', style: TextStyle(fontSize: 34)))),
          const SizedBox(height: 18),
          Text('Verify OTP', style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.white)),
          const SizedBox(height: 8),
          Text('Sent to +91 ${widget.mobile}', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13)),
          const SizedBox(height: 32),
          Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
            child: Column(children: [
              // OTP boxes
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (i) => SizedBox(
                  width: 44, child: TextField(
                    controller: _ctls[i], focusNode: _nodes[i],
                    textAlign: TextAlign.center, keyboardType: TextInputType.number,
                    maxLength: 1,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                    decoration: InputDecoration(counterText: '', contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.caramel, width: 2))),
                    onChanged: (v) { if (v.isNotEmpty && i < 5) _nodes[i+1].requestFocus(); setState((){}); },
                  ),
                )),
              ),
              if (_step2) ...[
                const SizedBox(height: 16),
                TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Your Name', prefixIcon: Icon(Icons.person_outline))),
                const SizedBox(height: 10),
                TextField(controller: _bizCtrl, decoration: const InputDecoration(labelText: 'Business Name', prefixIcon: Icon(Icons.store_outlined))),
              ],
              const SizedBox(height: 20),
              if (auth.error != null) Container(
                padding: const EdgeInsets.all(10), margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(color: AppColors.danger.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10)),
                child: Text(auth.error!, style: const TextStyle(color: AppColors.danger, fontSize: 12))),
              SizedBox(width: double.infinity, child: ElevatedButton(
                onPressed: (_otp.length == 6 && !auth.isLoading) ? _verify : null,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                child: auth.isLoading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(_step2 ? 'Complete Setup' : 'Verify OTP',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              )),
              const SizedBox(height: 12),
              TextButton(onPressed: () {}, child: const Text('Resend OTP', style: TextStyle(color: AppColors.caramel, fontSize: 13))),
            ]),
          ),
        ]),
      )),
    );
  }

  void _verify() async {
    if (!_step2) { setState(() => _step2 = true); return; }
    final auth = context.read<AuthProvider>();
    final ok = await auth.verifyOTP(otp: _otp, name: _nameCtrl.text.trim(), businessName: _bizCtrl.text.trim());
    if (ok && mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const MainScaffold()), (_) => false);
  }
}
