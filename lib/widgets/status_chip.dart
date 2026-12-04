import 'package:flutter/material.dart';
import '../core/localization/app_localizations.dart';

/// Libellés courts affichés pour certains statuts. La valeur stockée en base
/// reste inchangée ("En préparation", "Prêt pour retrait", ...) ; seul le
/// texte affiché est raccourci.
const Map<String, String> _statusShortLabels = {
  'En préparation': 'Préparation',
  'Prêt pour retrait': 'Retrait',
};

/// Retourne le libellé d'affichage (raccourci) d'un statut de commande.
String statusDisplayLabel(String status) =>
    _statusShortLabels[status] ?? status;

class StatusChip extends StatelessWidget {
  final String status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        context.tr(statusDisplayLabel(status)),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }
}
