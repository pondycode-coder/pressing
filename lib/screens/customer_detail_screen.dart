import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/localization/app_localizations.dart';
import '../providers/customer_provider.dart';
import '../widgets/order_card.dart';
import 'order_detail_screen.dart';

class CustomerDetailScreen extends ConsumerWidget {
  final int customerId;

  const CustomerDetailScreen({super.key, required this.customerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(customerOrdersProvider(customerId));
    final customersAsync = ref.watch(customersNotifierProvider);

    final customer = customersAsync.whenOrNull(
      data: (list) => list.where((c) => c.id == customerId).firstOrNull,
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(customer?.name ?? context.tr('Client')),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (customer != null)
            Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      child: Text(customer.name[0].toUpperCase(),
                          style: const TextStyle(fontSize: 24)),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(customer.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge),
                        const SizedBox(height: 4),
                        Text(customer.phone,
                            style: TextStyle(color: Colors.grey[600])),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(context.tr('Historique des commandes'),
                style: Theme.of(context).textTheme.titleMedium),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ordersAsync.when(
              data: (orders) {
                if (orders.isEmpty) {
                  return Center(child: Text(context.tr('Aucune commande')));
                }
                final last5 = orders.take(5).toList();
                final totalSpent =
                    orders.fold(0.0, (sum, o) => sum + o.total);
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        '${context.tr('Total dépensé')}: ${totalSpent.toStringAsFixed(2)}F  |  ${orders.length} ${context.tr('commande(s)')}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView(
                        children: last5
                            .map((o) => OrderCard(
                                  order: o,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => OrderDetailScreen(
                                          orderId: o.id!),
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                    ),
                  ],
                );
              },
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) =>
                  Center(child: Text('${context.tr('Erreur')}: $e')),
            ),
          ),
        ],
      ),
    );
  }
}
