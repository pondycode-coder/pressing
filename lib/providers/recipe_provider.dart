import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database/database_service.dart';
import '../models/recipe.dart';

class RecipeNotifier extends StateNotifier<Map<int, Recipe>> {
  RecipeNotifier() : super({});

  Future<void> refresh() async {
    final recipes = await DatabaseService.getRecipes();
    final map = <int, Recipe>{};
    for (final r in recipes) {
      final full = await DatabaseService.getRecipe(r.serviceId);
      if (full != null) map[r.serviceId] = full;
    }
    state = map;
  }

  Recipe? get(int serviceId) => state[serviceId];

  bool hasRecipe(int serviceId) => state.containsKey(serviceId);

  Future<void> save(int serviceId, List<RecipeItem> items) async {
    await DatabaseService.saveRecipe(serviceId, items);
    refresh();
  }

  Future<void> delete(int serviceId) async {
    await DatabaseService.deleteRecipe(serviceId);
    refresh();
  }
}

final recipeProvider = StateNotifierProvider<RecipeNotifier, Map<int, Recipe>>(
    (ref) => RecipeNotifier());

final recipeExistsProvider = FutureProvider.family<bool, int>((ref, serviceId) async {
  final recipe = await DatabaseService.getRecipe(serviceId);
  return recipe != null && recipe.items.isNotEmpty;
});
