import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database/database_service.dart';
import '../models/customer.dart';
import '../models/order.dart';
import 'order_provider.dart';

final customersProvider = FutureProvider<List<Customer>>((ref) async {
  return DatabaseService.getCustomers();
});

final customerSearchProvider =
    FutureProvider.family<List<Customer>, String>((ref, query) async {
  if (query.isEmpty) return DatabaseService.getCustomers();
  return DatabaseService.searchCustomers(query);
});

final customerOrdersProvider =
    FutureProvider.family<List<Order>, int>((ref, customerId) async {
  ref.watch(ordersNotifierProvider);
  return DatabaseService.getOrdersByCustomer(customerId);
});

class CustomersNotifier extends StateNotifier<AsyncValue<List<Customer>>> {
  CustomersNotifier() : super(const AsyncValue.loading()) {
    refresh();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => DatabaseService.getCustomers());
  }

  Future<void> add(Customer c) async {
    await DatabaseService.insertCustomer(c);
    refresh();
  }

  Future<void> update(Customer c) async {
    await DatabaseService.updateCustomer(c);
    refresh();
  }

  Future<void> delete(int id) async {
    await DatabaseService.deleteCustomer(id);
    refresh();
  }
}

final customersNotifierProvider =
    StateNotifierProvider<CustomersNotifier, AsyncValue<List<Customer>>>(
        (ref) {
  return CustomersNotifier();
});
