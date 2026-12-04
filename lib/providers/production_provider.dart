import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database/database_service.dart';
import '../models/production_batch.dart';

class ProductionNotifier extends StateNotifier<List<ProductionBatch>> {
  ProductionNotifier() : super([]);

  Future<void> refresh() async {
    state = await DatabaseService.getProductionBatches();
  }

  Future<ProductionBatch> create(int serviceId, double quantity) async {
    final batch = await DatabaseService.createProduction(serviceId, quantity);
    refresh();
    return batch;
  }

  Future<double> getProductionCost(DateTime start, DateTime end) async {
    return DatabaseService.getProductionCostByDateRange(start, end);
  }

  Future<void> delete(int batchId) async {
    await DatabaseService.deleteProductionBatch(batchId);
    refresh();
  }
}

final productionProvider =
    StateNotifierProvider<ProductionNotifier, List<ProductionBatch>>(
        (ref) => ProductionNotifier());
