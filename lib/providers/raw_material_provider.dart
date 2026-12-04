import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database/database_service.dart';
import '../models/raw_material.dart';
import '../models/stock_movement.dart';

class RawMaterialsNotifier extends StateNotifier<List<RawMaterial>> {
  RawMaterialsNotifier() : super([]) {
    refresh();
  }

  Future<void> refresh() async {
    state = await DatabaseService.getRawMaterials();
  }

  Future<int> add(RawMaterial m) async {
    final id = await DatabaseService.insertRawMaterial(m);
    refresh();
    return id;
  }

  Future<void> update(RawMaterial m) async {
    await DatabaseService.updateRawMaterial(m);
    refresh();
  }

  Future<void> delete(int id) async {
    await DatabaseService.deleteRawMaterial(id);
    refresh();
  }

  Future<void> addStock(int materialId, double qty, double price, int supplierId,
      {int? userId, String? notes, double? amountPaid}) async {
    await DatabaseService.addStock(materialId, qty, price, supplierId,
        amountPaid: amountPaid);
    await DatabaseService.insertStockMovement(StockMovement(
      rawMaterialId: materialId,
      type: 'purchase',
      quantity: qty,
      unitCost: price,
      referenceType: 'purchase',
      userId: userId,
      notes: notes ?? 'Réception fournisseur',
    ));
    refresh();
  }

  Future<void> setStock(int materialId, double qty,
      {int? userId, String? notes}) async {
    final current = state.where((m) => m.id == materialId).firstOrNull;
    final previousQty = current?.stockQuantity ?? 0;
    final difference = qty - previousQty;
    await DatabaseService.setStock(materialId, qty);
    if (difference != 0) {
      await DatabaseService.insertStockMovement(StockMovement(
        rawMaterialId: materialId,
        type: 'adjustment',
        quantity: difference,
        unitCost: current?.unitPrice ?? 0,
        userId: userId,
        notes: notes ?? 'Inventaire physique (ajustement)',
      ));
    }
    refresh();
  }

  /// Record stock consumed for a completed order (recipe-based deduction).
  Future<void> deductForOrder(int serviceId, double quantity, int orderId,
      {int? userId}) async {
    await DatabaseService.deductStockForOrder(serviceId, quantity, orderId,
        userId: userId);
    refresh();
  }

  /// Restore stock when an order is deleted/reverted.
  Future<void> restoreForOrder(int serviceId, double quantity, int orderId,
      {int? userId}) async {
    await DatabaseService.restoreStockForOrder(serviceId, quantity, orderId,
        userId: userId);
    refresh();
  }
}

final rawMaterialsProvider =
    StateNotifierProvider<RawMaterialsNotifier, List<RawMaterial>>(
        (ref) => RawMaterialsNotifier());

final lowStockProvider = FutureProvider<List<RawMaterial>>((ref) async {
  return DatabaseService.getLowStockMaterials();
});

/// Materials at or below reorder level — suggested purchase list.
final reorderSuggestionsProvider = FutureProvider<List<RawMaterial>>((ref) async {
  return DatabaseService.getReorderSuggestions();
});

/// Total stock value (quantity × unit price) across all materials.
final stockValueProvider = FutureProvider<double>((ref) async {
  final materials = await DatabaseService.getRawMaterials();
  return materials.fold<double>(0.0, (sum, m) => sum + m.stockValue);
});

/// Stock movements for a specific material.
final stockMovementsForMaterialProvider =
    FutureProvider.family<List<StockMovement>, int>((ref, materialId) async {
  return DatabaseService.getStockMovements(materialId: materialId);
});

