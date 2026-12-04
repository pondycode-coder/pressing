import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/localization/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../providers/raw_material_provider.dart';
import '../providers/supplier_provider.dart';
import '../widgets/order_card.dart';
import '../widgets/status_chip.dart';
import 'order_detail_screen.dart';
import 'raw_materials_screen.dart';
import 'report_screen.dart';
import 'suppliers_screen.dart';
import 'supplier_credit_screen.dart';
import 'recipes_screen.dart';
import 'production_screen.dart';
import 'manual_screen.dart';
import 'settings_screen.dart';
import 'backup_screen.dart';
import '../widgets/admin_popup_menu.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final revenueAsync = ref.watch(todayRevenueProvider);
    final ordersAsync = ref.watch(todayOrdersProvider);
    final countsAsync = ref.watch(ordersCountByStatusProvider);
    final lowStockAsync = ref.watch(lowStockProvider);
    final stockValueAsync = ref.watch(stockValueProvider);
    final creditBalancesAsync = ref.watch(supplierCreditBalancesProvider);
    final isAdmin = ref.watch(authProvider).isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Servicexpress"),
        actions: [
          const AdminPopupMenu(),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(todayRevenueProvider);
          ref.invalidate(todayOrdersProvider);
          ref.invalidate(ordersCountByStatusProvider);
          ref.invalidate(lowStockProvider);
          ref.invalidate(stockValueProvider);
          ref.invalidate(supplierCreditBalancesProvider);
          ref.invalidate(reorderSuggestionsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            revenueAsync.when(
              data: (rev) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(context.tr("Chiffre d'affaires aujourd'hui"),
                          style: const TextStyle(
                              fontSize: 14, color: Colors.grey)),
                      const SizedBox(height: 8),
                      Text(
                        '${rev.toStringAsFixed(2)}F',
                        style: Theme.of(context)
                            .textTheme
                            .headlineLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              loading: () => const Card(
                  child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: CircularProgressIndicator()))),
              error: (e, _) => Card(
                  child: Padding(
                      padding: EdgeInsets.all(20),
                        child: Text('${context.tr('Erreur')}: $e'))),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: stockValueAsync.when(
                    data: (value) => Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Icon(Icons.inventory_2,
                                color: Colors.teal, size: 22),
                            const SizedBox(height: 8),
                            Text(
                              '${value.toStringAsFixed(0)}F',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text(context.tr('Valeur du stock'),
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.grey)),
                          ],
                        ),
                      ),
                    ),
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: creditBalancesAsync.when(
                    data: (balances) {
                      final total = balances.fold(
                          0.0,
                          (sum, b) =>
                              sum + (b['balanceDue'] as num).toDouble());
                      return Card(
                        color: total > 0 ? Colors.orange.shade50 : null,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              const Icon(Icons.account_balance_wallet,
                                  color: Colors.orange, size: 22),
                              const SizedBox(height: 8),
                              Text(
                                '${total.toStringAsFixed(0)}F',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: total > 0
                                        ? Colors.orange.shade800
                                        : Colors.green),
                              ),
                              Text(context.tr('Dû aux fournisseurs'),
                                  style: const TextStyle(
                                      fontSize: 11, color: Colors.grey)),
                            ],
                          ),
                        ),
                      );
                    },
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            lowStockAsync.when(
              data: (low) => low.isEmpty
                  ? const SizedBox.shrink()
                  : Card(
                      color: Colors.orange.shade50,
                      child: ListTile(
                        leading: const Icon(Icons.warning_amber_rounded,
                            color: Colors.orange),
                        title: Text(
                          low.length == 1
                              ? '${low.first.name} : ${context.tr('stock bas')}'
                              : '${low.length} ${context.tr('matières premières en stock bas')}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          low.map((m) => '${m.name} (${m.stockQuantity} ${m.unit})').join(' • '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const RawMaterialsScreen()),
                        ),
                      ),
                    ),
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 16),
            countsAsync.when(
              data: (counts) => Row(
                children: counts.entries.map((e) {
                  Color color;
                  switch (e.key) {
                    case 'En préparation':
                      color = Colors.orange;
                      break;
                    case 'Emballé':
                      color = Colors.green;
                      break;
                    case 'Prêt pour retrait':
                      color = Colors.teal;
                      break;
                    case 'Livré':
                      color = Colors.grey;
                      break;
                    default:
                      color = Colors.blueGrey;
                  }
                  return Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Column(
                          children: [
                            Text('${e.value}',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: color)),
                            const SizedBox(height: 4),
                            Text(context.tr(statusDisplayLabel(e.key)),
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[600])),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('${context.tr('Erreur')}: $e'),
            ),
            ...[
              const SizedBox(height: 24),
              Text(context.tr('Fonctionnalités'),
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.0,
                children: [
                  _FeatureTile(
                    label: context.tr('Fournisseurs'),
                    icon: Icons.business,
                    color: Colors.indigo,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const SuppliersScreen()),
                    ),
                  ),
                  if (isAdmin)
                    _FeatureTile(
                      label: context.tr('Crédit fournisseurs'),
                      icon: Icons.account_balance_wallet,
                      color: Colors.orange,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const SupplierCreditScreen()),
                      ),
                    ),
                  _FeatureTile(
                    label: context.tr('Matières Premières'),
                    icon: Icons.inventory_2,
                    color: Colors.teal,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const RawMaterialsScreen()),
                    ),
                  ),
                  _FeatureTile(
                    label: context.tr('Dosages'),
                    icon: Icons.science,
                    color: Colors.orange,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RecipesScreen()),
                    ),
                  ),
                  _FeatureTile(
                    label: context.tr('Préparations'),
                    icon: Icons.local_laundry_service,
                    color: Colors.purple,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ProductionScreen()),
                    ),
                  ),
                  if (isAdmin) ...[
                    _FeatureTile(
                      label: context.tr('Rapports'),
                      icon: Icons.bar_chart,
                      color: Colors.blue,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ReportScreen()),
                      ),
                    ),
                    _FeatureTile(
                      label: context.tr('Manuel'),
                      icon: Icons.menu_book,
                      color: Colors.brown,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ManualScreen()),
                      ),
                    ),
                    _FeatureTile(
                      label: context.tr('Paramètres'),
                      icon: Icons.settings,
                      color: Colors.blueGrey,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const SettingsScreen()),
                      ),
                    ),
                    _FeatureTile(
                      label: context.tr('Sauvegarde'),
                      icon: Icons.backup,
                      color: Colors.green,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const BackupScreen()),
                      ),
                    ),
                  ],
                ],
              ),
            ],
            const SizedBox(height: 24),
            Text(context.tr('Commandes récentes'),
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ordersAsync.when(
              data: (orders) => orders.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(
                          child: Text(
                              context.tr("Aucune commande aujourd'hui"))),
                    )
                  : Column(
                      children: orders
                          .map((o) => OrderCard(
                                order: o,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        OrderDetailScreen(orderId: o.id!),
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('${context.tr('Erreur')}: $e'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _FeatureTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 26),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
