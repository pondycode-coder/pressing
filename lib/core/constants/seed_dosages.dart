import '../database/database_service.dart';

/// Quantités consommées par article pour chaque service (dosages d'exemple).
const Map<String, List<Map<String, dynamic>>> exampleDosages = {
  'Lavage chemise': [
    {'material': 'Détergent liquide', 'qty': 0.05},
    {'material': 'Détachant', 'qty': 0.01},
    {'material': 'Adoucissant', 'qty': 0.03},
  ],
  'Lavage pantalon': [
    {'material': 'Détergent liquide', 'qty': 0.06},
    {'material': 'Adoucissant', 'qty': 0.03},
  ],
  'Lavage jean': [
    {'material': 'Détergent liquide', 'qty': 0.08},
    {'material': 'Eau de javel', 'qty': 0.01},
    {'material': 'Adoucissant', 'qty': 0.04},
  ],
  'Lavage robe': [
    {'material': 'Détergent liquide', 'qty': 0.10},
    {'material': 'Détachant', 'qty': 0.01},
    {'material': 'Adoucissant', 'qty': 0.05},
  ],
  'Lavage veste': [
    {'material': 'Détergent liquide', 'qty': 0.08},
    {'material': 'Détachant', 'qty': 0.01},
    {'material': 'Adoucissant', 'qty': 0.04},
  ],
  'Lavage short': [
    {'material': 'Détergent liquide', 'qty': 0.04},
    {'material': 'Adoucissant', 'qty': 0.02},
  ],
  'Lavage t-shirt': [
    {'material': 'Détergent liquide', 'qty': 0.04},
    {'material': 'Adoucissant', 'qty': 0.02},
  ],
  'Repassage chemise': [
    {'material': 'Amidon', 'qty': 0.02},
    {'material': 'Adoucissant', 'qty': 0.01},
  ],
  'Repassage pantalon': [
    {'material': 'Amidon', 'qty': 0.02},
  ],
  'Repassage robe': [
    {'material': 'Amidon', 'qty': 0.03},
    {'material': 'Adoucissant', 'qty': 0.01},
  ],
  'Lavage + Repassage chemise': [
    {'material': 'Détergent liquide', 'qty': 0.05},
    {'material': 'Détachant', 'qty': 0.01},
    {'material': 'Adoucissant', 'qty': 0.03},
    {'material': 'Amidon', 'qty': 0.02},
  ],
  'Lavage + Repassage pantalon': [
    {'material': 'Détergent liquide', 'qty': 0.06},
    {'material': 'Adoucissant', 'qty': 0.03},
    {'material': 'Amidon', 'qty': 0.02},
  ],
  'Lavage + Repassage robe': [
    {'material': 'Détergent liquide', 'qty': 0.10},
    {'material': 'Détachant', 'qty': 0.01},
    {'material': 'Adoucissant', 'qty': 0.05},
    {'material': 'Amidon', 'qty': 0.03},
  ],
  'Lavage + Repassage veste': [
    {'material': 'Détergent liquide', 'qty': 0.08},
    {'material': 'Adoucissant', 'qty': 0.04},
    {'material': 'Amidon', 'qty': 0.02},
  ],
  'Nettoyage à sec costume': [
    {'material': 'Produit nettoyage à sec', 'qty': 0.25},
  ],
  'Nettoyage à sec veste': [
    {'material': 'Produit nettoyage à sec', 'qty': 0.20},
  ],
  'Nettoyage à sec robe': [
    {'material': 'Produit nettoyage à sec', 'qty': 0.25},
  ],
  'Couette / Couverture': [
    {'material': 'Détergent liquide', 'qty': 0.40},
    {'material': 'Adoucissant', 'qty': 0.30},
    {'material': 'Eau de javel', 'qty': 0.05},
  ],
  'Tapis petit': [
    {'material': 'Détergent liquide', 'qty': 0.30},
    {'material': 'Eau de javel', 'qty': 0.10},
  ],
  'Tapis moyen': [
    {'material': 'Détergent liquide', 'qty': 0.50},
    {'material': 'Eau de javel', 'qty': 0.15},
  ],
  'Tapis grand': [
    {'material': 'Détergent liquide', 'qty': 0.70},
    {'material': 'Eau de javel', 'qty': 0.20},
  ],
  'Draps (1 set)': [
    {'material': 'Détergent liquide', 'qty': 0.20},
    {'material': 'Adoucissant', 'qty': 0.10},
    {'material': 'Eau de javel', 'qty': 0.02},
  ],
  'Nappe': [
    {'material': 'Détergent liquide', 'qty': 0.15},
    {'material': 'Adoucissant', 'qty': 0.08},
    {'material': 'Eau de javel', 'qty': 0.02},
  ],
  'Serviette de bain': [
    {'material': 'Détergent liquide', 'qty': 0.10},
    {'material': 'Adoucissant', 'qty': 0.05},
    {'material': 'Eau de javel', 'qty': 0.01},
  ],
};

/// Produits nécessaires, créés automatiquement s'ils sont absents du stock.
const Map<String, Map<String, dynamic>> dosageMaterials = {
  'Détergent liquide': {'unit': 'L', 'stockQuantity': 50, 'unitPrice': 1500},
  'Adoucissant': {'unit': 'L', 'stockQuantity': 30, 'unitPrice': 2000},
  'Détachant': {'unit': 'L', 'stockQuantity': 10, 'unitPrice': 3500},
  'Eau de javel': {'unit': 'L', 'stockQuantity': 20, 'unitPrice': 800},
  'Produit nettoyage à sec': {'unit': 'L', 'stockQuantity': 15, 'unitPrice': 5000},
  'Amidon': {'unit': 'L', 'stockQuantity': 20, 'unitPrice': 1800},
};

/// Charge les dosages d'exemple pour tous les services qui n'en ont pas encore.
/// Retourne le nombre de dosages créés.
Future<int> loadExampleDosages() async {
  final db = await DatabaseService.database;

  final materialIds = <String, int>{};
  for (final entry in dosageMaterials.entries) {
    final existing = await db.query('raw_materials',
        where: 'name = ?', whereArgs: [entry.key]);
    if (existing.isNotEmpty) {
      materialIds[entry.key] = existing.first['id'] as int;
    } else {
      materialIds[entry.key] =
          await db.insert('raw_materials', {'name': entry.key, ...entry.value});
    }
  }

  final services = await DatabaseService.getServices();
  int created = 0;
  await db.transaction((txn) async {
    for (final s in services) {
      final lines = exampleDosages[s.name];
      if (lines == null || s.id == null) continue;
      final existing = await txn.query('recipes',
          where: 'serviceId = ?', whereArgs: [s.id]);
      if (existing.isNotEmpty) continue;
      final recipeId = await txn.insert('recipes', {'serviceId': s.id});
      for (final line in lines) {
        final mid = materialIds[line['material']];
        if (mid == null) continue;
        await txn.insert('recipe_items', {
          'recipeId': recipeId,
          'rawMaterialId': mid,
          'quantityPerUnit': line['qty'],
        });
      }
      created++;
    }
  });
  return created;
}

/// Supprime tous les dosages (produits consommés par article).
Future<void> clearAllDosages() async {
  final db = await DatabaseService.database;
  await db.delete('recipe_items');
  await db.delete('recipes');
}
