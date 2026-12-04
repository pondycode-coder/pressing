import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/production_provider.dart';
import '../providers/recipe_provider.dart';
import '../providers/service_provider.dart';
import '../providers/auth_provider.dart';
import '../core/database/database_service.dart';
import '../models/production_batch.dart';
import '../models/service.dart';
import '../models/recipe.dart';

class ProductionScreen extends ConsumerStatefulWidget {
  const ProductionScreen({super.key});

  @override
  ConsumerState<ProductionScreen> createState() => _ProductionScreenState();
}

class _ProductionScreenState extends ConsumerState<ProductionScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(productionProvider.notifier).refresh();
      ref.read(recipeProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final batches = ref.watch(productionProvider);
    final recipes = ref.watch(recipeProvider);
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Préparations')),
      floatingActionButton: auth.isAdmin
          ? FloatingActionButton(
              onPressed: () async {
                final services = await ref.read(servicesProvider.future);
                if (mounted) _createProduction(context, services, recipes);
              },
              child: const Icon(Icons.add),
            )
          : null,
      body: batches.isEmpty
          ? const Center(child: Text('Aucune préparation enregistrée'))
          : ListView.builder(
              itemCount: batches.length,
              itemBuilder: (_, i) => _buildBatchTile(context, batches[i]),
            ),
    );
  }

  Widget _buildBatchTile(BuildContext context, ProductionBatch batch) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ExpansionTile(
        title: Text(batch.serviceName ?? 'Article #${batch.serviceId}'),
        subtitle: Text(
          '${batch.quantityProduced} articles  •  ${batch.totalCost.toStringAsFixed(0)} FCFA  •  '
          '${batch.unitCost.toStringAsFixed(0)} FCFA/article',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () => _deleteBatch(context, batch),
        ),
        children: [
          FutureBuilder<List<ProductionUsage>>(
            future: DatabaseService.getProductionUsages(batch.id!),
            builder: (ctx, snap) {
              if (!snap.hasData) return const SizedBox.shrink();
              final usages = snap.data!;
              return Column(
                children: usages
                    .map((u) => ListTile(
                          dense: true,
                          leading: const Icon(Icons.inventory, size: 18),
                          title: Text(u.materialName ?? ''),
                          subtitle: Text(
                            '${u.quantityUsed.toStringAsFixed(2)} ${u.materialUnit ?? ''} \u00d7 '
                            '${u.unitCostAtTime.toStringAsFixed(0)} FCFA = '
                            '${u.totalCost.toStringAsFixed(0)} FCFA',
                          ),
                        ))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _deleteBatch(BuildContext context, ProductionBatch batch) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Annuler la préparation'),
        content: Text(
            'Supprimer ce lot de ${batch.quantityProduced} articles ?\nLe stock des matières premières sera restauré.'),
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
      await ref.read(productionProvider.notifier).delete(batch.id!);
    }
  }

  Future<void> _createProduction(BuildContext context,
      List<Service> services, Map<int, Recipe> recipes) async {
    int? selectedService;
    final qtyC = TextEditingController();
    bool loading = false;

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Nouvelle préparation'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                value: selectedService,
                decoration:
                    const InputDecoration(labelText: 'Article à préparer'),
                items: services
                    .where((s) => s.id != null)
                    .map((s) {
                  final hasRecipe = recipes.containsKey(s.id!);
                  return DropdownMenuItem(
                    value: s.id!,
                    enabled: hasRecipe,
                    child: Text(
                      '${s.name}${!hasRecipe ? '  (pas de dosage)' : ''}',
                    ),
                  );
                }).toList(),
                onChanged: (v) =>
                    setDialogState(() => selectedService = v),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: qtyC,
                decoration:
                    const InputDecoration(labelText: "Nombre d'articles"),
                keyboardType: TextInputType.number,
              ),
              if (loading)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: LinearProgressIndicator(),
                ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: loading ? null : () => Navigator.pop(ctx, false),
                child: const Text('Annuler')),
            ElevatedButton(
              onPressed: loading
                  ? null
                  : () async {
                      if (selectedService == null ||
                          qtyC.text.trim().isEmpty) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  'Sélectionnez un article et une quantité')),
                        );
                        return;
                      }
                      final qty = double.tryParse(qtyC.text.trim()) ?? 0;
                      if (qty <= 0) return;

                      setDialogState(() => loading = true);
                      try {
                        await ref
                            .read(productionProvider.notifier)
                            .create(selectedService!, qty);
                        if (ctx.mounted) Navigator.pop(ctx, true);
                      } catch (e) {
                        if (ctx.mounted) {
                          setDialogState(() => loading = false);
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(
                                content: Text(e.toString()),
                                backgroundColor: Colors.red),
                          );
                        }
                      }
                    },
              child: const Text('Préparer'),
            ),
          ],
        ),
      ),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Préparation enregistrée'),
            backgroundColor: Colors.green),
      );
    }
  }
}
