import '../database/database_service.dart';

Future<void> seedDemoData() async {
  final suppliers = await DatabaseService.getSuppliers();
  if (suppliers.isNotEmpty) return;

  final db = await DatabaseService.database;

  // --- Suppliers ---
  final sup1 = await db.insert('suppliers', {
    'name': 'Distri-Produits SARL',
    'phone': '677889900',
    'address': 'Douala, Akwa',
  });
  final sup2 = await db.insert('suppliers', {
    'name': 'Pressing Pro Cameroun',
    'phone': '699112233',
    'address': 'Yaoundé, Mvan',
  });
  final sup3 = await db.insert('suppliers', {
    'name': 'Fournitures Blanchisserie SPRL',
    'phone': '655443322',
    'address': 'Bafoussam, Centre',
  });

  // --- Raw Materials ---
  final rm1 = await db.insert('raw_materials', {
    'name': 'Détergent liquide',
    'unit': 'L',
    'stockQuantity': 50,
    'unitPrice': 1500,
    'supplierId': sup1,
  });
  final rm2 = await db.insert('raw_materials', {
    'name': 'Adoucissant',
    'unit': 'L',
    'stockQuantity': 30,
    'unitPrice': 2000,
    'supplierId': sup1,
  });
  final rm3 = await db.insert('raw_materials', {
    'name': 'Détachant',
    'unit': 'L',
    'stockQuantity': 10,
    'unitPrice': 3500,
    'supplierId': sup2,
  });
  final rm4 = await db.insert('raw_materials', {
    'name': 'Sacs de livraison',
    'unit': 'sac',
    'stockQuantity': 200,
    'unitPrice': 500,
    'supplierId': sup3,
  });
  await db.insert('raw_materials', {
    'name': 'Eau de javel',
    'unit': 'L',
    'stockQuantity': 20,
    'unitPrice': 800,
    'supplierId': sup1,
  });
  await db.insert('raw_materials', {
    'name': 'Produit nettoyage à sec',
    'unit': 'L',
    'stockQuantity': 15,
    'unitPrice': 5000,
    'supplierId': sup2,
  });

  // --- Purchases ---
  final past = DateTime.now().subtract(const Duration(days: 14)).toIso8601String();
  for (final p in [
    {'supplierId': sup1, 'rawMaterialId': rm1, 'quantity': 50, 'unitPrice': 1500},
    {'supplierId': sup1, 'rawMaterialId': rm2, 'quantity': 30, 'unitPrice': 2000},
    {'supplierId': sup2, 'rawMaterialId': rm3, 'quantity': 10, 'unitPrice': 3500},
    {'supplierId': sup3, 'rawMaterialId': rm4, 'quantity': 200, 'unitPrice': 500},
  ]) {
    await db.insert('purchases', {
      ...p,
      'date': past,
      'amountPaid': p['quantity']! * p['unitPrice']!,
      'paymentMethod': 'cash',
    });
  }

  // --- Sample customer & order ---
  final cid = await db.insert('customers', {
    'name': 'Hôtel Cameroun Palace',
    'phone': '699554433',
  });
  final now = DateTime.now();
  final oid = await db.insert('orders', {
    'customerId': cid,
    'customerName': 'Hôtel Cameroun Palace',
    'status': 'Livré',
    'total': 7900,
    'cashReceived': 8000,
    'changeGiven': 100,
    'createdAt': now.subtract(const Duration(days: 3)).toIso8601String(),
    'pickupDate': now.subtract(const Duration(days: 1)).toIso8601String(),
  });
  final services = await DatabaseService.getServices();
  String? n(String name) => services.where((s) => s.name == name).firstOrNull?.id.toString();

  await db.insert('order_items', {
    'orderId': oid,
    'serviceId': n('Lavage + Repassage chemise'),
    'serviceName': 'Lavage + Repassage chemise',
    'unitPrice': 700,
    'quantity': 5,
    'subtotal': 3500,
  });
  await db.insert('order_items', {
    'orderId': oid,
    'serviceId': n('Lavage + Repassage pantalon'),
    'serviceName': 'Lavage + Repassage pantalon',
    'unitPrice': 700,
    'quantity': 4,
    'subtotal': 2800,
  });
  await db.insert('order_items', {
    'orderId': oid,
    'serviceId': n('Lavage + Repassage robe'),
    'serviceName': 'Lavage + Repassage robe',
    'unitPrice': 1200,
    'quantity': 1,
    'subtotal': 1200,
  });
  await db.insert('order_items', {
    'orderId': oid,
    'serviceId': n('Draps (1 set)'),
    'serviceName': 'Draps (1 set)',
    'unitPrice': 1000,
    'quantity': 2,
    'subtotal': 2000,
  });
}
