import '../super_admin/super_admin_login.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../config/app_theme.dart';
import '../auth/login_screen.dart';
import '../main_scaffold.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  int _tapCount = 0;
  void _onLogoTap() {
    _tapCount++;
    if (_tapCount >= 5) {
      _tapCount = 0;
      Navigator.push(context,
        MaterialPageRoute(builder: (_) => const SuperAdminLogin()));
    }
  }
  late AnimationController _ctrl;
  late Animation<double> _scale, _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _scale = Tween(begin: 0.6, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _fade  = Tween(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
    _ctrl.forward();
    _init();
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  Future<void> _init() async {
    await Future.delayed(const Duration(milliseconds: 400));
    await context.read<LanguageProvider>().loadSavedLanguage();
    await context.read<AuthProvider>().checkSession();
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    Navigator.pushReplacement(context, PageRouteBuilder(
      pageBuilder: (_, __, ___) => auth.isLoggedIn ? const MainScaffold() : const LoginScreen(),
      transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
      transitionDuration: const Duration(milliseconds: 500),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.sidebarBg,
      body: Center(child: FadeTransition(
        opacity: _fade,
        child: ScaleTransition(
          scale: _scale,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.caramel, AppColors.strawberry],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [BoxShadow(color: AppColors.caramel.withValues(alpha: 0.5), blurRadius: 30, spreadRadius: 4)],
              ),
              child: const Center(child: Text('Ã°Å¸ÂÂ¦', style: TextStyle(fontSize: 52))),
            ),
            const SizedBox(height: 24),
            Text('Ice Cream POS', style: Theme.of(context).textTheme.displayLarge?.copyWith(color: Colors.white, fontSize: 28)),
            const SizedBox(height: 6),
            const Text('Enterprise Edition', style: TextStyle(color: AppColors.caramel, fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 1.5)),
            const SizedBox(height: 48),
            SizedBox(width: 40, height: 40, child: CircularProgressIndicator(
              strokeWidth: 2, color: AppColors.caramel.withValues(alpha: 0.6),
            )),
          ]),
        ),
      )),
    );
  }
}
