import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../config/app_theme.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});
  @override State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  bool _yearly = false;

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: Text(lang.t('subscription')),
        actions: [
          TextButton(
            onPressed: () => _restorePurchases(context),
            child: Text(lang.t('restore'),
              style: const TextStyle(color: AppColors.caramel, fontSize: 12)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (user != null) _currentPlanCard(user, lang),
          const SizedBox(height: 20),
          Center(child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.vanilla,
              borderRadius: BorderRadius.circular(30)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              _billToggle(lang.t('monthly'), !_yearly,
                () => setState(() => _yearly = false)),
              _billToggle('${lang.t("yearly")} Save 25%', _yearly,
                () => setState(() => _yearly = true)),
            ]),
          )),
          const SizedBox(height: 20),
          ...SubscriptionPlan.allPlans.skip(1).map(
            (plan) => _planCard(plan, user, lang, context)),
          const SizedBox(height: 20),
          _featureTable(),
          const SizedBox(height: 20),
          _faqSection(),
          const SizedBox(height: 12),
          const Text(
            '• Subscriptions renew automatically. Cancel anytime from Play Store.\n'
            '• Prices in INR. GST included.\n'
            '• Contact us for enterprise plans.',
            style: TextStyle(color: AppColors.muted, fontSize: 11),
          ),
        ]),
      ),
    );
  }

  Widget _currentPlanCard(AppUser user, LanguageProvider lang) {
    final tierColor = _tierColor(user.subscriptionTier);
    final daysLeft = user.subscriptionExpiry
        ?.difference(DateTime.now()).inDays ?? 0;
    final planName = _tierName(user.subscriptionTier);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [tierColor, tierColor.withValues(alpha: 0.7)],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(
          color: tierColor.withValues(alpha: 0.3),
          blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(lang.t('your_plan'), style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(planName, style: const TextStyle(
              color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20)),
            child: Text(
              user.isSubscriptionActive ? 'Active' : 'Expired',
              style: const TextStyle(
                color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          const Icon(Icons.calendar_today, color: Colors.white70, size: 14),
          const SizedBox(width: 6),
          Text(
            user.subscriptionExpiry != null
              ? '${lang.t("valid_till_label")}: '
                '${user.subscriptionExpiry!.day}/'
                '${user.subscriptionExpiry!.month}/'
                '${user.subscriptionExpiry!.year}'
                '  ($daysLeft days left)'
              : 'No active subscription',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85), fontSize: 12)),
        ]),
        if (daysLeft <= 7 && daysLeft >= 0) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10)),
            child: Text('Expiring soon! Renew to avoid interruption.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 11, fontWeight: FontWeight.w600)),
          ),
        ],
      ]),
    );
  }

  Widget _planCard(SubscriptionPlan plan, AppUser? user,
      LanguageProvider lang, BuildContext context) {
    final isCurrentPlan = user?.subscriptionTier == plan.tier;
    final isPopular = plan.tier == SubscriptionTier.pro;
    final price = _yearly ? plan.yearlyPrice : plan.monthlyPrice;
    final period = _yearly ? lang.t('per_year') : lang.t('per_month');
    final tierColor = _tierColor(plan.tier);
    final planName = _tierName(plan.tier);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isCurrentPlan
              ? tierColor
              : isPopular
                  ? tierColor.withValues(alpha: 0.5)
                  : AppColors.border,
          width: isCurrentPlan || isPopular ? 2 : 1),
        boxShadow: isPopular
            ? [BoxShadow(
                color: tierColor.withValues(alpha: 0.15),
                blurRadius: 16, offset: const Offset(0, 4))]
            : null,
      ),
      child: Column(children: [
        // Header
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isPopular
                ? tierColor.withValues(alpha: 0.06)
                : Colors.transparent,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(17))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(planName,
                    style: Theme.of(context).textTheme.headlineLarge
                        ?.copyWith(color: tierColor)),
                  if (isPopular) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: tierColor,
                        borderRadius: BorderRadius.circular(12)),
                      child: Text(lang.t('most_popular'),
                        style: const TextStyle(
                          color: Colors.white, fontSize: 9,
                          fontWeight: FontWeight.w800))),
                  ],
                ]),
                const SizedBox(height: 3),
                Text(plan.description,
                  style: const TextStyle(
                    color: AppColors.muted, fontSize: 12)),
              ])),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Rs.', style: TextStyle(
                    color: tierColor, fontSize: 14,
                    fontWeight: FontWeight.w700)),
                  Text(price.toStringAsFixed(0), style: TextStyle(
                    color: tierColor, fontSize: 28,
                    fontWeight: FontWeight.w800, height: 1.1)),
                ]),
                Text(period, style: const TextStyle(
                  color: AppColors.muted, fontSize: 11)),
                if (_yearly)
                  Text(
                    '${lang.t("save_label")} Rs.'
                    '${((plan.monthlyPrice * 12) - plan.yearlyPrice).toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: AppColors.mint, fontSize: 10,
                      fontWeight: FontWeight.w700)),
              ]),
            ]),
            const SizedBox(height: 14),
            Wrap(
              spacing: 6, runSpacing: 6,
              children: plan.features.map((f) => Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: tierColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8)),
                child: Text('\u2713 $f', style: TextStyle(
                  color: tierColor, fontSize: 11,
                  fontWeight: FontWeight.w600)),
              )).toList()),
          ]),
        ),
        // CTA button
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isCurrentPlan ? null : () => _subscribe(plan, context),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isCurrentPlan ? AppColors.border : tierColor,
                foregroundColor:
                    isCurrentPlan ? AppColors.muted : Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
                elevation: 0),
              child: Text(
                isCurrentPlan ? 'Current Plan' : lang.t('subscribe'),
                style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w700)),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _featureTable() {
    const features = [
      ['Tables',          '3',  '6',  '∞',  '∞'],
      ['Menu Items',      '10', '50', '∞',  '∞'],
      ['Full/Half Price', '✓',  '✓',  '✓',  '✓'],
      ['Kitchen Display', '—',  '✓',  '✓',  '✓'],
      ['Reports',         '—',  '✓',  '✓',  '✓'],
      ['Bluetooth Print', '—',  '✓',  '✓',  '✓'],
      ['WhatsApp',        '—',  '—',  '✓',  '✓'],
      ['Customer DB',     '—',  '—',  '✓',  '✓'],
      ['Multi-outlet',    '—',  '—',  '—',  '✓'],
      ['Staff Roles',     '—',  '—',  '—',  '✓'],
    ];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border)),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(
            color: AppColors.vanilla,
            borderRadius: BorderRadius.vertical(top: Radius.circular(15))),
          child: Row(children: [
            const Expanded(child: Text('Feature', style: TextStyle(
              fontWeight: FontWeight.w800, fontSize: 12,
              color: AppColors.muted))),
            for (final p in ['Free', 'Basic', 'Pro', 'Ent'])
              Expanded(child: Text(p, textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 11,
                  color: p == 'Pro'
                      ? AppColors.caramel : AppColors.chocolate))),
          ]),
        ),
        ...features.map((row) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border))),
          child: Row(children: [
            Expanded(child: Text(row[0], style: const TextStyle(
              fontSize: 12, color: AppColors.chocolate))),
            for (int i = 1; i < row.length; i++)
              Expanded(child: Text(row[i],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w700,
                  color: row[i] == '✓'
                      ? AppColors.mint
                      : row[i] == '—'
                          ? AppColors.border
                          : AppColors.chocolate))),
          ]),
        )),
      ]),
    );
  }

  Widget _faqSection() {
    final faqs = [
      ('Can I cancel anytime?',
        'Yes. Cancel from Google Play Store → Subscriptions. No questions asked.'),
      ('What happens after trial?',
        'You will be prompted to subscribe. Your data is preserved.'),
      ('Is my data safe?',
        'All data stored securely with encryption.'),
      ('Can I switch plans?',
        'Yes. Upgrade or downgrade anytime from Subscriptions.'),
    ];
    return ExpansionPanelList.radio(
      elevation: 0,
      dividerColor: AppColors.border,
      children: faqs.map((faq) => ExpansionPanelRadio(
        value: faq.$1,
        headerBuilder: (ctx, isOpen) => ListTile(
          title: Text(faq.$1, style: const TextStyle(
            fontWeight: FontWeight.w600, fontSize: 13,
            color: AppColors.chocolate)),
        ),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: Text(faq.$2, style: const TextStyle(
            color: AppColors.muted, fontSize: 12))),
        canTapOnHeader: true,
      )).toList(),
    );
  }

  Widget _billToggle(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: active ? AppColors.caramel : Colors.transparent,
          borderRadius: BorderRadius.circular(26)),
        child: Text(label, style: TextStyle(
          color: active ? Colors.white : AppColors.muted,
          fontSize: 12, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Color _tierColor(SubscriptionTier t) {
    switch (t) {
      case SubscriptionTier.free:       return AppColors.muted;
      case SubscriptionTier.basic:      return AppColors.sky;
      case SubscriptionTier.pro:        return AppColors.caramel;
      case SubscriptionTier.enterprise: return AppColors.blueberry;
    }
  }

  String _tierName(SubscriptionTier t) {
    switch (t) {
      case SubscriptionTier.free:       return 'Free';
      case SubscriptionTier.basic:      return 'Basic';
      case SubscriptionTier.pro:        return 'Pro';
      case SubscriptionTier.enterprise: return 'Enterprise';
    }
  }

  void _subscribe(SubscriptionPlan plan, BuildContext context) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text('Subscribe to ${_tierName(plan.tier)}'),
      content: Text(
        'Price: Rs.${_yearly ? plan.yearlyPrice : plan.monthlyPrice}'
        '${_yearly ? "/year" : "/month"}\n\n'
        'This will open Google Play Store for payment.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Opening Play Store for payment...')));
          },
          child: const Text('Continue')),
      ],
    ));
  }

  void _restorePurchases(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Checking Play Store for existing purchases...')));
  }
}