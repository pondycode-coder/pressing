import 'package:flutter/material.dart';
import '../models/service.dart';

class LineItem {
  final Service service;
  int quantity;

  LineItem({required this.service, this.quantity = 1});

  double get subtotal => service.price * quantity;
}

class LineItemCard extends StatelessWidget {
  final LineItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  const LineItemCard({
    super.key,
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.service.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14)),
                  Text(
                    '${item.service.price.toStringAsFixed(2)}F x ${item.quantity}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
            ),
            Text(
              '${item.subtotal.toStringAsFixed(2)}F',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.remove_circle_outline, size: 20),
              onPressed: item.quantity > 1 ? onDecrement : onRemove,
            ),
            Text('${item.quantity}'),
            IconButton(
              icon: const Icon(Icons.add_circle_outline, size: 20),
              onPressed: onIncrement,
            ),
          ],
        ),
      ),
    );
  }
}
