class Recipe {
  final int? id;
  final int serviceId;
  final String? serviceName;
  final List<RecipeItem> items;

  Recipe({this.id, required this.serviceId, this.serviceName, List<RecipeItem>? items})
      : items = items ?? [];

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'serviceId': serviceId,
      };

  factory Recipe.fromMap(Map<String, dynamic> map) => Recipe(
        id: map['id'] as int?,
        serviceId: map['serviceId'] as int,
        serviceName: map['serviceName'] as String?,
      );
}

class RecipeItem {
  final int? id;
  final int recipeId;
  final int rawMaterialId;
  final double quantityPerUnit;
  final String? materialName;
  final String? materialUnit;

  RecipeItem({
    this.id,
    required this.recipeId,
    required this.rawMaterialId,
    required this.quantityPerUnit,
    this.materialName,
    this.materialUnit,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'recipeId': recipeId,
        'rawMaterialId': rawMaterialId,
        'quantityPerUnit': quantityPerUnit,
      };

  factory RecipeItem.fromMap(Map<String, dynamic> map) => RecipeItem(
        id: map['id'] as int?,
        recipeId: map['recipeId'] as int,
        rawMaterialId: map['rawMaterialId'] as int,
        quantityPerUnit: (map['quantityPerUnit'] as num).toDouble(),
        materialName: map['materialName'] as String?,
        materialUnit: map['materialUnit'] as String?,
      );
}
