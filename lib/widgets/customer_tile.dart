import 'package:flutter/material.dart';
import '../models/customer.dart';

class CustomerTile extends StatelessWidget {
  final Customer customer;
  final VoidCallback? onTap;
  final bool compact;

  const CustomerTile({
    super.key,
    required this.customer,
    this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(child: Text(customer.name[0].toUpperCase())),
      title: Text(customer.name,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: compact ? 14 : 16,
          )),
      subtitle: Text(customer.phone),
    );
  }
}
