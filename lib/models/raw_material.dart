class RawMaterial {
  final int? id;
  final String name;
  final String unit;
  final double stockQuantity;
  final double unitPrice;
  final int? supplierId;
  final double reorderLevel;
  final double minStock;
  final double maxStock;
  final String? batchNumber;
  final String? expiryDate;
  final int reorderLeadTimeDays;

  RawMaterial({
    this.id,
    required this.name,
    required this.unit,
    this.stockQuantity = 0,
    this.unitPrice = 0,
    this.supplierId,
    this.reorderLevel = 0,
    this.minStock = 0,
    this.maxStock = 0,
    this.batchNumber,
    this.expiryDate,
    this.reorderLeadTimeDays = 3,
  });

  bool get isLowStock => stockQuantity <= reorderLevel && reorderLevel > 0;
  bool get isCriticalStock => stockQuantity <= minStock && minStock > 0;
  bool get isOverstocked => maxStock > 0 && stockQuantity >= maxStock;
  double get stockValue => stockQuantity * unitPrice;

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'unit': unit,
        'stockQuantity': stockQuantity,
        'unitPrice': unitPrice,
        'supplierId': supplierId,
        'reorderLevel': reorderLevel,
        'minStock': minStock,
        'maxStock': maxStock,
        'batchNumber': batchNumber,
        'expiryDate': expiryDate,
        'reorderLeadTimeDays': reorderLeadTimeDays,
      };

  factory RawMaterial.fromMap(Map<String, dynamic> map) => RawMaterial(
        id: map['id'] as int?,
        name: map['name'] as String,
        unit: map['unit'] as String,
        stockQuantity: (map['stockQuantity'] as num).toDouble(),
        unitPrice: (map['unitPrice'] as num).toDouble(),
        supplierId: map['supplierId'] as int?,
        reorderLevel: (map['reorderLevel'] as num? ?? 0).toDouble(),
        minStock: (map['minStock'] as num? ?? 0).toDouble(),
        maxStock: (map['maxStock'] as num? ?? 0).toDouble(),
        batchNumber: map['batchNumber'] as String?,
        expiryDate: map['expiryDate'] as String?,
        reorderLeadTimeDays:
            (map['reorderLeadTimeDays'] as num? ?? 3).toInt(),
      );
}
