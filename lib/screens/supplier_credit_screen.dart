import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/supplier_provider.dart';
import '../providers/auth_provider.dart';

/// Tracks what the shop owes to suppliers (credit purchases) and lets the
/// owner record payments, including Mobile Money references.
class SupplierCreditScreen extends ConsumerWidget {
  const SupplierCreditScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balancesAsync = ref.watch(supplierCreditBalancesProvider);
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crédit fournisseurs'),
        backgroundColor: Colors.orange.shade700,
      ),
      body: balancesAsync.when(
        data: (balances) {
          if (balances.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 64),
                  SizedBox(height: 16),
                  Text('Aucune dette envers les fournisseurs',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  Text('Tous les achats sont réglés',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }
          final totalDue = balances.fold(
              0.0, (sum, b) => sum + (b['balanceDue'] as num).toDouble());
          return Column(
            children: [
              Card(
                margin: const EdgeInsets.all(16),
                color: Colors.orange.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text('Total dû aux fournisseurs',
                          style: TextStyle(fontSize: 14, color: Colors.grey)),
                      const SizedBox(height: 8),
                      Text(
                        '${totalDue.toStringAsFixed(0)} FCFA',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.orange.shade800),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: balances.length,
                  itemBuilder: (_, i) =>
                      _buildBalanceTile(context, ref, balances[i], auth.isAdmin),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
      ),
    );
  }

  Widget _buildBalanceTile(BuildContext context, WidgetRef ref,
      Map<String, dynamic> balance, bool isAdmin) {
    final name = balance['name'] as String;
    final phone = balance['phone'] as String? ?? '';
    final totalPurchased = (balance['totalPurchased'] as num).toDouble();
    final totalPaid = (balance['totalPaid'] as num).toDouble();
    final due = (balance['balanceDue'] as num).toDouble();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.orange.shade100,
          child: const Icon(Icons.business, color: Colors.orange),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
            'Achat: ${totalPurchased.toStringAsFixed(0)}  •  Payé: ${totalPaid.toStringAsFixed(0)}  •  $phone'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${due.toStringAsFixed(0)} F',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade700,
                  fontSize: 15),
            ),
            if (isAdmin)
              SizedBox(
                height: 28,
                child: TextButton(
                  onPressed: () => _recordPayment(context, ref, balance),
                  child: const Text('Payer',
                      style: TextStyle(fontSize: 12)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _recordPayment(
      BuildContext context, WidgetRef ref, Map<String, dynamic> balance) async {
    final supplierId = balance['id'] as int;
    final name = balance['name'] as String;
    final due = (balance['balanceDue'] as num).toDouble();
    final amountC = TextEditingController(text: due.toStringAsFixed(0));
    final refC = TextEditingController();
    String method = 'mobile';
    String operator = 'mtn';

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Payer $name'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Dû: ${due.toStringAsFixed(0)} FCFA',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                TextField(
                  controller: amountC,
                  decoration: const InputDecoration(
                      labelText: 'Montant payé (FCFA)',
                      border: OutlineInputBorder()),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Espèces'),
                        value: 'cash',
                        groupValue: method,
                        onChanged: (v) =>
                            setDialogState(() => method = v ?? 'cash'),
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text('Mobile Money'),
                        value: 'mobile',
                        groupValue: method,
                        onChanged: (v) =>
                            setDialogState(() => method = v ?? 'mobile'),
                      ),
                    ),
                  ],
                ),
                if (method == 'mobile') ...[
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('MTN'),
                        selected: operator == 'mtn',
                        onSelected: (_) =>
                            setDialogState(() => operator = 'mtn'),
                      ),
                      ChoiceChip(
                        label: const Text('Orange'),
                        selected: operator == 'orange',
                        onSelected: (_) =>
                            setDialogState(() => operator = 'orange'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: refC,
                    decoration: const InputDecoration(
                        labelText: 'Référence transaction',
                        border: OutlineInputBorder()),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Annuler')),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      final amount = double.tryParse(amountC.text.trim()) ?? 0;
      if (amount <= 0) return;
      await ref.read(suppliersProvider.notifier).recordPayment(
            supplierId,
            amount,
            paymentReference: refC.text.trim().isEmpty ? null : refC.text.trim(),
            paymentMethod: method == 'mobile' ? 'mobile_$operator' : method,
          );
      ref.invalidate(supplierCreditBalancesProvider);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Paiement de ${amount.toStringAsFixed(0)} FCFA enregistré'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}
