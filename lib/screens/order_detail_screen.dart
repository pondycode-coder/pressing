import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/localization/app_localizations.dart';
import '../providers/order_provider.dart';
import '../models/order_item.dart';
import '../widgets/status_chip.dart';
import 'receipt_screen.dart';

class OrderDetailScreen extends ConsumerWidget {
  final int orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailProvider(orderId));
    final itemsAsync = ref.watch(orderItemsProvider(orderId));
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('${context.tr('Commande #')}$orderId'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
      body: orderAsync.when(
        data: (order) {
          if (order == null) {
            return Center(child: Text(context.tr('Commande introuvable')));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${context.tr('Commande #')}${order.id}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                          StatusChip(status: order.status),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('${context.tr('Client')}: ${order.customerName}'),
                      Text(
                          '${context.tr('Créée le')}: ${dateFormat.format(order.createdAt)}'),
                      Text(
                          '${context.tr('Livraison prévue')}: ${DateFormat('dd/MM/yyyy').format(order.pickupDate)}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(context.tr('Articles'),
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              itemsAsync.when(
                data: (items) => Column(
                  children: items
                      .map((item) => Card(
                            child: ListTile(
                              title: Text(item.serviceName),
                              subtitle: Text(
                                  '${item.unitPrice.toStringAsFixed(2)}F x ${item.quantity}'),
                              trailing: Text(
                                  '${item.subtotal.toStringAsFixed(2)}F',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                            ),
                          ))
                      .toList(),
                ),
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('${context.tr('Erreur')}: $e'),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _row(context.tr('Total'),
                          '${order.total.toStringAsFixed(2)}F'),
                      _row(context.tr('Reçu'),
                          '${order.cashReceived.toStringAsFixed(2)}F'),
                      _row(context.tr('Rendu'),
                          '${order.changeGiven.toStringAsFixed(2)}F'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              if (order.status != 'Livré')
                Row(
                  children: [
                    if (order.status == 'En préparation')
                      Expanded(
                        child: FilledButton(
                          onPressed: () => _updateStatus(context, ref, orderId, 'Emballé'),
                          child: Text(context.tr('Marquer Emballé')),
                        ),
                      ),
                    if (order.status == 'Emballé')
                      Expanded(
                        child: FilledButton(
                          onPressed: () => _updateStatusWithStock(
                              context, ref, orderId, 'Prêt pour retrait', itemsAsync),
                          child: Text(context.tr('Marquer Prêt pour retrait')),
                        ),
                      ),
                    if (order.status == 'Prêt pour retrait') ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _updateStatus(context, ref, orderId, 'Livré'),
                          child: Text(context.tr('Marquer Livré')),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            itemsAsync.whenData((items) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ReceiptScreen(
                                      order: order, items: items),
                                ),
                              );
                            });
                          },
                          child: Text(context.tr('Voir le reçu')),
                        ),
                      ),
                    ],
                  ],
                ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('${context.tr('Erreur')}: $e')),
      ),
    );
  }

  Future<void> _updateStatus(
      BuildContext context, WidgetRef ref, int orderId, String status) async {
    try {
      await ref.read(ordersNotifierProvider.notifier).updateStatus(orderId, status);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${context.tr('Statut mis à jour')}: $status'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${context.tr('Erreur')}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _updateStatusWithStock(
    BuildContext context,
    WidgetRef ref,
    int orderId,
    String status,
    AsyncValue<List<OrderItem>> itemsAsync,
  ) async {
    // Show confirmation dialog explaining stock will be consumed
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('Confirmer la préparation')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr(
                'Marquer comme prêt consommera les matières premières selon les dosages définis.')),
            const SizedBox(height: 12),
            ...?itemsAsync.whenOrNull(data: (items) => items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text('• ${item.serviceName} × ${item.quantity}',
                      style: const TextStyle(fontSize: 13)),
                ))),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.tr('Annuler')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.tr('Confirmer')),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await _updateStatus(context, ref, orderId, status);
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('Supprimer la commande')),
        content: Text(
            context.tr(
                'Cette action est irréversible. Les revenus du jour seront mis à jour.')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(context.tr('Annuler'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              ref.read(ordersNotifierProvider.notifier).deleteOrder(orderId);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: Text(context.tr('Supprimer')),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 15)),
          Text(value,
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        ],
      ),
    );
  }
}
