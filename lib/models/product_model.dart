class ProductModel {
  final String id;
  final String name;
  final String category;
  final String description;
  final List<String> codes;
  final String image;
  final String specification;
  final bool available;

  ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.codes,
    required this.image,
    required this.specification,
    this.available = true,
  });

  factory ProductModel.fromJson(List<dynamic> json) {
    return ProductModel(
      id: json[0],
      name: json[1],
      category: json[2],
      description: json[3],
      codes: List<String>.from(json[4]),
      image: 'assets/products/${json[0]}.jpg',
      specification: 'assets/products/${json[5]}.jpg',
    );
  }

  factory ProductModel.fromMap(String id, Map<String, dynamic> map) {
    return ProductModel(
      id: id,
      name: map['name'] ?? '',
      category: map['category'] ?? '',
      description: map['description'] ?? '',
      codes: List<String>.from(map['codes'] ?? []),
      image: map['image'] ?? '',
      specification: map['specification'] ?? '',
      available: map['available'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'description': description,
      'codes': codes,
      'image': image,
      'specification': specification,
      'available': available,
    };
  }
}
