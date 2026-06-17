import '../models/models.dart';

class SubscriptionService {
  static bool canAccess({
    required SubscriptionTier tier,
    required DateTime? expiry,
    required String feature,
  }) {
    if (expiry == null || expiry.isBefore(DateTime.now())) return false;
    final plan = SubscriptionPlan.allPlans.firstWhere((p) => p.tier == tier);
    switch (feature) {
      case 'reports':        return plan.hasReports;
      case 'bluetooth':      return plan.hasBluetooth;
      case 'whatsapp':       return plan.hasWhatsApp;
      case 'multilang':      return plan.hasMultiLang;
      case 'customer_db':    return plan.hasCustomerDB;
      case 'schemes':        return plan.hasSchemes;
      case 'manual_discount':return true;
      default:               return true;
    }
  }
}