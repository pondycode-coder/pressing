class Order {
  final int? id;
  final int customerId;
  final String customerName;
  final String status;
  final double total;
  final double cashReceived;
  final double changeGiven;
  final String paymentMethod; // cash, mobile, orange, wave
  final String? paymentReference;
  final String? customerPhone;
  final DateTime createdAt;
  final DateTime pickupDate;

  Order({
    this.id,
    required this.customerId,
    required this.customerName,
    this.status = 'En préparation',
    this.total = 0,
    this.cashReceived = 0,
    this.changeGiven = 0,
    this.paymentMethod = 'cash',
    this.paymentReference,
    this.customerPhone,
    DateTime? createdAt,
    DateTime? pickupDate,
  })  : createdAt = createdAt ?? DateTime.now(),
        pickupDate = pickupDate ?? DateTime.now().add(const Duration(days: 3));

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'customerId': customerId,
        'customerName': customerName,
        'status': status,
        'total': total,
        'cashReceived': cashReceived,
        'changeGiven': changeGiven,
        'paymentMethod': paymentMethod,
        'paymentReference': paymentReference,
        'customerPhone': customerPhone,
        'createdAt': createdAt.toIso8601String(),
        'pickupDate': pickupDate.toIso8601String(),
      };

  factory Order.fromMap(Map<String, dynamic> map) => Order(
        id: map['id'] as int?,
        customerId: map['customerId'] as int,
        customerName: map['customerName'] as String,
        status: map['status'] as String,
        total: (map['total'] as num).toDouble(),
        cashReceived: (map['cashReceived'] as num).toDouble(),
        changeGiven: (map['changeGiven'] as num).toDouble(),
        paymentMethod: map['paymentMethod'] ?? 'cash',
        paymentReference: map['paymentReference'] as String?,
        customerPhone: map['customerPhone'] as String?,
        createdAt: DateTime.parse(map['createdAt'] as String),
        pickupDate: DateTime.parse(map['pickupDate'] as String),
      );

  Order copyWith({
    int? id,
    int? customerId,
    String? customerName,
    String? status,
    double? total,
    double? cashReceived,
    double? changeGiven,
    String? paymentMethod,
    String? paymentReference,
    String? customerPhone,
    DateTime? createdAt,
    DateTime? pickupDate,
  }) =>
      Order(
        id: id ?? this.id,
        customerId: customerId ?? this.customerId,
        customerName: customerName ?? this.customerName,
        status: status ?? this.status,
        total: total ?? this.total,
        cashReceived: cashReceived ?? this.cashReceived,
        changeGiven: changeGiven ?? this.changeGiven,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        paymentReference: paymentReference ?? this.paymentReference,
        customerPhone: customerPhone ?? this.customerPhone,
        createdAt: createdAt ?? this.createdAt,
        pickupDate: pickupDate ?? this.pickupDate,
      );
}
