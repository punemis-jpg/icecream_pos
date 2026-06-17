import 'package:flutter/material.dart';
import '../config/app_theme.dart';

class AppButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final bool small;
  final Color? color;
  const AppButton({super.key, required this.label, this.icon, required this.onTap, this.small = false, this.color});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color ?? AppColors.caramel,
        foregroundColor: Colors.white,
        padding: small ? const EdgeInsets.symmetric(horizontal: 14, vertical: 8) : const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(small ? 10 : 12)),
        textStyle: TextStyle(fontSize: small ? 12 : 13, fontWeight: FontWeight.w700),
        elevation: 0,
      ),
      child: icon != null
          ? Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: small ? 14 : 16), const SizedBox(width: 6), Text(label)])
          : Text(label),
    );
  }
}

class AppTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String hint;
  final Function(String)? onChanged;
  final IconData? prefixIcon;
  final bool obscure;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  const AppTextField({super.key, this.controller, required this.hint, this.onChanged, this.prefixIcon, this.obscure = false, this.keyboardType, this.validator});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      obscureText: obscure,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: AppColors.muted, size: 20) : null,
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String emoji, message;
  const EmptyState({super.key, required this.emoji, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(emoji, style: const TextStyle(fontSize: 52)),
      const SizedBox(height: 14),
      Text(message, style: const TextStyle(color: AppColors.muted, fontSize: 14, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
    ]));
  }
}

class PlanGateBanner extends StatelessWidget {
  final String feature;
  final VoidCallback onUpgrade;
  const PlanGateBanner({super.key, required this.feature, required this.onUpgrade});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.caramel.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.caramel.withValues(alpha: 0.3)),
      ),
      child: Row(children: [
        const Text('🔒', style: TextStyle(fontSize: 22)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Upgrade to unlock $feature', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.chocolate)),
          const SizedBox(height: 3),
          const Text('Available on Pro & Enterprise plans', style: TextStyle(fontSize: 12, color: AppColors.muted)),
        ])),
        ElevatedButton(
          onPressed: onUpgrade,
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), textStyle: const TextStyle(fontSize: 12)),
          child: const Text('Upgrade'),
        ),
      ]),
    );
  }
}

class LoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final Widget child;
  const LoadingOverlay({super.key, required this.isLoading, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      child,
      if (isLoading) Container(
        color: Colors.black26,
        child: const Center(child: CircularProgressIndicator(color: AppColors.caramel)),
      ),
    ]);
  }
}
