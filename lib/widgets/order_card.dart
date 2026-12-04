import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/localization/app_localizations.dart';
import '../models/order.dart';
import 'status_chip.dart';

class OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;

  const OrderCard({super.key, required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          child: Text('#${order.id}', style: const TextStyle(fontSize: 14)),
        ),
        title: Text(order.customerName,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          '${dateFormat.format(order.createdAt)}  —  ${order.total.toStringAsFixed(2)}F  —  ${_paymentMethodLabel(context, order.paymentMethod)}',
        ),
        trailing: StatusChip(status: order.status),
      ),
    );
  }

  String _paymentMethodLabel(BuildContext context, String method) {
    switch (method) {
      case 'cash':
        return context.tr('Espèces');
      case 'mobile':
        return context.tr('Mobile Money');
      default:
        return method;
    }
  }
}
