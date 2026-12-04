import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/supplier_provider.dart';
import '../providers/auth_provider.dart';
import '../models/supplier.dart';

class SuppliersScreen extends ConsumerWidget {
  const SuppliersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suppliers = ref.watch(suppliersProvider);
    final auth = ref.watch(authProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Fournisseurs')),
      floatingActionButton: auth.isAdmin
          ? FloatingActionButton(
              onPressed: () => _showDialog(context, ref, null),
              child: const Icon(Icons.add),
            )
          : null,
      body: suppliers.isEmpty
          ? const Center(child: Text('Aucun fournisseur'))
          : ListView.builder(
              itemCount: suppliers.length,
              itemBuilder: (_, i) => _buildTile(context, ref, suppliers[i]),
            ),
    );
  }

  Widget _buildTile(BuildContext context, WidgetRef ref, Supplier s) {
    final auth = ref.watch(authProvider);
    return ListTile(
      title: Text(s.name),
      subtitle: Text('${s.phone}${s.address != null ? '  •  ${s.address}' : ''}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (auth.isAdmin)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _showDialog(context, ref, s),
            ),
          if (auth.isAdmin)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _delete(context, ref, s),
            ),
        ],
      ),
    );
  }

  Future<void> _showDialog(BuildContext context, WidgetRef ref, Supplier? s) async {
    final nameC = TextEditingController(text: s?.name ?? '');
    final phoneC = TextEditingController(text: s?.phone ?? '');
    final addrC = TextEditingController(text: s?.address ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(s == null ? 'Nouveau fournisseur' : 'Modifier'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameC, decoration: const InputDecoration(labelText: 'Nom')),
            TextField(controller: phoneC, decoration: const InputDecoration(labelText: 'Téléphone'), keyboardType: TextInputType.phone),
            TextField(controller: addrC, decoration: const InputDecoration(labelText: 'Adresse (optionnel)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Enregistrer')),
        ],
      ),
    );

    if (saved == true) {
      final data = Supplier(
        id: s?.id,
        name: nameC.text.trim(),
        phone: phoneC.text.trim(),
        address: addrC.text.trim().isEmpty ? null : addrC.text.trim(),
      );
      if (s == null) {
        await ref.read(suppliersProvider.notifier).add(data);
      } else {
        await ref.read(suppliersProvider.notifier).update(data);
      }
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Supplier s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmer'),
        content: Text('Supprimer ${s.name} ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok == true) {
      ref.read(suppliersProvider.notifier).delete(s.id!);
    }
  }
}
