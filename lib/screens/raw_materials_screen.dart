import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/raw_material_provider.dart';
import '../providers/supplier_provider.dart';
import '../providers/stock_movement_provider.dart';
import '../providers/auth_provider.dart';
import '../models/raw_material.dart';
import '../models/supplier.dart';
import '../core/database/database_service.dart';

class RawMaterialsScreen extends ConsumerStatefulWidget {
  const RawMaterialsScreen({super.key});

  @override
  ConsumerState<RawMaterialsScreen> createState() => _RawMaterialsScreenState();
}

class _RawMaterialsScreenState extends ConsumerState<RawMaterialsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final materials = ref.watch(rawMaterialsProvider);
    final suppliers = ref.watch(suppliersProvider);
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Matières Premières'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Stock', icon: Icon(Icons.inventory)),
            Tab(text: 'Mouvements', icon: Icon(Icons.history)),
            Tab(text: 'Réapprovisionner', icon: Icon(Icons.shopping_cart)),
          ],
        ),
      ),
      floatingActionButton: auth.isAdmin
          ? FloatingActionButton(
              onPressed: () => _showDialog(context, ref, null, suppliers),
              child: const Icon(Icons.add),
            )
          : null,
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildStockTab(context, ref, materials, suppliers, auth.isAdmin),
          _buildMovementsTab(context, ref),
          _buildReorderTab(context, ref),
        ],
      ),
    );
  }

  Widget _buildStockTab(
      BuildContext context, WidgetRef ref, List<RawMaterial> materials,
      List<Supplier> suppliers, bool auth) {
    if (materials.isEmpty) {
      return const Center(child: Text('Aucune matière première'));
    }
    return ListView.builder(
      itemCount: materials.length,
      itemBuilder: (_, i) =>
          _buildTile(context, ref, materials[i], suppliers, auth),
    );
  }

  Widget _buildTile(
      BuildContext context, WidgetRef ref, RawMaterial m, List<Supplier> suppliers,
      bool auth) {
    String? supplierName;
    if (m.supplierId != null) {
      final s = suppliers.where((s) => s.id == m.supplierId);
      if (s.isNotEmpty) supplierName = s.first.name;
    }

    final dateFormat = DateFormat('dd/MM/yyyy');
    String? expiryText;
    if (m.expiryDate != null) {
      try {
        final exp = DateTime.parse(m.expiryDate!);
        final days = exp.difference(DateTime.now()).inDays;
        expiryText = days <= 30
            ? '⚠ Expire le ${dateFormat.format(exp)}'
            : 'Expire ${dateFormat.format(exp)}';
      } catch (_) {}
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        title: Text(m.name,
            style: TextStyle(
                fontWeight: FontWeight.w600,
                color: m.isCriticalStock ? Colors.red : Colors.black)),
        subtitle: Text(
          'Stock: ${m.stockQuantity.toStringAsFixed(0)} ${m.unit}  •  ${m.unitPrice.toStringAsFixed(0)} FCFA/${m.unit}'
          '${supplierName != null ? '  •  $supplierName' : ''}'
          '${m.isLowStock ? '  •  ⚠ Stock bas (seuil: ${m.reorderLevel})' : ''}'
          '${m.isCriticalStock ? '  •  🔴 CRITIQUE' : ''}'
          '${m.isOverstocked ? '  •  📦 Surstocké' : ''}'
          '${expiryText != null ? '  •  $expiryText' : ''}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (auth)
              IconButton(
                icon: const Icon(Icons.add_shopping_cart,
                    color: Colors.green),
                tooltip: 'Ajouter au stock',
                onPressed: () => _addStock(context, ref, m, suppliers),
              ),
            if (auth)
              IconButton(
                icon: const Icon(Icons.edit_note, color: Colors.blue),
                tooltip: 'Inventaire physique',
                onPressed: () => _setStock(context, ref, m),
              ),
            if (auth)
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.orange),
                onPressed: () => _showDialog(context, ref, m, suppliers),
              ),
            if (auth)
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _delete(context, ref, m),
              ),
          ],
        ),
        onTap: () => _showMovementHistory(context, ref, m.id!),
      ),
    );
  }

  Widget _buildMovementsTab(BuildContext context, WidgetRef ref) {
    final movements = ref.watch(stockMovementsProvider);
    if (movements.isEmpty) {
      return const Center(child: Text('Aucun mouvement de stock'));
    }
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    return ListView.builder(
      itemCount: movements.length,
      itemBuilder: (_, i) {
        final m = movements[i];
        final typeColor = _typeColor(m.type);
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: typeColor.withValues(alpha: 0.15),
              child: Icon(
                _typeIcon(m.type),
                color: typeColor,
                size: 20,
              ),
            ),
            title: Text(m.materialName ?? 'Matière #${m.rawMaterialId}'),
            subtitle: Text(
              '${dateFormat.format(m.createdAt)}  •  ${m.notes ?? ''}',
              style: const TextStyle(fontSize: 12),
            ),
            trailing: Text(
              '${m.quantity.toStringAsFixed(0)} ${m.materialUnit ?? ''}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: m.isIn ? Colors.green : Colors.red,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildReorderTab(BuildContext context, WidgetRef ref) {
    final suggestionsAsync = ref.watch(reorderSuggestionsProvider);
    return suggestionsAsync.when(
      data: (suggestions) {
        if (suggestions.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 64),
                SizedBox(height: 16),
                Text('Tout va bien', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('Aucune matière à réapprovisionner'),
              ],
            ),
          );
        }
        return ListView.builder(
          itemCount: suggestions.length,
          itemBuilder: (_, i) => _reorderTile(context, ref, suggestions[i]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Erreur: $e')),
    );
  }

  Widget _reorderTile(BuildContext context, WidgetRef ref, RawMaterial m) {
    final double suggestedQty = (m.reorderLevel * 2 - m.stockQuantity)
        .clamp(0.0, double.infinity)
        .toDouble();
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Stock: ${m.stockQuantity.toStringAsFixed(0)} ${m.unit}  •  Seuil: ${m.reorderLevel.toStringAsFixed(0)}'),
            Text('À commander: ${suggestedQty.toStringAsFixed(0)} ${m.unit}',
                style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
            if (m.supplierId != null) Text('Fournisseur: ${m.supplierId}'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(
              onPressed: () => _quickAddStock(context, ref, m, suggestedQty),
              child: const Text('Ajouter'),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.message, color: Colors.green),
              tooltip: 'Contacter le fournisseur (WhatsApp/SMS)',
              onPressed: () => _contactSupplier(context, m),
            ),
          ],
        ),
      ),
    );
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'purchase': return Colors.green;
      case 'production': return Colors.blue;
      case 'order': return Colors.orange;
      case 'adjustment': return Colors.purple;
      case 'damage': return Colors.red;
      default: return Colors.grey;
    }
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'purchase': return Icons.shopping_bag;
      case 'production': return Icons.factory;
      case 'order': return Icons.receipt;
      case 'adjustment': return Icons.edit;
      case 'damage': return Icons.warning;
      default: return Icons.inventory;
    }
  }

  Future<void> _showDialog(BuildContext context, WidgetRef ref,
      RawMaterial? m, List<Supplier> suppliers) async {
    final nameC = TextEditingController(text: m?.name ?? '');
    final unitC = TextEditingController(text: m?.unit ?? 'kg');
    final reorderC =
        TextEditingController(text: m?.reorderLevel.toString() ?? '0');
    final minStockC =
        TextEditingController(text: m?.minStock.toString() ?? '0');
    final maxStockC =
        TextEditingController(text: m?.maxStock.toString() ?? '0');
    final leadTimeC =
        TextEditingController(text: m?.reorderLeadTimeDays.toString() ?? '3');
    final batchC = TextEditingController(text: m?.batchNumber ?? '');
    final expiryC = TextEditingController(text: m?.expiryDate ?? '');
    int? selectedSupplier = m?.supplierId;

    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(m == null ? 'Nouvelle matière' : 'Modifier'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: nameC,
                  decoration: const InputDecoration(labelText: 'Nom')),
              TextField(
                  controller: unitC,
                  decoration: const InputDecoration(
                      labelText: 'Unité (kg, L, sac, pièce…)')),
              DropdownButtonFormField<int?>(
                value: selectedSupplier,
                decoration: const InputDecoration(labelText: 'Fournisseur'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Aucun')),
                  ...suppliers.map((s) =>
                      DropdownMenuItem(value: s.id, child: Text(s.name))),
                ],
                onChanged: (v) => selectedSupplier = v,
              ),
              TextField(
                  controller: reorderC,
                  decoration: const InputDecoration(
                      labelText: "Seuil d'alerte (0 = désactivé)"),
                  keyboardType: TextInputType.number),
              TextField(
                  controller: minStockC,
                  decoration: const InputDecoration(
                      labelText: 'Stock critique (0 = désactivé)'),
                  keyboardType: TextInputType.number),
              TextField(
                  controller: maxStockC,
                  decoration: const InputDecoration(
                      labelText: 'Stock max (0 = désactivé)'),
                  keyboardType: TextInputType.number),
              TextField(
                  controller: leadTimeC,
                  decoration: const InputDecoration(
                      labelText: 'Délai de livraison (jours)'),
                  keyboardType: TextInputType.number),
              TextField(
                  controller: batchC,
                  decoration: const InputDecoration(labelText: 'Numéro de lot')),
              TextField(
                  controller: expiryC,
                  decoration: const InputDecoration(
                      labelText: 'Date d\'expiration (JJ/MM/AAAA)'),
                  keyboardType: TextInputType.datetime),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Enregistrer')),
        ],
      ),
    );

    if (saved == true) {
      final data = RawMaterial(
        id: m?.id,
        name: nameC.text.trim(),
        unit: unitC.text.trim(),
        stockQuantity: m?.stockQuantity ?? 0,
        unitPrice: m?.unitPrice ?? 0,
        supplierId: selectedSupplier,
        reorderLevel: double.tryParse(reorderC.text.trim()) ?? 0,
        minStock: double.tryParse(minStockC.text.trim()) ?? 0,
        maxStock: double.tryParse(maxStockC.text.trim()) ?? 0,
        batchNumber: batchC.text.trim().isEmpty ? null : batchC.text.trim(),
        expiryDate: expiryC.text.trim().isEmpty ? null : expiryC.text.trim(),
        reorderLeadTimeDays: int.tryParse(leadTimeC.text.trim()) ?? 3,
      );
      if (m == null) {
        await ref.read(rawMaterialsProvider.notifier).add(data);
      } else {
        await ref.read(rawMaterialsProvider.notifier).update(data);
      }
    }
  }

  Future<void> _addStock(BuildContext context, WidgetRef ref,
      RawMaterial m, List<Supplier> suppliers) async {
    final qtyC = TextEditingController();
    final priceC = TextEditingController(text: m.unitPrice.toString());
    int? selectedSupplier = m.supplierId;
    final notesC = TextEditingController();
    bool isCredit = false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dlgCtx, setDlgState) => AlertDialog(
        title: Text('Ajouter du stock : ${m.name}'),
        content: SingleChildScrollView(
          child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: qtyC,
                decoration: InputDecoration(labelText: 'Quantité (${m.unit})'),
                keyboardType: TextInputType.number),
            TextField(
                controller: priceC,
                decoration: InputDecoration(
                    labelText: "Prix unitaire (FCFA/${m.unit})"),
                keyboardType: TextInputType.number),
            DropdownButtonFormField<int?>(
              value: selectedSupplier,
              decoration: const InputDecoration(labelText: 'Fournisseur'),
              items: suppliers
                  .map((s) =>
                      DropdownMenuItem(value: s.id, child: Text(s.name)))
                  .toList(),
              onChanged: (v) => selectedSupplier = v,
            ),
            const SizedBox(height: 12),
            const Text('Paiement',
                style: TextStyle(fontWeight: FontWeight.w600)),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Réglé (espèces)'),
                  selected: !isCredit,
                  onSelected: (_) => setDlgState(() => isCredit = false),
                ),
                ChoiceChip(
                  label: const Text('Crédit (à payer)'),
                  selected: isCredit,
                  onSelected: (_) => setDlgState(() => isCredit = true),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
                controller: notesC,
                decoration: const InputDecoration(labelText: 'Référence / Notes')),
          ],
        ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dlgCtx, false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(dlgCtx, true),
              child: const Text('Ajouter')),
        ],
      ),
      ),
    );

    if (saved == true) {
      final qty = double.tryParse(qtyC.text.trim()) ?? 0;
      final price = double.tryParse(priceC.text.trim()) ?? 0;
      if (qty > 0 && selectedSupplier != null) {
        await ref.read(rawMaterialsProvider.notifier).addStock(
              m.id!,
              qty,
              price,
              selectedSupplier!,
              userId: 1,
              amountPaid: isCredit ? 0.0 : null,
              notes: isCredit
                  ? 'Achat à crédit${notesC.text.trim().isEmpty ? '' : ' — ${notesC.text.trim()}'}'
                  : (notesC.text.trim().isEmpty ? null : notesC.text.trim()),
            );
        ref.invalidate(supplierCreditBalancesProvider);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${qty.toStringAsFixed(0)} ${m.unit} ajouté(s) à ${m.name}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _setStock(
      BuildContext context, WidgetRef ref, RawMaterial m) async {
    final qtyC = TextEditingController(text: m.stockQuantity.toString());
    final notesC = TextEditingController();

    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Inventaire physique : ${m.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Stock enregistré: ${m.stockQuantity.toStringAsFixed(0)} ${m.unit}'),
            const SizedBox(height: 8),
            TextField(
              controller: qtyC,
              decoration: InputDecoration(labelText: 'Quantité réelle comptée (${m.unit})'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: notesC,
              decoration: const InputDecoration(labelText: 'Notes (optionnel)'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Valider l\'inventaire')),
        ],
      ),
    );

    if (saved == true) {
      final qty = double.tryParse(qtyC.text.trim());
      if (qty != null) {
        await ref.read(rawMaterialsProvider.notifier).setStock(
              m.id!,
              qty,
              userId: 1,
              notes: notesC.text.trim().isEmpty
                  ? null
                  : notesC.text.trim(),
            );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Stock de ${m.name} mis à jour: $qty ${m.unit}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _quickAddStock(BuildContext context, WidgetRef ref,
      RawMaterial m, double suggestedQty) async {
    final qtyC = TextEditingController(text: suggestedQty.toStringAsFixed(0));
    final priceC = TextEditingController(text: m.unitPrice.toString());

    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Réapprovisionner : ${m.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Stock actuel: ${m.stockQuantity.toStringAsFixed(0)} ${m.unit}'),
            const SizedBox(height: 8),
            Text('Suggéré: ${suggestedQty.toStringAsFixed(0)} ${m.unit}'),
            const SizedBox(height: 8),
            TextField(
                controller: qtyC,
                decoration: InputDecoration(labelText: 'Quantité à commander (${m.unit})'),
                keyboardType: TextInputType.number),
            TextField(
                controller: priceC,
                decoration: InputDecoration(labelText: "Prix unitaire (FCFA/${m.unit})"),
                keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Confirmer')),
        ],
      ),
    );

    if (saved == true) {
      final qty = double.tryParse(qtyC.text.trim()) ?? 0;
      final price = double.tryParse(priceC.text.trim()) ?? 0;
      if (qty > 0 && m.supplierId != null) {
        await ref.read(rawMaterialsProvider.notifier).addStock(
              m.id!,
              qty,
              price,
              m.supplierId!,
              userId: 1,
              notes: 'Réapprovisionnement suggéré',
            );
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$qty ${m.unit} ajouté(s) à ${m.name}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _contactSupplier(BuildContext context, RawMaterial m) async {
    if (m.supplierId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aucun fournisseur associé'), backgroundColor: Colors.orange),
      );
      return;
    }
    final suppliers = ref.read(suppliersProvider);
    final s = suppliers.firstWhere((sup) => sup.id == m.supplierId, orElse: () => throw Exception('Non trouvé'));
    final phone = s.phone.replaceAll(' ', '').replaceAll('-', '');
    // In a real app, launch: https://wa.me/$phone with url_launcher
    // For now show the phone number so the owner can contact the supplier.
    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Contacter ${s.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Téléphone: ${s.phone}'),
            const SizedBox(height: 8),
            Text('WhatsApp: +$phone'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Fermer')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              // Would launch whatsappUrl in production
            },
            child: const Text('Envoyer SMS/WhatsApp'),
          ),
        ],
      ),
    );
  }

  Future<void> _showMovementHistory(
      BuildContext context, WidgetRef ref, int materialId) async {
    final material = ref.read(rawMaterialsProvider).where((m) => m.id == materialId).firstOrNull;
    if (material == null) return;

    final movements = await DatabaseService.getStockMovements(materialId: materialId);
    if (!context.mounted) return;
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Historique : ${material.name}'),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: movements.isEmpty
              ? const Center(child: Text('Aucun mouvement'))
              : ListView.builder(
                  itemCount: movements.length,
                  itemBuilder: (_, i) {
                    final mv = movements[i];
                    return ListTile(
                      title: Text('${mv.quantity.toStringAsFixed(0)} ${material.unit}  •  ${mv.type}'),
                      subtitle: Text('${dateFormat.format(mv.createdAt)}  •  ${mv.notes ?? ''}'),
                      trailing: Text(
                        mv.quantity.toStringAsFixed(0),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: mv.isIn ? Colors.green : Colors.red,
                        ),
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Fermer')),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, RawMaterial m) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmer'),
        content: Text('Supprimer ${m.name} ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok == true) {
      ref.read(rawMaterialsProvider.notifier).delete(m.id!);
    }
  }
}
