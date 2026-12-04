import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/database/database_service.dart';
import '../providers/auth_provider.dart';

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  DateTime _from = DateTime.now();
  DateTime _to = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);

    if (!auth.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Rapports')),
        body: const Center(child: Text('Accès non autorisé')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Rapports')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: _dateField('Du', _from, (d) {
                      if (d != null) setState(() => _from = d);
                    }),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _dateField('Au', _to, (d) {
                      if (d != null) setState(() => _to = d);
                    }),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildSummary(),
        ],
      ),
    );
  }

  Widget _dateField(
      String label, DateTime date, ValueChanged<DateTime?> onPick) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2020),
          lastDate: DateTime.now().add(const Duration(days: 1)),
        );
        onPick(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_today, size: 18),
          border: const OutlineInputBorder(),
        ),
        child: Text(DateFormat('dd/MM/yyyy').format(date)),
      ),
    );
  }

  Widget _buildSummary() {
    final endOfDay = DateTime(_to.year, _to.month, _to.day, 23, 59, 59);
    final startOfDay = DateTime(_from.year, _from.month, _from.day);

    return FutureBuilder(
      future: _loadReportData(startOfDay, endOfDay),
      builder: (ctx, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(child: Text('Erreur: ${snap.error}'));
        }
        final data = snap.data as _ReportData;
        return Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text('Chiffre d\'affaires',
                        style: TextStyle(fontSize: 14, color: Colors.grey)),
                    Text('${data.revenue.toStringAsFixed(0)} FCFA',
                        style: Theme.of(context)
                            .textTheme
                            .headlineLarge
                            ?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text('Coût des préparations',
                        style: TextStyle(fontSize: 14, color: Colors.grey)),
                    Text('${data.productionCost.toStringAsFixed(0)} FCFA',
                        style: Theme.of(context)
                            .textTheme
                            .headlineLarge
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                        'Achats MP: ${data.rawMaterialCost.toStringAsFixed(0)} FCFA',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: Colors.grey)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text('Marge bénéficiaire',
                        style: TextStyle(fontSize: 14, color: Colors.grey)),
                    Text(
                        '${(data.revenue - data.productionCost).toStringAsFixed(0)} FCFA',
                        style: Theme.of(context)
                            .textTheme
                            .headlineLarge
                            ?.copyWith(fontWeight: FontWeight.bold,
                                color: Colors.green.shade700)),
                    if (data.revenue > 0)
                      Text(
                          '${((data.revenue - data.productionCost) / data.revenue * 100).toStringAsFixed(1)}% de marge',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: Colors.green.shade600)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text('Commandes',
                        style: TextStyle(fontSize: 14, color: Colors.grey)),
                    Text('${data.orderCount}',
                        style: Theme.of(context)
                            .textTheme
                            .headlineLarge
                            ?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            if (data.serviceRevenue.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Détail par produit',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: data.serviceRevenue.entries.map((e) {
                    final pct = data.revenue > 0
                        ? (e.value / data.revenue * 100).toStringAsFixed(1)
                        : '0.0';
                    return ListTile(
                      title: Text(e.key),
                      trailing: Text(
                        '${e.value.toStringAsFixed(0)} FCFA  ($pct%)',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Future<_ReportData> _loadReportData(DateTime from, DateTime to) async {
    final revenue = await DatabaseService.getRevenueByDateRange(from, to);
    final orders = await DatabaseService.getOrdersByDateRange(from, to);
    final serviceRevenue =
        await DatabaseService.getServiceRevenueByDateRange(from, to);
    final rawMaterialCost =
        await DatabaseService.getTotalRawMaterialCost(from, to);
    final productionCost =
        await DatabaseService.getProductionCostByDateRange(from, to);
    return _ReportData(
      revenue: revenue,
      orderCount: orders.length,
      serviceRevenue: serviceRevenue,
      rawMaterialCost: rawMaterialCost,
      productionCost: productionCost,
    );
  }
}

class _ReportData {
  final double revenue;
  final int orderCount;
  final Map<String, double> serviceRevenue;
  final double rawMaterialCost;
  final double productionCost;

  _ReportData({
    required this.revenue,
    required this.orderCount,
    required this.serviceRevenue,
    this.rawMaterialCost = 0,
    this.productionCost = 0,
  });
}