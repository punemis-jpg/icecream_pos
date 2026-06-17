import '../models/models.dart';

// Local stub — replace with real Firestore in production
class FirestoreService {
  final List<MenuItem> _menu = [];
  final List<PosOrder> _orders = [];

  Future<void> saveMenuItem(String uid, MenuItem item) async {
    _menu.removeWhere((m) => m.id == item.id);
    _menu.add(item);
  }

  Future<void> deleteMenuItem(String uid, String itemId) async {
    _menu.removeWhere((m) => m.id == itemId);
  }

  Future<void> saveOrder(String uid, PosOrder order) async {
    _orders.add(order);
  }

  Future<Map<String, dynamic>> getDailySummary(
      String uid, DateTime date) async {
    return {'orders': _orders.length, 'revenue': 0.0};
  }
}