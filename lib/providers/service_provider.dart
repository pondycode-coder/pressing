import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database/database_service.dart';
import '../models/service.dart';

final servicesProvider = FutureProvider<List<Service>>((ref) async {
  return DatabaseService.getServices();
});

final categoriesProvider = FutureProvider<List<String>>((ref) async {
  return DatabaseService.getCategories();
});

final servicesByCategoryProvider =
    FutureProvider.family<List<Service>, String>((ref, category) async {
  return DatabaseService.getServicesByCategory(category);
});

class ServicesNotifier extends StateNotifier<AsyncValue<List<Service>>> {
  ServicesNotifier() : super(const AsyncValue.loading()) {
    refresh();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => DatabaseService.getServices());
  }

  Future<void> add(Service s) async {
    await DatabaseService.insertService(s);
    refresh();
  }

  Future<void> update(Service s) async {
    await DatabaseService.updateService(s);
    refresh();
  }

  Future<void> delete(int id) async {
    await DatabaseService.deleteService(id);
    refresh();
  }
}

final servicesNotifierProvider =
    StateNotifierProvider<ServicesNotifier, AsyncValue<List<Service>>>((ref) {
  return ServicesNotifier();
});
