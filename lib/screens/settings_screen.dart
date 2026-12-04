import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'dart:io';
import '../core/database/database_service.dart';
import '../core/localization/app_localizations.dart';
import '../core/constants/seed_dosages.dart';
import '../providers/recipe_provider.dart';
import '../providers/order_provider.dart';
import '../providers/service_provider.dart';
import '../providers/customer_provider.dart';
import '../providers/auth_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Paramètres'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(Icons.coffee, size: 48, color: Colors.brown[400]),
                  const SizedBox(height: 12),
                  Text(context.tr("Achetez-moi un café"),
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(
                    context.tr(
                        "Si cette application vous est utile, vous pouvez me soutenir en m'offrant un café."),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      '+237 674 667 234',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Orange Money / Mobile Money',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  const _LanguageSelector(),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(context.tr('Sauvegarde et restauration'),
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.backup, color: Colors.blue),
              title: Text(context.tr('Sauvegarder la base de données')),
              subtitle: Text(context.tr('Exportez vos données vers un fichier')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _backupDatabase(context),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.restore, color: Colors.green),
              title: Text(context.tr('Restaurer une sauvegarde')),
              subtitle: Text(context.tr('Importez un fichier de sauvegarde')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _restoreDatabase(context, ref),
            ),
          ),
          const SizedBox(height: 24),
          Text(context.tr('Données d\'exemple'),
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.science, color: Colors.teal),
              title: Text(context.tr('Charger les dosages d\'exemple')),
              subtitle: Text(context.tr(
                  'Dosages produits pour les articles (détergent, adoucissant...)')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _loadExampleDosages(context, ref),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.playlist_remove, color: Colors.red),
              title: Text(context.tr('Supprimer tous les dosages')),
              subtitle: Text(context.tr('Vide la liste des dosages par article')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _clearDosages(context, ref),
            ),
          ),
          const SizedBox(height: 24),
          Text(context.tr('Sécurité'),
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.lock_reset, color: Colors.orange),
              title: Text(context.tr('Changer le code PIN')),
              subtitle: Text(context.tr('Modifier le code d\'accès admin')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _changePin(context, ref),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_sweep, color: Colors.red),
              title: Text(context.tr('Effacer toutes les données')),
              subtitle: Text(context.tr(
                  'Supprimer toutes les commandes, clients, produits et données')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _clearAllData(context, ref),
            ),
          ),
          const SizedBox(height: 24),
          Text(context.tr('À propos'),
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Servicexpress'),
              subtitle: const Text('Version 1.0.0'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.storage),
              title: Text(context.tr('Base de données locale')),
              subtitle:
                  Text(context.tr('Toutes les données sont stockées localement')),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _loadExampleDosages(BuildContext context, WidgetRef ref) async {
    try {
      final created = await loadExampleDosages();
      ref.invalidate(recipeProvider);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(created > 0
              ? context
                  .tr("Dosages d'exemple chargés ({n} articles)")
                  .replaceAll('{n}', '$created')
              : context.tr('Les dosages sont déjà définis')),
          backgroundColor: created > 0 ? Colors.green : Colors.blue,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('${context.tr('Erreur')}: $e'),
            backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _clearDosages(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('Supprimer tous les dosages')),
        content: Text(
          context.tr(
              'Tous les dosages par article seront supprimés. Voulez-vous continuer ?'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(context.tr('Annuler'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.tr('Supprimer')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await clearAllDosages();
    ref.invalidate(recipeProvider);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('Tous les dosages ont été supprimés')),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _backupDatabase(BuildContext context) async {
    try {
      final dbPath = await getDatabasesPath();
      final source = p.join(dbPath, 'servicexpress.db');

      if (!File(source).existsSync()) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.tr('Base de données introuvable'))),
          );
        }
        return;
      }

      final bytes = await File(source).readAsBytes();
      final timestamp =
          DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
      if (!context.mounted) return;
      final result = await FilePicker.platform.saveFile(
        dialogTitle: context.tr('Sauvegarder la base de données'),
        fileName: 'servicexpress_backup_$timestamp.db',
        type: FileType.any,
        bytes: bytes,
      );

      if (result == null) return;
      if (!context.mounted) return;

      final sizeKB = (bytes.length / 1024).toStringAsFixed(1);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context
                .tr('Sauvegarde réussie ({size} Ko)')
                .replaceAll('{size}', sizeKB)),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${context.tr('Erreur')}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _restoreDatabase(BuildContext context, WidgetRef ref) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        dialogTitle: context.tr('Sélectionner une sauvegarde'),
        type: FileType.any,
      );

      if (result == null || result.files.single.path == null) return;
      if (!context.mounted) return;

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(context.tr('Restaurer')),
          content: Text(
            context.tr(
                'La restauration remplacera toutes les données actuelles. Voulez-vous continuer ?'),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(context.tr('Annuler'))),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(context.tr('Restaurer')),
            ),
          ],
        ),
      );

      if (confirmed != true) return;
      if (!context.mounted) return;

      await DatabaseService.database;
      final dbPath = await getDatabasesPath();
      final dest = p.join(dbPath, 'servicexpress.db');

      await File(result.files.single.path!).copy(dest);
      if (!context.mounted) return;

      ref.invalidate(ordersNotifierProvider);
      ref.invalidate(servicesNotifierProvider);
      ref.invalidate(customersNotifierProvider);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Restauration réussie')),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${context.tr('Erreur')}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _clearAllData(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('Effacer toutes les données')),
        content: Text(
          context.tr(
              'Cette action supprimera définitivement toutes les commandes, clients, produits, dosages, matières premières, fournisseurs et données de préparation. Les services par défaut seront recréés.\n\nVoulez-vous continuer ?'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(context.tr('Annuler'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.tr('Tout effacer')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (!context.mounted) return;

    await DatabaseService.clearAllData();
    ref.invalidate(ordersNotifierProvider);
    ref.invalidate(servicesNotifierProvider);
    ref.invalidate(customersNotifierProvider);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('Toutes les données ont été effacées')),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _changePin(BuildContext context, WidgetRef ref) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('Changer le code PIN')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: context.tr('Code PIN actuel'),
                border: const OutlineInputBorder(),
              ),
              maxLength: 6,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: newCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: context.tr('Nouveau code PIN'),
                border: const OutlineInputBorder(),
              ),
              maxLength: 6,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: confirmCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: context.tr('Confirmer le nouveau code'),
                border: const OutlineInputBorder(),
              ),
              maxLength: 6,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(context.tr('Annuler'))),
          FilledButton(
            onPressed: () async {
              if (newCtrl.text != confirmCtrl.text) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(
                    content: Text(
                        context.tr('Les nouveaux codes ne correspondent pas')),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }
              if (newCtrl.text.length < 4) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(
                    content: Text(context
                        .tr('Le code PIN doit avoir au moins 4 chiffres')),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }
              final stored = await DatabaseService.getSetting('admin_pin');
              if (!ctx.mounted) return;
              if (currentCtrl.text != stored) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(
                    content: Text(context.tr('Code PIN actuel incorrect')),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }
              await ref.read(authProvider.notifier).changePin(newCtrl.text);
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(context.tr('Code PIN modifié avec succès')),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: Text(context.tr('Enregistrer')),
          ),
        ],
      ),
    );
  }
}

class _LanguageSelector extends ConsumerWidget {
  const _LanguageSelector();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final selected = locale.languageCode == 'en' ? 'en' : 'fr';
    return DropdownButtonFormField<String>(
      value: selected,
      decoration: InputDecoration(labelText: context.tr('Langue / Language')),
      items: const [
        DropdownMenuItem(value: 'fr', child: Text('Français')),
        DropdownMenuItem(value: 'en', child: Text('English')),
      ],
      onChanged: (String? value) async {
        if (value == null) return;
        await ref.read(localeProvider.notifier).setLanguage(value);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Langue enregistrée')),
            backgroundColor: Colors.green,
          ),
        );
      },
    );
  }
}
