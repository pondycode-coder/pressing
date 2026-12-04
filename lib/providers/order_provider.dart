import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database/database_service.dart';
import 'raw_material_provider.dart';
import '../models/order.dart';
import '../models/order_item.dart';

final todayOrdersProvider = FutureProvider<List<Order>>((ref) async {
  return DatabaseService.getTodayOrders();
});

final allOrdersProvider = FutureProvider<List<Order>>((ref) async {
  return DatabaseService.getOrders();
});

final ordersByStatusProvider =
    FutureProvider.family<List<Order>, String>((ref, status) async {
  return DatabaseService.getOrders(status: status);
});

final orderDetailProvider =
    FutureProvider.family<Order?, int>((ref, orderId) async {
  return DatabaseService.getOrder(orderId);
});

final orderItemsProvider =
    FutureProvider.family<List<OrderItem>, int>((ref, orderId) async {
  return DatabaseService.getOrderItems(orderId);
});

final todayRevenueProvider = FutureProvider<double>((ref) async {
  return DatabaseService.getTodayRevenue();
});

final ordersCountByStatusProvider =
    FutureProvider<Map<String, int>>((ref) async {
  return DatabaseService.getOrdersCountByStatus();
});

class OrdersNotifier extends StateNotifier<AsyncValue<List<Order>>> {
  final Ref ref;

  OrdersNotifier(this.ref) : super(const AsyncValue.loading()) {
    refresh();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => DatabaseService.getTodayOrders());
  }

  Future<Order> createOrder(Order order, List<OrderItem> items) async {
    final created = await DatabaseService.createFullOrder(order, items);
    refresh();
    return created;
  }

  Future<void> updateStatus(int orderId, String status) async {
    final current = await DatabaseService.getOrder(orderId);
    if (current == null) return;

    final wasCompleted = current.status == 'Livré' ||
        current.status == 'Prêt pour retrait';
    final willComplete = status == 'Livré' || status == 'Prêt pour retrait';

    // Restore stock if moving away from completed status
    if (wasCompleted && !willComplete) {
      final items = await DatabaseService.getOrderItems(orderId);
      for (final item in items) {
        await ref
            .read(rawMaterialsProvider.notifier)
            .restoreForOrder(item.serviceId, item.quantity.toDouble(), orderId);
      }
    }

    await DatabaseService.updateOrderStatus(orderId, status);

    // Deduct stock when moving to completed status
    if (!wasCompleted && willComplete) {
      final items = await DatabaseService.getOrderItems(orderId);
      for (final item in items) {
        await ref
            .read(rawMaterialsProvider.notifier)
            .deductForOrder(item.serviceId, item.quantity.toDouble(), orderId);
      }
    }

    refresh();
  }

  Future<void> deleteOrder(int orderId) async {
    final current = await DatabaseService.getOrder(orderId);
    if (current != null &&
        (current.status == 'Livré' || current.status == 'Prêt pour retrait')) {
      final items = await DatabaseService.getOrderItems(orderId);
      for (final item in items) {
        await ref
            .read(rawMaterialsProvider.notifier)
            .restoreForOrder(item.serviceId, item.quantity.toDouble(), orderId);
      }
    }
    await DatabaseService.deleteOrder(orderId);
    refresh();
  }
}

final ordersNotifierProvider =
    StateNotifierProvider<OrdersNotifier, AsyncValue<List<Order>>>((ref) {
  return OrdersNotifier(ref);
});
