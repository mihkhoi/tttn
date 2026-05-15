class CategoryStatistic {
  final int categoryId;
  final String categoryName;
  final String categoryType;
  final num totalAmount;

  CategoryStatistic({
    required this.categoryId,
    required this.categoryName,
    required this.categoryType,
    required this.totalAmount,
  });

  factory CategoryStatistic.fromJson(Map<String, dynamic> json) {
    return CategoryStatistic(
      categoryId: json['categoryId'] ?? 0,
      categoryName: json['categoryName'] ?? '',
      categoryType: json['categoryType'] ?? '',
      totalAmount: json['totalAmount'] ?? 0,
    );
  }
}
