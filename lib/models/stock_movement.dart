class StockMovement {
  final int? id;
  final int rawMaterialId;
  final String type; // purchase, production, order, adjustment, damage
  final double quantity; // positive = in, negative = out
  final double unitCost;
  final int? referenceId;
  final String? referenceType; // order, batch, purchase
  final int? userId;
  final String? notes;
  final DateTime createdAt;
  final String? materialName;
  final String? materialUnit;

  StockMovement({
    this.id,
    required this.rawMaterialId,
    required this.type,
    required this.quantity,
    this.unitCost = 0,
    this.referenceId,
    this.referenceType,
    this.userId,
    this.notes,
    DateTime? createdAt,
    this.materialName,
    this.materialUnit,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isIn => quantity > 0;
  bool get isOut => quantity < 0;

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'rawMaterialId': rawMaterialId,
        'type': type,
        'quantity': quantity,
        'unitCost': unitCost,
        'referenceId': referenceId,
        'referenceType': referenceType,
        'userId': userId,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
      };

  factory StockMovement.fromMap(Map<String, dynamic> map) => StockMovement(
        id: map['id'] as int?,
        rawMaterialId: map['rawMaterialId'] as int,
        type: map['type'] as String,
        quantity: (map['quantity'] as num).toDouble(),
        unitCost: (map['unitCost'] as num? ?? 0).toDouble(),
        referenceId: map['referenceId'] as int?,
        referenceType: map['referenceType'] as String?,
        userId: map['userId'] as int?,
        notes: map['notes'] as String?,
        createdAt: DateTime.parse(map['createdAt'] as String),
        materialName: map['materialName'] as String?,
        materialUnit: map['materialUnit'] as String?,
      );
}
