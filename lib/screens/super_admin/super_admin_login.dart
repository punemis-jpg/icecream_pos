import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../services/super_admin_service.dart';
import 'super_admin_dashboard.dart';

class SuperAdminLogin extends StatefulWidget {
  const SuperAdminLogin({super.key});
  @override State<SuperAdminLogin> createState() => _SuperAdminLoginState();
}

class _SuperAdminLoginState extends State<SuperAdminLogin> {
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure    = true;
  bool _loading    = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: Center(child: Container(
        width: 400,
        padding: const EdgeInsets.all(36),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.caramel.withValues(alpha: 0.3), width: 1),
          boxShadow: [BoxShadow(
            color: AppColors.caramel.withValues(alpha: 0.15),
            blurRadius: 40)],
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // Logo
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.caramel, Color(0xFFE8943A)]),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(
                color: AppColors.caramel.withValues(alpha: 0.4), blurRadius: 20)],
            ),
            child: const Center(child: Icon(
              Icons.admin_panel_settings, color: Colors.white, size: 36))),
          const SizedBox(height: 20),
          const Text('Super Admin',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900,
              color: Colors.white, letterSpacing: 0.5)),
          const Text('POS Management System',
            style: TextStyle(fontSize: 13, color: Colors.white38)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.caramel.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20)),
            child: const Text('RESTRICTED ACCESS',
              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800,
                color: AppColors.caramel, letterSpacing: 2))),
          const SizedBox(height: 32),
          // Email
          _DarkField(
            controller: _emailCtrl,
            label: 'Admin Email',
            icon: Icons.email_outlined,
            type: TextInputType.emailAddress),
          const SizedBox(height: 14),
          // Password
          _DarkField(
            controller: _passCtrl,
            label: 'Admin Password',
            icon: Icons.lock_outline,
            obscure: _obscure,
            suffix: IconButton(
              icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility,
                color: Colors.white38, size: 18),
              onPressed: () => setState(() => _obscure = !_obscure))),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.danger.withValues(alpha: 0.3))),
              child: Row(children: [
                const Icon(Icons.error_outline, color: AppColors.danger, size: 16),
                const SizedBox(width: 8),
                Text(_error!,
                  style: const TextStyle(color: AppColors.danger, fontSize: 12)),
              ])),
          ],
          const SizedBox(height: 24),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: _loading ? null : _login,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.caramel,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
              elevation: 0),
            child: _loading
                ? const SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
                : const Text('Access Dashboard',
                    style: TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 15)),
          )),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Back to App',
              style: TextStyle(color: Colors.white38, fontSize: 12))),
        ]),
      )),
    );
  }

  Future<void> _login() async {
    setState(() { _loading = true; _error = null; });
    await Future.delayed(const Duration(milliseconds: 600));
    final ok = SuperAdminService().login(
      _emailCtrl.text.trim(), _passCtrl.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => const SuperAdminDashboard()));
    } else {
      setState(() => _error = 'Invalid credentials. Access denied.');
    }
  }
}

class _DarkField extends StatelessWidget {
  final TextEditingController controller;
  final String label; final IconData icon;
  final bool obscure; final Widget? suffix;
  final TextInputType? type;
  const _DarkField({required this.controller, required this.label,
    required this.icon, this.obscure = false, this.suffix, this.type});

  @override Widget build(BuildContext context) => TextField(
    controller: controller, obscureText: obscure, keyboardType: type,
    style: const TextStyle(color: Colors.white, fontSize: 14),
    decoration: InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white38, fontSize: 13),
      prefixIcon: Icon(icon, color: Colors.white38, size: 18),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.05),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.caramel, width: 1.5)),
    ));
}