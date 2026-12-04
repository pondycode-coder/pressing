class Purchase {
  final int? id;
  final int supplierId;
  final int rawMaterialId;
  final double quantity;
  final double unitPrice;
  final double amountPaid;
  final String? paymentReference;
  final String? paymentMethod;
  final DateTime date;
  final String? supplierName;
  final String? materialName;

  Purchase({
    this.id,
    required this.supplierId,
    required this.rawMaterialId,
    required this.quantity,
    required this.unitPrice,
    this.amountPaid = 0,
    this.paymentReference,
    this.paymentMethod,
    DateTime? date,
    this.supplierName,
    this.materialName,
  }) : date = date ?? DateTime.now();

  double get totalAmount => quantity * unitPrice;
  double get balanceDue => totalAmount - amountPaid;
  bool get isFullyPaid => amountPaid >= totalAmount;

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'supplierId': supplierId,
        'rawMaterialId': rawMaterialId,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'amountPaid': amountPaid,
        'paymentReference': paymentReference,
        'paymentMethod': paymentMethod,
        'date': date.toIso8601String(),
      };

  factory Purchase.fromMap(Map<String, dynamic> map) => Purchase(
        id: map['id'] as int?,
        supplierId: map['supplierId'] as int,
        rawMaterialId: map['rawMaterialId'] as int,
        quantity: (map['quantity'] as num).toDouble(),
        unitPrice: (map['unitPrice'] as num).toDouble(),
        amountPaid: (map['amountPaid'] as num? ?? 0).toDouble(),
        paymentReference: map['paymentReference'] as String?,
        paymentMethod: map['paymentMethod'] as String?,
        date: DateTime.parse(map['date'] as String),
        supplierName: map['supplierName'] as String?,
        materialName: map['materialName'] as String?,
      );
}
