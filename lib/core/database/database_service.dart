import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import '../../models/service.dart';
import '../../models/customer.dart';
import '../../models/order.dart';
import '../../models/order_item.dart';
import '../../models/supplier.dart';
import '../../models/raw_material.dart';
import '../../models/purchase.dart';
import '../../models/recipe.dart';
import '../../models/production_batch.dart';
import '../../models/stock_movement.dart';
import '../constants/seed_data.dart';

class DatabaseService {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'servicexpress.db');
    return openDatabase(
      path,
      version: 8,
      onCreate: _createTables,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE services (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        pricingMode TEXT NOT NULL,
        category TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customerId INTEGER NOT NULL,
        customerName TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'En préparation',
        total REAL NOT NULL,
        cashReceived REAL NOT NULL,
        changeGiven REAL NOT NULL,
        paymentMethod TEXT NOT NULL DEFAULT 'cash',
        paymentReference TEXT,
        customerPhone TEXT,
        createdAt TEXT NOT NULL,
        pickupDate TEXT NOT NULL,
        FOREIGN KEY (customerId) REFERENCES customers(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        orderId INTEGER NOT NULL,
        serviceId INTEGER NOT NULL,
        serviceName TEXT NOT NULL,
        unitPrice REAL NOT NULL,
        quantity INTEGER NOT NULL,
        subtotal REAL NOT NULL,
        FOREIGN KEY (orderId) REFERENCES orders(id),
        FOREIGN KEY (serviceId) REFERENCES services(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
    await db.insert('settings', {'key': 'admin_pin', 'value': '1234'});
    await db.execute('''
      CREATE TABLE suppliers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        address TEXT NOT NULL DEFAULT ''
      )
    ''');
    await db.execute('''
      CREATE TABLE raw_materials (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        unit TEXT NOT NULL,
        stockQuantity REAL NOT NULL DEFAULT 0,
        unitPrice REAL NOT NULL DEFAULT 0,
        supplierId INTEGER,
        reorderLevel REAL NOT NULL DEFAULT 0,
        minStock REAL NOT NULL DEFAULT 0,
        maxStock REAL NOT NULL DEFAULT 0,
        batchNumber TEXT,
        expiryDate TEXT,
        reorderLeadTimeDays INTEGER NOT NULL DEFAULT 3,
        FOREIGN KEY (supplierId) REFERENCES suppliers(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE purchases (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        supplierId INTEGER NOT NULL,
        rawMaterialId INTEGER NOT NULL,
        quantity REAL NOT NULL,
        unitPrice REAL NOT NULL,
        amountPaid REAL NOT NULL DEFAULT 0,
        paymentReference TEXT,
        paymentMethod TEXT,
        date TEXT NOT NULL,
        FOREIGN KEY (supplierId) REFERENCES suppliers(id),
        FOREIGN KEY (rawMaterialId) REFERENCES raw_materials(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE recipes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        serviceId INTEGER NOT NULL UNIQUE,
        FOREIGN KEY (serviceId) REFERENCES services(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE recipe_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        recipeId INTEGER NOT NULL,
        rawMaterialId INTEGER NOT NULL,
        quantityPerUnit REAL NOT NULL,
        FOREIGN KEY (recipeId) REFERENCES recipes(id),
        FOREIGN KEY (rawMaterialId) REFERENCES raw_materials(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE production_batches (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        serviceId INTEGER NOT NULL,
        quantityProduced REAL NOT NULL,
        totalCost REAL NOT NULL,
        date TEXT NOT NULL,
        FOREIGN KEY (serviceId) REFERENCES services(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE production_usages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        batchId INTEGER NOT NULL,
        rawMaterialId INTEGER NOT NULL,
        quantityUsed REAL NOT NULL,
        unitCostAtTime REAL NOT NULL,
        FOREIGN KEY (batchId) REFERENCES production_batches(id),
        FOREIGN KEY (rawMaterialId) REFERENCES raw_materials(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE stock_movements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        rawMaterialId INTEGER NOT NULL,
        type TEXT NOT NULL,
        quantity REAL NOT NULL,
        unitCost REAL NOT NULL DEFAULT 0,
        referenceId INTEGER,
        referenceType TEXT,
        userId INTEGER,
        notes TEXT,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (rawMaterialId) REFERENCES raw_materials(id)
      )
    ''');
    for (final s in defaultServices) {
      await db.insert('services', s);
    }
  }

  static Future<void> _onUpgrade(Database db, int oldV, int newV) async {
    if (oldV < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS settings (
          key TEXT PRIMARY KEY,
          value TEXT NOT NULL
        )
      ''');
await db.insert('settings', {'key': 'admin_pin', 'value': '1234'});
    await db.insert('settings', {'key': 'language', 'value': 'fr'});
    }
    if (oldV < 3) {
      await db.execute(
          "UPDATE orders SET status = 'En fabrication' WHERE status = 'En cours'");
      await db.execute(
          "UPDATE orders SET status = 'Emballé' WHERE status = 'Prêt'");
      await db.execute(
          "UPDATE orders SET status = 'Livré' WHERE status = 'Récupéré'");
    }
    if (oldV < 4) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS suppliers (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          phone TEXT NOT NULL,
          address TEXT NOT NULL DEFAULT ''
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS raw_materials (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          unit TEXT NOT NULL,
          stockQuantity REAL NOT NULL DEFAULT 0,
          unitPrice REAL NOT NULL DEFAULT 0,
          supplierId INTEGER,
          reorderLevel REAL NOT NULL DEFAULT 0,
          FOREIGN KEY (supplierId) REFERENCES suppliers(id)
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS purchases (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          supplierId INTEGER NOT NULL,
          rawMaterialId INTEGER NOT NULL,
          quantity REAL NOT NULL,
          unitPrice REAL NOT NULL,
          date TEXT NOT NULL,
          FOREIGN KEY (supplierId) REFERENCES suppliers(id),
          FOREIGN KEY (rawMaterialId) REFERENCES raw_materials(id)
        )
      ''');
    }
    if (oldV < 5) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS recipes (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          serviceId INTEGER NOT NULL UNIQUE,
          FOREIGN KEY (serviceId) REFERENCES services(id)
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS recipe_items (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          recipeId INTEGER NOT NULL,
          rawMaterialId INTEGER NOT NULL,
          quantityPerUnit REAL NOT NULL,
          FOREIGN KEY (recipeId) REFERENCES recipes(id),
          FOREIGN KEY (rawMaterialId) REFERENCES raw_materials(id)
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS production_batches (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          serviceId INTEGER NOT NULL,
          quantityProduced REAL NOT NULL,
          totalCost REAL NOT NULL,
          date TEXT NOT NULL,
          FOREIGN KEY (serviceId) REFERENCES services(id)
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS production_usages (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          batchId INTEGER NOT NULL,
          rawMaterialId INTEGER NOT NULL,
          quantityUsed REAL NOT NULL,
          unitCostAtTime REAL NOT NULL,
          FOREIGN KEY (batchId) REFERENCES production_batches(id),
          FOREIGN KEY (rawMaterialId) REFERENCES raw_materials(id)
        )
      ''');
    }
    if (oldV < 6) {
      await db.execute(
          'ALTER TABLE raw_materials ADD COLUMN reorderLevel REAL NOT NULL DEFAULT 0');
    }
    if (oldV < 7) {
      await db.execute(
          "UPDATE orders SET status = 'En préparation' WHERE status = 'En fabrication'");
    }
    if (oldV < 8) {
      await db.execute('''ALTER TABLE raw_materials ADD COLUMN minStock REAL NOT NULL DEFAULT 0''');
      await db.execute('''ALTER TABLE raw_materials ADD COLUMN maxStock REAL NOT NULL DEFAULT 0''');
      await db.execute('''ALTER TABLE raw_materials ADD COLUMN batchNumber TEXT''');
      await db.execute('''ALTER TABLE raw_materials ADD COLUMN expiryDate TEXT''');
      await db.execute('''ALTER TABLE raw_materials ADD COLUMN reorderLeadTimeDays INTEGER NOT NULL DEFAULT 3''');
      await db.execute('''ALTER TABLE purchases ADD COLUMN amountPaid REAL NOT NULL DEFAULT 0''');
      await db.execute('''ALTER TABLE purchases ADD COLUMN paymentReference TEXT''');
      await db.execute('''ALTER TABLE purchases ADD COLUMN paymentMethod TEXT''');
      await db.execute('''ALTER TABLE orders ADD COLUMN paymentMethod TEXT NOT NULL DEFAULT 'cash' ''');
      await db.execute('''ALTER TABLE orders ADD COLUMN paymentReference TEXT''');
      await db.execute('''ALTER TABLE orders ADD COLUMN customerPhone TEXT''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS stock_movements (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          rawMaterialId INTEGER NOT NULL,
          type TEXT NOT NULL,
          quantity REAL NOT NULL,
          unitCost REAL NOT NULL DEFAULT 0,
          referenceId INTEGER,
          referenceType TEXT,
          userId INTEGER,
          notes TEXT,
          createdAt TEXT NOT NULL,
          FOREIGN KEY (rawMaterialId) REFERENCES raw_materials(id)
        )
      ''');
    }
  }

  static Future<List<RawMaterial>> getLowStockMaterials() async {
    final db = await database;
    final maps = await db.query('raw_materials',
        where: 'stockQuantity <= reorderLevel AND reorderLevel > 0',
        orderBy: 'name');
    return maps.map((m) => RawMaterial.fromMap(m)).toList();
  }

  // --- Services ---

  static Future<List<Service>> getServices() async {
    final db = await database;
    final maps = await db.query('services', orderBy: 'category, name');
    return maps.map((m) => Service.fromMap(m)).toList();
  }

  static Future<List<Service>> getServicesByCategory(String category) async {
    final db = await database;
    final maps = await db.query('services',
        where: 'category = ?', whereArgs: [category], orderBy: 'name');
    return maps.map((m) => Service.fromMap(m)).toList();
  }

  static Future<List<String>> getCategories() async {
    final db = await database;
    final maps =
        await db.rawQuery('SELECT DISTINCT category FROM services ORDER BY category');
    return maps.map((m) => m['category'] as String).toList();
  }

  static Future<Service> getService(int id) async {
    final db = await database;
    final maps = await db.query('services', where: 'id = ?', whereArgs: [id]);
    return Service.fromMap(maps.first);
  }

  static Future<int> insertService(Service s) async {
    final db = await database;
    return db.insert('services', s.toMap());
  }

  static Future<int> updateService(Service s) async {
    final db = await database;
    return db.update('services', s.toMap(), where: 'id = ?', whereArgs: [s.id]);
  }

  static Future<int> deleteService(int id) async {
    final db = await database;
    return db.delete('services', where: 'id = ?', whereArgs: [id]);
  }

  // --- Customers ---

  static Future<List<Customer>> getCustomers() async {
    final db = await database;
    final maps = await db.query('customers', orderBy: 'name');
    return maps.map((m) => Customer.fromMap(m)).toList();
  }

  static Future<List<Customer>> searchCustomers(String query) async {
    final db = await database;
    final maps = await db.query('customers',
        where: 'name LIKE ? OR phone LIKE ?',
        whereArgs: ['%$query%', '%$query%'],
        orderBy: 'name');
    return maps.map((m) => Customer.fromMap(m)).toList();
  }

  static Future<Customer?> getCustomer(int id) async {
    final db = await database;
    final maps = await db.query('customers', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Customer.fromMap(maps.first);
  }

  static Future<int> insertCustomer(Customer c) async {
    final db = await database;
    return db.insert('customers', c.toMap());
  }

  static Future<int> updateCustomer(Customer c) async {
    final db = await database;
    return db.update('customers', c.toMap(),
        where: 'id = ?', whereArgs: [c.id]);
  }

  static Future<void> deleteCustomer(int id) async {
    final db = await database;
    await db.transaction((txn) async {
      final orders = await txn.query('orders',
          where: 'customerId = ?', whereArgs: [id]);
      for (final o in orders) {
        await txn.delete('order_items',
            where: 'orderId = ?', whereArgs: [o['id']]);
      }
      await txn.delete('orders', where: 'customerId = ?', whereArgs: [id]);
      await txn.delete('customers', where: 'id = ?', whereArgs: [id]);
    });
  }

  // --- Orders ---

  static Future<int> insertOrder(Order o) async {
    final db = await database;
    return db.insert('orders', o.toMap());
  }

  static Future<int> updateOrderStatus(int orderId, String status) async {
    final db = await database;
    return db.update('orders', {'status': status},
        where: 'id = ?', whereArgs: [orderId]);
  }

  static Future<Order?> getOrder(int id) async {
    final db = await database;
    final maps = await db.query('orders', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Order.fromMap(maps.first);
  }

  static Future<List<Order>> getOrders({String? status}) async {
    final db = await database;
    final where = status != null ? 'status = ?' : null;
    final args = status != null ? [status] : null;
    final maps = await db.query('orders',
        where: where, whereArgs: args, orderBy: 'createdAt DESC');
    return maps.map((m) => Order.fromMap(m)).toList();
  }

  static Future<List<Order>> getOrdersByCustomer(int customerId) async {
    final db = await database;
    final maps = await db.query('orders',
        where: 'customerId = ?',
        whereArgs: [customerId],
        orderBy: 'createdAt DESC');
    return maps.map((m) => Order.fromMap(m)).toList();
  }

  static Future<List<Order>> getTodayOrders() async {
    final db = await database;
    final today = DateTime.now();
    final start =
        DateTime(today.year, today.month, today.day).toIso8601String();
    final end = DateTime(today.year, today.month, today.day, 23, 59, 59)
        .toIso8601String();
    final maps = await db.query('orders',
        where: 'createdAt >= ? AND createdAt <= ?',
        whereArgs: [start, end],
        orderBy: 'createdAt DESC');
    return maps.map((m) => Order.fromMap(m)).toList();
  }

  static Future<double> getTodayRevenue() async {
    final today = DateTime.now();
    final start =
        DateTime(today.year, today.month, today.day).toIso8601String();
    final end = DateTime(today.year, today.month, today.day, 23, 59, 59)
        .toIso8601String();
    return _sumRevenueBetween(start, end);
  }

  static Future<double> _sumRevenueBetween(String start, String end) async {
    final db = await database;
    final maps = await db.rawQuery(
        'SELECT COALESCE(SUM(total), 0) as total FROM orders WHERE createdAt >= ? AND createdAt <= ?',
        [start, end]);
    return (maps.first['total'] as num).toDouble();
  }

  static Future<Map<String, int>> getOrdersCountByStatus() async {
    final db = await database;
    final today = DateTime.now();
    final start =
        DateTime(today.year, today.month, today.day).toIso8601String();
    final end = DateTime(today.year, today.month, today.day, 23, 59, 59)
        .toIso8601String();
    final maps = await db.rawQuery('''
      SELECT status, COUNT(*) as count FROM orders
      WHERE createdAt >= ? AND createdAt <= ?
      GROUP BY status
    ''', [start, end]);
    final result = <String, int>{
      'En préparation': 0,
      'Emballé': 0,
      'Prêt pour retrait': 0,
      'Livré': 0,
    };
    for (final m in maps) {
      result[m['status'] as String] = m['count'] as int;
    }
    return result;
  }

  // --- Order Items ---

  static Future<int> insertOrderItem(OrderItem item) async {
    final db = await database;
    return db.insert('order_items', item.toMap());
  }

  static Future<List<OrderItem>> getOrderItems(int orderId) async {
    final db = await database;
    final maps = await db.query('order_items',
        where: 'orderId = ?', whereArgs: [orderId]);
    return maps.map((m) => OrderItem.fromMap(m)).toList();
  }

  static Future<void> deleteOrder(int orderId) async {
    final db = await database;
    await db.delete('order_items', where: 'orderId = ?', whereArgs: [orderId]);
    await db.delete('orders', where: 'id = ?', whereArgs: [orderId]);
  }

  static Future<Order> createFullOrder(
    Order order,
    List<OrderItem> items,
  ) async {
    final db = await database;
    return db.transaction((txn) async {
      final id = await txn.insert('orders', order.toMap());
      for (final item in items) {
        await txn.insert(
            'order_items',
            OrderItem(
              orderId: id,
              serviceId: item.serviceId,
              serviceName: item.serviceName,
              unitPrice: item.unitPrice,
              quantity: item.quantity,
            ).toMap());
      }
      final maps = await txn.query('orders', where: 'id = ?', whereArgs: [id]);
      return Order.fromMap(maps.first);
    });
  }

  // --- Settings ---

  static Future<String?> getSetting(String key) async {
    final db = await database;
    final maps =
        await db.query('settings', where: 'key = ?', whereArgs: [key]);
    if (maps.isEmpty) return null;
    return maps.first['value'] as String;
  }

  static Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert('settings', {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // --- Reports ---

  static Future<List<Order>> getOrdersByDateRange(
      DateTime start, DateTime end) async {
    final db = await database;
    final s = start.toIso8601String();
    final e = end.toIso8601String();
    final maps = await db.query('orders',
        where: 'createdAt >= ? AND createdAt <= ?',
        whereArgs: [s, e],
        orderBy: 'createdAt DESC');
    return maps.map((m) => Order.fromMap(m)).toList();
  }

  static Future<double> getRevenueByDateRange(
      DateTime start, DateTime end) async {
    final s = start.toIso8601String();
    final e = end.toIso8601String();
    return _sumRevenueBetween(s, e);
  }

  static Future<Map<String, double>> getServiceRevenueByDateRange(
      DateTime start, DateTime end) async {
    final db = await database;
    final s = start.toIso8601String();
    final e = end.toIso8601String();
    final maps = await db.rawQuery('''
      SELECT oi.serviceName, SUM(oi.subtotal) as total
      FROM order_items oi
      INNER JOIN orders o ON o.id = oi.orderId
      WHERE o.createdAt >= ? AND o.createdAt <= ?
      GROUP BY oi.serviceName
      ORDER BY total DESC
    ''', [s, e]);
    final result = <String, double>{};
    for (final m in maps) {
      result[m['serviceName'] as String] = (m['total'] as num).toDouble();
    }
    return result;
  }

  // --- Suppliers ---

  static Future<List<Supplier>> getSuppliers() async {
    final db = await database;
    final maps = await db.query('suppliers', orderBy: 'name');
    return maps.map((m) => Supplier.fromMap(m)).toList();
  }

  static Future<int> insertSupplier(Supplier s) async {
    final db = await database;
    return db.insert('suppliers', s.toMap());
  }

  static Future<void> updateSupplier(Supplier s) async {
    final db = await database;
    await db
        .update('suppliers', s.toMap(), where: 'id = ?', whereArgs: [s.id]);
  }

  static Future<void> deleteSupplier(int id) async {
    final db = await database;
    await db.delete('suppliers', where: 'id = ?', whereArgs: [id]);
  }

  // --- Raw Materials ---

  static Future<List<RawMaterial>> getRawMaterials() async {
    final db = await database;
    final maps = await db.query('raw_materials', orderBy: 'name');
    return maps.map((m) => RawMaterial.fromMap(m)).toList();
  }

  static Future<int> insertRawMaterial(RawMaterial m) async {
    final db = await database;
    return db.insert('raw_materials', m.toMap());
  }

  static Future<void> updateRawMaterial(RawMaterial m) async {
    final db = await database;
    await db.update(
        'raw_materials', m.toMap(), where: 'id = ?', whereArgs: [m.id]);
  }

  static Future<void> deleteRawMaterial(int id) async {
    final db = await database;
    await db.delete('raw_materials', where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> addStock(
      int materialId, double qty, double price, int supplierId,
      {double? amountPaid}) async {
    final db = await database;
    await db.insert('purchases', {
      'supplierId': supplierId,
      'rawMaterialId': materialId,
      'quantity': qty,
      'unitPrice': price,
      'date': DateTime.now().toIso8601String(),
      // Default to fully paid (cash purchase). Pass 0 for credit.
      'amountPaid': amountPaid ?? qty * price,
      'paymentMethod': amountPaid == 0 ? null : 'cash',
    });
    await db.rawUpdate(
      'UPDATE raw_materials SET stockQuantity = stockQuantity + ?, unitPrice = ? WHERE id = ?',
      [qty, price, materialId],
    );
  }

  static Future<void> setStock(int materialId, double qty) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE raw_materials SET stockQuantity = ? WHERE id = ?',
      [qty, materialId],
    );
  }

  // --- Purchases ---

  static Future<List<Purchase>> getPurchases() async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT p.*, s.name as supplierName, r.name as materialName
      FROM purchases p
      LEFT JOIN suppliers s ON s.id = p.supplierId
      LEFT JOIN raw_materials r ON r.id = p.rawMaterialId
      ORDER BY p.date DESC
    ''');
    return maps.map((m) => Purchase.fromMap(m)).toList();
  }

  // --- Profit Report ---

  static Future<double> getTotalRawMaterialCost(
      DateTime start, DateTime end) async {
    final db = await database;
    final s = start.toIso8601String();
    final e = end.toIso8601String();
    final maps = await db.rawQuery('''
      SELECT COALESCE(SUM(quantity * unitPrice), 0) as total
      FROM purchases
      WHERE date >= ? AND date <= ?
    ''', [s, e]);
    return (maps.first['total'] as num).toDouble();
  }

  // --- Recipes ---

  static Future<List<Recipe>> getRecipes() async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT r.*, s.name as serviceName
      FROM recipes r
      INNER JOIN services s ON s.id = r.serviceId
      ORDER BY s.name
    ''');
    return maps.map((m) => Recipe.fromMap(m)).toList();
  }

  static Future<Recipe?> getRecipe(int serviceId) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT r.*, s.name as serviceName
      FROM recipes r
      INNER JOIN services s ON s.id = r.serviceId
      WHERE r.serviceId = ?
    ''', [serviceId]);
    if (maps.isEmpty) return null;
    final recipe = Recipe.fromMap(maps.first);
    final items = await db.rawQuery('''
      SELECT ri.*, rm.name as materialName, rm.unit as materialUnit
      FROM recipe_items ri
      INNER JOIN raw_materials rm ON rm.id = ri.rawMaterialId
      WHERE ri.recipeId = ?
    ''', [recipe.id]);
    recipe.items.addAll(items.map((m) => RecipeItem.fromMap(m)));
    return recipe;
  }

  static Future<int> saveRecipe(int serviceId, List<RecipeItem> items) async {
    final db = await database;
    return db.transaction((txn) async {
      // Check if recipe exists
      final existing = await txn.query('recipes',
          where: 'serviceId = ?', whereArgs: [serviceId]);
      int recipeId;
      if (existing.isEmpty) {
        recipeId = await txn.insert('recipes', {'serviceId': serviceId});
      } else {
        recipeId = existing.first['id'] as int;
        await txn.delete('recipe_items',
            where: 'recipeId = ?', whereArgs: [recipeId]);
      }
      for (final item in items) {
        await txn.insert('recipe_items', {
          'recipeId': recipeId,
          'rawMaterialId': item.rawMaterialId,
          'quantityPerUnit': item.quantityPerUnit,
        });
      }
      return recipeId;
    });
  }

  static Future<void> deleteRecipe(int serviceId) async {
    final db = await database;
    final existing = await db.query('recipes',
        where: 'serviceId = ?', whereArgs: [serviceId]);
    if (existing.isNotEmpty) {
      final recipeId = existing.first['id'] as int;
      await db.delete('recipe_items',
          where: 'recipeId = ?', whereArgs: [recipeId]);
      await db.delete('recipes', where: 'id = ?', whereArgs: [recipeId]);
    }
  }

  // --- Production ---

  static Future<ProductionBatch> createProduction(
      int serviceId, double quantity) async {
    final db = await database;
    final recipe = await getRecipe(serviceId);
    if (recipe == null || recipe.items.isEmpty) {
      throw Exception('Aucun dosage défini pour ce article');
    }

    return db.transaction((txn) async {
      double totalCost = 0;
      final usages = <ProductionUsage>[];

      for (final item in recipe.items) {
        final qtyNeeded = item.quantityPerUnit * quantity;
        // Get current unit price
        final mats = await txn.query('raw_materials',
            where: 'id = ?', whereArgs: [item.rawMaterialId]);
        if (mats.isEmpty) {
          throw Exception('Matière première ${item.materialName} introuvable');
        }
        final currentPrice = (mats.first['unitPrice'] as num).toDouble();
        final stock = (mats.first['stockQuantity'] as num).toDouble();

        if (stock < qtyNeeded) {
          throw Exception(
              'Stock insuffisant pour ${item.materialName}: besoin $qtyNeeded, disponible $stock');
        }

        final cost = qtyNeeded * currentPrice;
        totalCost += cost;

        await txn.rawUpdate(
          'UPDATE raw_materials SET stockQuantity = stockQuantity - ? WHERE id = ?',
          [qtyNeeded, item.rawMaterialId],
        );

        usages.add(ProductionUsage(
          rawMaterialId: item.rawMaterialId,
          quantityUsed: qtyNeeded,
          unitCostAtTime: currentPrice,
          batchId: 0,
        ));
      }

      final batchId = await txn.insert('production_batches', {
        'serviceId': serviceId,
        'quantityProduced': quantity,
        'totalCost': totalCost,
        'date': DateTime.now().toIso8601String(),
      });

      for (final u in usages) {
        await txn.insert('production_usages', {
          'batchId': batchId,
          'rawMaterialId': u.rawMaterialId,
          'quantityUsed': u.quantityUsed,
          'unitCostAtTime': u.unitCostAtTime,
        });
      }

      return ProductionBatch(
        id: batchId,
        serviceId: serviceId,
        quantityProduced: quantity,
        totalCost: totalCost,
      );
    });
  }

  static Future<List<ProductionBatch>> getProductionBatches({
    DateTime? start,
    DateTime? end,
  }) async {
    final db = await database;
    String? where;
    List<dynamic>? args;
    if (start != null && end != null) {
      where = 'p.date >= ? AND p.date <= ?';
      args = [start.toIso8601String(), end.toIso8601String()];
    }
    final maps = await db.rawQuery('''
      SELECT p.*, s.name as serviceName
      FROM production_batches p
      INNER JOIN services s ON s.id = p.serviceId
      ${where != null ? 'WHERE $where' : ''}
      ORDER BY p.date DESC
    ''', args);
    return maps.map((m) => ProductionBatch.fromMap(m)).toList();
  }

  static Future<List<ProductionUsage>> getProductionUsages(int batchId) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT u.*, rm.name as materialName, rm.unit as materialUnit
      FROM production_usages u
      INNER JOIN raw_materials rm ON rm.id = u.rawMaterialId
      WHERE u.batchId = ?
    ''', [batchId]);
    return maps.map((m) => ProductionUsage.fromMap(m)).toList();
  }

  static Future<double> getProductionCostByDateRange(
      DateTime start, DateTime end) async {
    final db = await database;
    final s = start.toIso8601String();
    final e = end.toIso8601String();
    final maps = await db.rawQuery('''
      SELECT COALESCE(SUM(totalCost), 0) as total
      FROM production_batches
      WHERE date >= ? AND date <= ?
    ''', [s, e]);
    return (maps.first['total'] as num).toDouble();
  }

  static Future<void> deleteProductionBatch(int batchId) async {
    final db = await database;
    // Get usages to restore stock
    final usages = await db.query('production_usages',
        where: 'batchId = ?', whereArgs: [batchId]);
    for (final u in usages) {
      await db.rawUpdate(
        'UPDATE raw_materials SET stockQuantity = stockQuantity + ? WHERE id = ?',
        [u['quantityUsed'], u['rawMaterialId']],
      );
    }
    await db.delete('production_usages',
        where: 'batchId = ?', whereArgs: [batchId]);
    await db.delete('production_batches',
        where: 'id = ?', whereArgs: [batchId]);
  }

  // --- Stock Movements (audit trail) ---

  static Future<List<StockMovement>> getStockMovements({
    int? materialId,
    String? type,
    DateTime? start,
    DateTime? end,
  }) async {
    final db = await database;
    List<String> wheres = [];
    List<dynamic> args = [];
    if (materialId != null) {
      wheres.add('sm.rawMaterialId = ?');
      args.add(materialId);
    }
    if (type != null) {
      wheres.add('sm.type = ?');
      args.add(type);
    }
    if (start != null && end != null) {
      wheres.add('sm.createdAt >= ? AND sm.createdAt <= ?');
      args.addAll([start.toIso8601String(), end.toIso8601String()]);
    }
    final where = wheres.isNotEmpty ? 'WHERE ${wheres.join(' AND ')}' : '';
    final maps = await db.rawQuery('''
      SELECT sm.*, rm.name as materialName, rm.unit as materialUnit
      FROM stock_movements sm
      LEFT JOIN raw_materials rm ON rm.id = sm.rawMaterialId
      $where
      ORDER BY sm.createdAt DESC
    ''', args.isEmpty ? null : args);
    return maps.map((m) => StockMovement.fromMap(m)).toList();
  }

  static Future<int> insertStockMovement(StockMovement m) async {
    final db = await database;
    return db.insert('stock_movements', m.toMap());
  }

  /// Deduct raw materials from stock based on a service's recipe.
  /// Used when an order is completed (status → Livré).
  static Future<void> deductStockForOrder(
      int serviceId, double quantity, int orderId, {int? userId}) async {
    final db = await database;
    final recipe = await getRecipe(serviceId);
    if (recipe == null || recipe.items.isEmpty) return;

    return db.transaction((txn) async {
      for (final item in recipe.items) {
        final qtyNeeded = item.quantityPerUnit * quantity;
        final mats = await txn.query('raw_materials',
            where: 'id = ?', whereArgs: [item.rawMaterialId]);
        if (mats.isEmpty) continue;
        final currentPrice = (mats.first['unitPrice'] as num).toDouble();
        final stock = (mats.first['stockQuantity'] as num).toDouble();

        if (stock < qtyNeeded) {
          throw Exception(
              'Stock insuffisant pour ${item.materialName ?? item.rawMaterialId}: besoin $qtyNeeded, disponible $stock');
        }

        await txn.rawUpdate(
          'UPDATE raw_materials SET stockQuantity = stockQuantity - ? WHERE id = ?',
          [qtyNeeded, item.rawMaterialId],
        );

        await txn.insert('stock_movements', {
          'rawMaterialId': item.rawMaterialId,
          'type': 'order',
          'quantity': -qtyNeeded,
          'unitCost': currentPrice,
          'referenceId': orderId,
          'referenceType': 'order',
          'userId': userId,
          'notes': 'Consommé pour commande #$orderId',
          'createdAt': DateTime.now().toIso8601String(),
        });
      }
    });
  }

  /// Restore stock when an order is deleted or reverted from Livré.
  static Future<void> restoreStockForOrder(
      int serviceId, double quantity, int orderId, {int? userId}) async {
    final db = await database;
    final recipe = await getRecipe(serviceId);
    if (recipe == null || recipe.items.isEmpty) return;

    return db.transaction((txn) async {
      for (final item in recipe.items) {
        final qtyNeeded = item.quantityPerUnit * quantity;
        final mats = await txn.query('raw_materials',
            where: 'id = ?', whereArgs: [item.rawMaterialId]);
        if (mats.isEmpty) continue;
        final currentPrice = (mats.first['unitPrice'] as num).toDouble();

        await txn.rawUpdate(
          'UPDATE raw_materials SET stockQuantity = stockQuantity + ? WHERE id = ?',
          [qtyNeeded, item.rawMaterialId],
        );

        await txn.insert('stock_movements', {
          'rawMaterialId': item.rawMaterialId,
          'type': 'adjustment',
          'quantity': qtyNeeded,
          'unitCost': currentPrice,
          'referenceId': orderId,
          'referenceType': 'order',
          'userId': userId,
          'notes': 'Rétabli pour annulation commande #$orderId',
          'createdAt': DateTime.now().toIso8601String(),
        });
      }
    });
  }

  /// Suggested reorder list: materials at or below reorderLevel.
  static Future<List<RawMaterial>> getReorderSuggestions() async {
    final db = await database;
    final maps = await db.query(
      'raw_materials',
      where: 'stockQuantity <= reorderLevel AND reorderLevel > 0',
      orderBy: 'name',
    );
    return maps.map((m) => RawMaterial.fromMap(m)).toList();
  }

  /// Supplier credit balance: total purchased minus amount paid.
  static Future<List<Map<String, dynamic>>> getSupplierCreditBalances() async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT s.id, s.name, s.phone,
             COALESCE(SUM(p.quantity * p.unitPrice), 0) as totalPurchased,
             COALESCE(SUM(p.amountPaid), 0) as totalPaid,
             (COALESCE(SUM(p.quantity * p.unitPrice), 0) - COALESCE(SUM(p.amountPaid), 0)) as balanceDue
      FROM suppliers s
      LEFT JOIN purchases p ON p.supplierId = s.id
      GROUP BY s.id
      HAVING balanceDue > 0
      ORDER BY balanceDue DESC
    ''');
    return maps;
  }

  static Future<void> clearAllData() async {
    final db = await database;
    await db.delete('stock_movements');
    await db.delete('production_usages');
    await db.delete('production_batches');
    await db.delete('recipe_items');
    await db.delete('recipes');
    await db.delete('purchases');
    await db.delete('raw_materials');
    await db.delete('suppliers');
    await db.delete('order_items');
    await db.delete('orders');
    await db.delete('customers');
    await db.delete('services');
    // Re-insert default services
    for (final s in defaultServices) {
      await db.insert('services', s);
    }
  }
}
