import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/localization/app_localizations.dart';
import '../models/customer.dart';
import '../providers/customer_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/customer_tile.dart';
import 'customer_detail_screen.dart';
import '../widgets/admin_popup_menu.dart';

class CustomersScreen extends ConsumerStatefulWidget {
  final bool selectionMode;
  final void Function(Customer)? onSelected;

  const CustomersScreen({super.key, this.selectionMode = false, this.onSelected});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customersAsync = ref.watch(customersNotifierProvider);
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Clients')),
        actions: widget.selectionMode
            ? []
            : [
                if (auth.isAdmin)
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => _showCustomerForm(context, ref, null),
                  ),
                const AdminPopupMenu(),
              ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: context.tr('Rechercher par nom ou téléphone'),
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: customersAsync.when(
              data: (customers) {
                final filtered = _searchCtrl.text.isEmpty
                    ? customers
                    : customers
                        .where((c) =>
                            c.name
                                .toLowerCase()
                                .contains(_searchCtrl.text.toLowerCase()) ||
                            c.phone.contains(_searchCtrl.text))
                        .toList();
                if (filtered.isEmpty) {
                  return Center(child: Text(context.tr('Aucun client')));
                }
                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final c = filtered[i];
                    if (widget.selectionMode) {
                      return CustomerTile(
                        customer: c,
                        onTap: () => Navigator.pop(context, c),
                      );
                    }
                    return ListTile(
                      leading:
                          CircleAvatar(child: Text(c.name[0].toUpperCase())),
                      title: Text(c.name,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(c.phone),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (auth.isAdmin)
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showCustomerForm(context, ref, c),
                            ),
                          if (auth.isAdmin)
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteCustomer(context, ref, c),
                            ),
                        ],
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CustomerDetailScreen(customerId: c.id!),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) =>
                  Center(child: Text('${context.tr('Erreur')}: $e')),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteCustomer(
      BuildContext context, WidgetRef ref, Customer c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(context.tr('Supprimer le client')),
        content: Text(context
            .tr('Supprimer "{name}" ainsi que toutes ses commandes ?')
            .replaceAll('{name}', c.name)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.tr('Annuler'))),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.tr('Supprimer'))),
        ],
      ),
    );
    if (ok == true) {
      ref.read(customersNotifierProvider.notifier).delete(c.id!);
    }
  }

  void _showCustomerForm(
      BuildContext context, WidgetRef ref, Customer? existing) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing != null
            ? context.tr('Modifier le client')
            : context.tr('Nouveau client')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtrl,
                decoration:
                    InputDecoration(labelText: context.tr('Nom')),
                textCapitalization: TextCapitalization.words),
            TextField(
                controller: phoneCtrl,
                decoration:
                    InputDecoration(labelText: context.tr('Téléphone')),
                keyboardType: TextInputType.phone),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(context.tr('Annuler'))),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.isEmpty) return;
              final customer = Customer(
                id: existing?.id,
                name: nameCtrl.text,
                phone: phoneCtrl.text,
              );
              if (existing != null) {
                ref.read(customersNotifierProvider.notifier).update(customer);
              } else {
                ref.read(customersNotifierProvider.notifier).add(customer);
              }
              Navigator.pop(ctx);
            },
            child: Text(context.tr('Enregistrer')),
          ),
        ],
      ),
    );
  }
}
