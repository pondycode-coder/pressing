class Customer {
  final int? id;
  final String name;
  final String phone;

  Customer({
    this.id,
    required this.name,
    required this.phone,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'phone': phone,
      };

  factory Customer.fromMap(Map<String, dynamic> map) => Customer(
        id: map['id'] as int?,
        name: map['name'] as String,
        phone: map['phone'] as String,
      );

  Customer copyWith({
    int? id,
    String? name,
    String? phone,
  }) =>
      Customer(
        id: id ?? this.id,
        name: name ?? this.name,
        phone: phone ?? this.phone,
      );
}
