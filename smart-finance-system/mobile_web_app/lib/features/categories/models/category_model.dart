class CategoryModel {
  final int id;
  final String name;
  final String type;
  final String? createdAt;

  CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    this.createdAt,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      createdAt: json['createdAt'],
    );
  }
}
