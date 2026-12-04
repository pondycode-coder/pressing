import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/localization/app_localizations.dart';
import '../models/service.dart';
import '../providers/service_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/admin_popup_menu.dart';

class ServicesScreen extends ConsumerWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicesAsync = ref.watch(servicesNotifierProvider);
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Articles')),
        actions: [
          const AdminPopupMenu(),
        ],
      ),
      floatingActionButton: auth.isAdmin
          ? FloatingActionButton(
              onPressed: () => _showServiceForm(context, ref, null),
              child: const Icon(Icons.add),
            )
          : null,
      body: servicesAsync.when(
        data: (services) {
          final grouped = <String, List<Service>>{};
          for (final s in services) {
            grouped.putIfAbsent(s.category, () => []).add(s);
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: grouped.entries.map((entry) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.key,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  ...entry.value.map((s) => Card(
                        child: ListTile(
                          title: Text(s.name),
                          subtitle: Text(
                              '${s.price.toStringAsFixed(2)}F ${context.tr(s.pricingMode)}'),
                          trailing: auth.isAdmin
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, size: 20),
                                      onPressed: () => _showServiceForm(
                                          context, ref, s),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, size: 20,
                                          color: Colors.red),
                                      onPressed: () => _confirmDelete(
                                          context, ref, s),
                                    ),
                                  ],
                                )
                              : null,
                        ),
                      )),
                  const SizedBox(height: 16),
                ],
              );
            }).toList(),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: Text('${context.tr('Erreur')}: $e')),
      ),
    );
  }

  void _showServiceForm(BuildContext context, WidgetRef ref, Service? existing) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final priceCtrl =
        TextEditingController(text: existing?.price.toString() ?? '');
    final pricingCtrl =
        TextEditingController(text: existing?.pricingMode ?? 'par pièce');
    final categoryCtrl =
        TextEditingController(text: existing?.category ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing != null
            ? context.tr('Modifier le produit')
            : context.tr('Nouveau produit')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: nameCtrl,
                  decoration:
                      InputDecoration(labelText: context.tr('Nom')),
                  textCapitalization: TextCapitalization.sentences),
              TextField(
                  controller: priceCtrl,
                  decoration:
                      InputDecoration(labelText: context.tr('Prix (F)')),
                  keyboardType: TextInputType.number),
              TextField(
                  controller: pricingCtrl,
                  decoration: InputDecoration(
                      labelText: context.tr('Mode de tarification')),
                  textCapitalization: TextCapitalization.sentences),
              TextField(
                  controller: categoryCtrl,
                  decoration:
                      InputDecoration(labelText: context.tr('Catégorie')),
                  textCapitalization: TextCapitalization.sentences),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(context.tr('Annuler'))),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.isEmpty || priceCtrl.text.isEmpty) return;
              final service = Service(
                id: existing?.id,
                name: nameCtrl.text,
                price: double.tryParse(priceCtrl.text) ?? 0,
                pricingMode: pricingCtrl.text,
                category: categoryCtrl.text,
              );
              if (existing != null) {
                ref.read(servicesNotifierProvider.notifier).update(service);
              } else {
                ref.read(servicesNotifierProvider.notifier).add(service);
              }
              Navigator.pop(ctx);
            },
            child: Text(context.tr('Enregistrer')),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, Service s) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('Supprimer')),
        content: Text(
            context.tr('Supprimer "{name}" ?').replaceAll('{name}', s.name)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(context.tr('Annuler'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              ref.read(servicesNotifierProvider.notifier).delete(s.id!);
              Navigator.pop(ctx);
            },
            child: Text(context.tr('Supprimer')),
          ),
        ],
      ),
    );
  }
}
