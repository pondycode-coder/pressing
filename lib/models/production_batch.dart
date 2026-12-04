class ProductionBatch {
  final int? id;
  final int serviceId;
  final String? serviceName;
  final double quantityProduced;
  final double totalCost;
  final DateTime date;
  final List<ProductionUsage>? usages;

  ProductionBatch({
    this.id,
    required this.serviceId,
    this.serviceName,
    required this.quantityProduced,
    required this.totalCost,
    DateTime? date,
    this.usages,
  }) : date = date ?? DateTime.now();

  double get unitCost => quantityProduced > 0 ? totalCost / quantityProduced : 0;

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'serviceId': serviceId,
        'quantityProduced': quantityProduced,
        'totalCost': totalCost,
        'date': date.toIso8601String(),
      };

  factory ProductionBatch.fromMap(Map<String, dynamic> map) => ProductionBatch(
        id: map['id'] as int?,
        serviceId: map['serviceId'] as int,
        serviceName: map['serviceName'] as String?,
        quantityProduced: (map['quantityProduced'] as num).toDouble(),
        totalCost: (map['totalCost'] as num).toDouble(),
        date: DateTime.parse(map['date'] as String),
      );
}

class ProductionUsage {
  final int? id;
  final int batchId;
  final int rawMaterialId;
  final double quantityUsed;
  final double unitCostAtTime;
  final String? materialName;
  final String? materialUnit;

  ProductionUsage({
    this.id,
    required this.batchId,
    required this.rawMaterialId,
    required this.quantityUsed,
    required this.unitCostAtTime,
    this.materialName,
    this.materialUnit,
  });

  double get totalCost => quantityUsed * unitCostAtTime;

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'batchId': batchId,
        'rawMaterialId': rawMaterialId,
        'quantityUsed': quantityUsed,
        'unitCostAtTime': unitCostAtTime,
      };

  factory ProductionUsage.fromMap(Map<String, dynamic> map) => ProductionUsage(
        id: map['id'] as int?,
        batchId: map['batchId'] as int,
        rawMaterialId: map['rawMaterialId'] as int,
        quantityUsed: (map['quantityUsed'] as num).toDouble(),
        unitCostAtTime: (map['unitCostAtTime'] as num).toDouble(),
        materialName: map['materialName'] as String?,
        materialUnit: map['materialUnit'] as String?,
      );
}
