import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/recipe_provider.dart';
import '../providers/raw_material_provider.dart';
import '../providers/service_provider.dart';
import '../providers/auth_provider.dart';
import '../core/database/database_service.dart';
import '../models/recipe.dart';
import '../models/raw_material.dart';
import '../models/service.dart';

class RecipesScreen extends ConsumerWidget {
  const RecipesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicesAsync = ref.watch(servicesProvider);
    final recipes = ref.watch(recipeProvider);
    final materials = ref.watch(rawMaterialsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Dosages par article')),
      body: servicesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
        data: (services) => services.isEmpty
            ? const Center(child: Text('Aucun produit'))
            : ListView.builder(
                itemCount: services.length,
                itemBuilder: (_, i) => _buildTile(
                    context, ref, services[i], recipes, materials),
              ),
      ),
    );
  }

  static Widget _buildTile(BuildContext context, WidgetRef ref, Service service,
      Map<int, Recipe> recipes, List<RawMaterial> materials) {
    final auth = ref.watch(authProvider);
    final hasRecipe = recipes.containsKey(service.id);
    return ListTile(
      title: Text(service.name),
      subtitle: Text(hasRecipe
          ? '${recipes[service.id]!.items.length} produit(s) consommé(s)'
          : 'Aucun dosage défini'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (auth.isAdmin)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => _RecipeEditorScreen(
                    serviceId: service.id!,
                    serviceName: service.name,
                  ),
                ),
              ),
            ),
          if (auth.isAdmin && hasRecipe)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteRecipe(context, ref, service),
            ),
        ],
      ),
    );
  }

  static Future<void> _deleteRecipe(
      BuildContext context, WidgetRef ref, Service service) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer le dosage'),
        content: Text('Effacer le dosage de "${service.name}" ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok == true) {
      ref.read(recipeProvider.notifier).delete(service.id!);
    }
  }
}

class _RecipeEditorScreen extends ConsumerStatefulWidget {
  final int serviceId;
  final String serviceName;
  const _RecipeEditorScreen(
      {required this.serviceId, required this.serviceName});

  @override
  ConsumerState<_RecipeEditorScreen> createState() =>
      _RecipeEditorScreenState();
}

class _RecipeEditorScreenState extends ConsumerState<_RecipeEditorScreen> {
  late List<_ItemEntry> _items;

  @override
  void initState() {
    super.initState();
    _items = [];
    _load();
  }

  Future<void> _load() async {
    final recipe = await DatabaseService.getRecipe(widget.serviceId);
    if (recipe != null && mounted) {
      setState(() {
        _items = recipe.items
            .map((i) => _ItemEntry(
                  rawMaterialId: i.rawMaterialId,
                  quantityPerUnit: i.quantityPerUnit,
                  materialName: i.materialName ?? '',
                ))
            .toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final materials = ref.watch(rawMaterialsProvider);
    final auth = ref.watch(authProvider);
    return Scaffold(
      appBar: AppBar(title: Text('Dosage: ${widget.serviceName}')),
      floatingActionButton: auth.isAdmin
          ? FloatingActionButton(
              onPressed: () => _addItem(context, materials),
              child: const Icon(Icons.add),
            )
          : null,
      body: _items.isEmpty
          ? const Center(child: Text('Ajoutez des produits consommés'))
          : ListView.builder(
              itemCount: _items.length,
              itemBuilder: (_, i) => _buildItemTile(context, i, materials),
            ),
      bottomNavigationBar: _items.isNotEmpty && auth.isAdmin
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: _save,
                child: const Text('Enregistrer le dosage'),
              ),
            )
          : null,
    );
  }

  Widget _buildItemTile(
      BuildContext context, int index, List<RawMaterial> materials) {
    final item = _items[index];
    final mat = materials.where((m) => m.id == item.rawMaterialId);
    final matName = mat.isNotEmpty ? mat.first.name : item.materialName;
    final matUnit = mat.isNotEmpty ? mat.first.unit : '';
    final auth = ref.watch(authProvider);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        title: Text(matName),
        subtitle:
            Text('${item.quantityPerUnit} $matUnit par article'),
        trailing: auth.isAdmin
            ? IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => setState(() => _items.removeAt(index)),
              )
            : null,
      ),
    );
  }

  Future<void> _addItem(
      BuildContext context, List<RawMaterial> materials) async {
    int? selectedMaterial;
    final qtyC = TextEditingController();

    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Ajouter un produit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                value: selectedMaterial,
                decoration:
                    const InputDecoration(labelText: 'Produit consommé'),
                items: materials
                    .where((m) => m.id != null)
                    .map((m) => DropdownMenuItem(
                        value: m.id!,
                        child: Text('${m.name} (${m.unit})')))
                    .toList(),
                onChanged: (v) =>
                    setDialogState(() => selectedMaterial = v),
              ),
              TextField(
                controller: qtyC,
                decoration: const InputDecoration(
                    labelText: 'Quantité par article'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Annuler')),
            ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Ajouter')),
          ],
        ),
      ),
    );

    if (saved == true && selectedMaterial != null) {
      final qty = double.tryParse(qtyC.text.trim()) ?? 0;
      if (qty > 0) {
        setState(() {
          _items.add(_ItemEntry(
            rawMaterialId: selectedMaterial!,
            quantityPerUnit: qty,
          ));
        });
      }
    }
  }

  Future<void> _save() async {
    final items = _items
        .map((i) => RecipeItem(
            recipeId: 0,
            rawMaterialId: i.rawMaterialId,
            quantityPerUnit: i.quantityPerUnit))
        .toList();
    await ref.read(recipeProvider.notifier).save(widget.serviceId, items);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dosage enregistré')),
      );
      Navigator.pop(context);
    }
  }
}

class _ItemEntry {
  final int rawMaterialId;
  final double quantityPerUnit;
  final String materialName;

  _ItemEntry({
    required this.rawMaterialId,
    required this.quantityPerUnit,
    this.materialName = '',
  });
}
