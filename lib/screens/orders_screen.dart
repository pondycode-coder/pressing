import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/localization/app_localizations.dart';
import '../providers/order_provider.dart';
import '../widgets/order_card.dart';
import '../widgets/status_chip.dart';
import 'order_detail_screen.dart';
import '../widgets/admin_popup_menu.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  String _filter = 'Toutes';

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(_filter == 'Toutes'
        ? allOrdersProvider
        : ordersByStatusProvider(_filter));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Commandes')),
        actions: [
          const AdminPopupMenu(),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: ['Toutes', 'En préparation', 'Emballé', 'Prêt pour retrait', 'Livré']
                  .map((f) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(context.tr(statusDisplayLabel(f)),
                              style: const TextStyle(fontSize: 12)),
                          selected: _filter == f,
                          onSelected: (_) => setState(() => _filter = f),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(allOrdersProvider);
          ref.invalidate(ordersByStatusProvider(_filter));
        },
        child: ordersAsync.when(
          data: (orders) {
            if (orders.isEmpty) {
              return Center(child: Text(context.tr('Aucune commande')));
            }
            return ListView.builder(
              itemCount: orders.length,
              itemBuilder: (_, i) {
                final o = orders[i];
                return OrderCard(
                  order: o,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrderDetailScreen(orderId: o.id!),
                      ),
                    ).then((_) => ref.invalidate(allOrdersProvider));
                  },
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) =>
              Text('${context.tr('Erreur')}: $e'),
        ),
      ),
    );
  }
}
