import 'package:flutter/material.dart';
import '../core/localization/app_localizations.dart';
import '../models/service.dart';

class ServicePickerTile extends StatelessWidget {
  final Service service;
  final bool selected;
  final VoidCallback onTap;

  const ServicePickerTile({
    super.key,
    required this.service,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: selected
          ? Theme.of(context).colorScheme.primaryContainer
          : null,
      child: ListTile(
        onTap: onTap,
        title: Text(service.name, style: const TextStyle(fontSize: 14)),
        subtitle: Text(
          '${service.price.toStringAsFixed(2)}F ${context.tr(service.pricingMode)}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: selected
            ? const Icon(Icons.check_circle, color: Colors.green)
            : null,
      ),
    );
  }
}
