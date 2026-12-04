import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database/database_service.dart';
import '../models/stock_movement.dart';

class StockMovementsNotifier extends StateNotifier<List<StockMovement>> {
  StockMovementsNotifier() : super([]) {
    refresh();
  }

  Future<void> refresh({
    int? materialId,
    String? type,
    DateTime? start,
    DateTime? end,
  }) async {
    state = await DatabaseService.getStockMovements(
      materialId: materialId,
      type: type,
      start: start,
      end: end,
    );
  }

  Future<int> add(StockMovement m) async {
    final id = await DatabaseService.insertStockMovement(m);
    refresh();
    return id;
  }
}

final stockMovementsProvider =
    StateNotifierProvider<StockMovementsNotifier, List<StockMovement>>(
        (ref) => StockMovementsNotifier());
