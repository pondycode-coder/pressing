class Service {
  final int? id;
  final String name;
  final double price;
  final String pricingMode;
  final String category;

  Service({
    this.id,
    required this.name,
    required this.price,
    required this.pricingMode,
    required this.category,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'price': price,
        'pricingMode': pricingMode,
        'category': category,
      };

  factory Service.fromMap(Map<String, dynamic> map) => Service(
        id: map['id'] as int?,
        name: map['name'] as String,
        price: (map['price'] as num).toDouble(),
        pricingMode: map['pricingMode'] as String,
        category: map['category'] as String,
      );

  Service copyWith({
    int? id,
    String? name,
    double? price,
    String? pricingMode,
    String? category,
  }) =>
      Service(
        id: id ?? this.id,
        name: name ?? this.name,
        price: price ?? this.price,
        pricingMode: pricingMode ?? this.pricingMode,
        category: category ?? this.category,
      );
}
