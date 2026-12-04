class OrderItem {
  final int? id;
  final int orderId;
  final int serviceId;
  final String serviceName;
  final double unitPrice;
  final int quantity;
  final double subtotal;

  OrderItem({
    this.id,
    required this.orderId,
    required this.serviceId,
    required this.serviceName,
    required this.unitPrice,
    required this.quantity,
    double? subtotal,
  }) : subtotal = subtotal ?? (unitPrice * quantity);

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'orderId': orderId,
        'serviceId': serviceId,
        'serviceName': serviceName,
        'unitPrice': unitPrice,
        'quantity': quantity,
        'subtotal': subtotal,
      };

  factory OrderItem.fromMap(Map<String, dynamic> map) => OrderItem(
        id: map['id'] as int?,
        orderId: map['orderId'] as int,
        serviceId: map['serviceId'] as int,
        serviceName: map['serviceName'] as String,
        unitPrice: (map['unitPrice'] as num).toDouble(),
        quantity: map['quantity'] as int,
        subtotal: (map['subtotal'] as num).toDouble(),
      );
}
