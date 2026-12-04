class Supplier {
  final int? id;
  final String name;
  final String phone;
  final String? address;

  Supplier({this.id, required this.name, required this.phone, this.address});

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'phone': phone,
        'address': address ?? '',
      };

  factory Supplier.fromMap(Map<String, dynamic> map) => Supplier(
        id: map['id'] as int?,
        name: map['name'] as String,
        phone: map['phone'] as String,
        address: (map['address'] as String?)?.isNotEmpty == true
            ? map['address'] as String
            : null,
      );
}
