import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/localization/app_localizations.dart';
import '../providers/auth_provider.dart';

/// Menu d'actions ( ⋮ ) : verrouillage de session et saisie du code admin.
/// La navigation vers les écrans de gestion se fait via la grille
/// « Fonctionnalités » du tableau de bord.
class AdminPopupMenu extends ConsumerWidget {
  const AdminPopupMenu({super.key});

  void _showPinDialog(BuildContext context, WidgetRef ref) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('Code admin')),
        content: TextField(
          controller: ctrl,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: context.tr('Entrez le code PIN'),
            border: const OutlineInputBorder(),
          ),
          maxLength: 6,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(context.tr('Annuler'))),
          FilledButton(
            onPressed: () async {
              final ok = await ref.read(authProvider.notifier).login(ctrl.text);
              if (!ctx.mounted) return;
              if (ok) {
                Navigator.pop(ctx);
              } else {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(
                    content: Text(context.tr('Code PIN incorrect')),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: Text(context.tr('Valider')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);

    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      onSelected: (v) {
        switch (v) {
          case 'admin':
            _showPinDialog(context, ref);
            break;
          case 'lock':
            ref.read(authProvider.notifier).logout();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.tr('Session verrouillée'))),
            );
            break;
        }
      },
      itemBuilder: (_) {
        if (auth.isAdmin) {
          return [
            PopupMenuItem(
              value: 'lock',
              child: ListTile(
                leading: const Icon(Icons.lock),
                title: Text(context.tr('Verrouiller')),
                dense: true,
              ),
            ),
          ];
        }
        return [
          const PopupMenuItem(
            value: 'admin',
            child: ListTile(
              leading: Icon(Icons.admin_panel_settings),
              title: Text('Admin'),
              dense: true,
            ),
          ),
        ];
      },
    );
  }
}
