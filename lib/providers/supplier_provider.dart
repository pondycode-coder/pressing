import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database/database_service.dart';
import '../models/supplier.dart';

class SuppliersNotifier extends StateNotifier<List<Supplier>> {
  SuppliersNotifier() : super([]) {
    refresh();
  }

  Future<void> refresh() async {
    state = await DatabaseService.getSuppliers();
  }

  Future<int> add(Supplier s) async {
    final id = await DatabaseService.insertSupplier(s);
    refresh();
    return id;
  }

  Future<void> update(Supplier s) async {
    await DatabaseService.updateSupplier(s);
    refresh();
  }

  Future<void> delete(int id) async {
    await DatabaseService.deleteSupplier(id);
    refresh();
  }

  /// Record a payment to a supplier (updates amountPaid on the latest purchase).
  Future<void> recordPayment(int supplierId, double amount,
      {String? paymentReference, String? paymentMethod = 'mobile',
      int? userId}) async {
    final db = await DatabaseService.database;
    // Find the oldest unpaid purchase for this supplier and apply payment
    final purchases = await db.query(
      'purchases',
      where: 'supplierId = ? AND amountPaid < quantity * unitPrice',
      whereArgs: [supplierId],
      orderBy: 'date ASC',
    );
    double remaining = amount;
    for (final p in purchases) {
      if (remaining <= 0) break;
      final total = (p['quantity'] as num) * (p['unitPrice'] as num);
      final alreadyPaid = (p['amountPaid'] as num? ?? 0).toDouble();
      final due = total - alreadyPaid;
      final toPay = remaining.clamp(0, due);
      await db.update(
        'purchases',
        {
          'amountPaid': alreadyPaid + toPay,
          'paymentReference': paymentReference,
          'paymentMethod': paymentMethod,
        },
        where: 'id = ?',
        whereArgs: [p['id']],
      );
      remaining -= toPay;
    }
    refresh();
  }
}

final suppliersProvider =
    StateNotifierProvider<SuppliersNotifier, List<Supplier>>(
        (ref) => SuppliersNotifier());

/// Supplier credit balances: what is owed to each supplier.
final supplierCreditBalancesProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return DatabaseService.getSupplierCreditBalances();
});
