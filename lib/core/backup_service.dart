import 'dart:convert';
import 'dart:io';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'database/database_service.dart';
import '../models/order_item.dart';

class BackupService {
  static Future<Map<String, dynamic>> _collectData() async {
    final services = await DatabaseService.getServices();
    final customers = await DatabaseService.getCustomers();
    final orders = await DatabaseService.getOrders();
    final suppliers = await DatabaseService.getSuppliers();
    final materials = await DatabaseService.getRawMaterials();
    final purchases = await DatabaseService.getPurchases();
    final recipes = await DatabaseService.getRecipes();
    final batches = await DatabaseService.getProductionBatches();
    final movements = await DatabaseService.getStockMovements();

    final orderItems = <OrderItem>[];
    for (final o in orders) {
      if (o.id != null) {
        orderItems.addAll(await DatabaseService.getOrderItems(o.id!));
      }
    }

    return {
      'exportedAt': DateTime.now().toIso8601String(),
      'app': 'servicexpress',
      'version': 8,
      'services': services.map((e) => e.toMap()).toList(),
      'customers': customers.map((e) => e.toMap()).toList(),
      'orders': orders.map((e) => e.toMap()).toList(),
      'orderItems': orderItems.map((e) => e.toMap()).toList(),
      'suppliers': suppliers.map((e) => e.toMap()).toList(),
      'rawMaterials': materials.map((e) => e.toMap()).toList(),
      'purchases': purchases.map((e) => e.toMap()).toList(),
      'recipes': recipes.map((e) => e.toMap()).toList(),
      'productionBatches': batches.map((e) => e.toMap()).toList(),
      'stockMovements': movements.map((e) => e.toMap()).toList(),
    };
  }

  static Future<String> exportJson() async {
    final data = await _collectData();
    final json = const JsonEncoder.withIndent('  ').convert(data);
    final dir = await getApplicationDocumentsDirectory();
    final fileName =
        'servicexpress_backup_${DateTime.now().toIso8601String().replaceAll(':', '-')}.json';
    final file = File(p.join(dir.path, fileName));
    await file.writeAsString(json);
    return file.path;
  }

  static Future<String> exportCsv() async {
    final orders = await DatabaseService.getOrders();
    final rows = <List<dynamic>>[
      ['ID', 'Client', 'Date', 'Statut', 'Total', 'Reçu', 'Monnaie']
    ];
    for (final o in orders) {
      rows.add([
        o.id,
        o.customerName,
        o.createdAt,
        o.status,
        o.total,
        o.cashReceived,
        o.changeGiven,
      ]);
    }
    final csv = rows
        .map((r) => r.map((c) => '"${c.toString().replaceAll('"', '""')}"').join(','))
        .join('\n');
    final dir = await getApplicationDocumentsDirectory();
    final fileName =
        'servicexpress_orders_${DateTime.now().toIso8601String().replaceAll(':', '-')}.csv';
    final file = File(p.join(dir.path, fileName));
    await file.writeAsString(csv);
    return file.path;
  }

  static Future<void> shareJson() async {
    final path = await exportJson();
    await Share.shareXFiles([XFile(path)],
        text: 'Sauvegarde Servicexpress');
  }

  static Future<void> shareCsv() async {
    final path = await exportCsv();
    await Share.shareXFiles([XFile(path)],
        text: 'Export commandes Servicexpress');
  }
}
