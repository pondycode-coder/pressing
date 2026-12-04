import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/backup_service.dart';

class BackupScreen extends ConsumerWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sauvegarde & Export')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Exportez vos données pour les conserver ou les transférer. '
            'La sauvegarde JSON contient toutes les données ; le CSV contient les commandes.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          _buildTile(
            context,
            icon: Icons.share,
            title: 'Partager la sauvegarde complète (JSON)',
            subtitle: 'Toutes les données via une application',
            onTap: () async {
              await _run(context, BackupService.shareJson,
                  'Sauvegarde partagée');
            },
          ),
          _buildTile(
            context,
            icon: Icons.download,
            title: 'Enregistrer la sauvegarde (JSON)',
            subtitle: 'Écrit un fichier sur l’appareil',
            onTap: () async {
              final path = await _run(context, BackupService.exportJson,
                  'Sauvegarde enregistrée');
              if (path != null && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Fichier : $path')),
                );
              }
            },
          ),
          _buildTile(
            context,
            icon: Icons.table_chart,
            title: 'Exporter les commandes (CSV)',
            subtitle: 'Pour Excel / tableur',
            onTap: () async {
              await _run(context, BackupService.shareCsv, 'CSV exporté');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTile(BuildContext context,
      {required IconData icon,
      required String title,
      required String subtitle,
      required VoidCallback onTap}) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Future<T?> _run<T>(BuildContext context, Future<T> Function() fn,
      String successMsg) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('Veuillez patienter…'),
          ],
        ),
      ),
    );
    try {
      final result = await fn();
      if (context.mounted) Navigator.pop(context);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(successMsg)));
      }
      return result;
    } catch (e) {
      if (context.mounted) Navigator.pop(context);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e'), backgroundColor: Colors.red),
        );
      }
      return null;
    }
  }
}
