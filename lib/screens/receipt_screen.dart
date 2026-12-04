import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/localization/app_localizations.dart';
import '../models/order.dart';
import '../models/order_item.dart';

class ReceiptScreen extends StatelessWidget {
  final Order order;
  final List<OrderItem> items;

  const ReceiptScreen({super.key, required this.order, required this.items});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');
    final pickupDate = dateFormat.format(order.pickupDate);
    final orderDate = dateFormat.format(order.createdAt);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(context.tr('Reçu', 'Receipt')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Column(
              children: [
                Text("Servicexpress",
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(context.tr('Pressing & Blanchisserie'),
                    style: TextStyle(color: Colors.grey[600])),
                const Divider(height: 32),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${context.tr('Commande #')}${order.id}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              Text(orderDate, style: TextStyle(color: Colors.grey[600])),
            ],
          ),
          const SizedBox(height: 8),
          Text('${context.tr('Client')}: ${order.customerName}',
              style: const TextStyle(fontSize: 15)),
          const Divider(height: 24),
          ...items.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(item.serviceName,
                          style: const TextStyle(fontSize: 14)),
                    ),
                    Text('x${item.quantity}',
                        style: TextStyle(color: Colors.grey[600])),
                    const SizedBox(width: 16),
                    Text('${item.subtotal.toStringAsFixed(2)}F',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              )),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.tr('Total'),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              Text('${order.total.toStringAsFixed(2)}F',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.tr('Reçu')),
              Text('${order.cashReceived.toStringAsFixed(2)}F'),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.tr('Rendu')),
              Text('${order.changeGiven.toStringAsFixed(2)}F'),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(context.tr('Paiement')),
              Text(_paymentMethodLabel(order.paymentMethod),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          if (order.paymentReference != null &&
              order.paymentReference!.isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(context.tr('Référence')),
                Text(order.paymentReference!),
              ],
            ),
          if (order.customerPhone != null && order.customerPhone!.isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(context.tr('Téléphone')),
                Text(order.customerPhone!),
              ],
            ),
          const Divider(height: 32),
          Center(
            child: Column(
              children: [
                Text('${context.tr('Date de livraison')}: $pickupDate',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 16)),
                const SizedBox(height: 16),
                Text(context.tr('Merci de votre confiance'),
                    style: const TextStyle(
                        fontSize: 18,
                        fontStyle: FontStyle.italic,
                        color: Colors.blueGrey)),
              ],
            ),
          ),
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: () =>
                Navigator.popUntil(context, (route) => route.isFirst),
            icon: const Icon(Icons.home),
            label: Text(context.tr("Retour à l'accueil")),
          ),
        ],
      ),
    );
  }

  String _paymentMethodLabel(String method) {
    switch (method) {
      case 'cash':
        return 'Espèces';
      case 'mobile_mtn':
        return 'MTN Mobile Money';
      case 'mobile_orange':
        return 'Orange Money';
      case 'mobile_wave':
        return 'Wave';
      case 'mobile':
        return 'Mobile Money';
      default:
        return method;
    }
  }
}
