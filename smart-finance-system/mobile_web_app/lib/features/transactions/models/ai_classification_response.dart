class AiClassificationResponse {
  final String predictedCategory;
  final String predictedType;
  final num confidence;
  final String? matchedKeyword;

  AiClassificationResponse({
    required this.predictedCategory,
    required this.predictedType,
    required this.confidence,
    this.matchedKeyword,
  });

  factory AiClassificationResponse.fromJson(Map<String, dynamic> json) {
    return AiClassificationResponse(
      predictedCategory: json['predictedCategory'] ?? '',
      predictedType: json['predictedType'] ?? '',
      confidence: json['confidence'] ?? 0,
      matchedKeyword: json['matchedKeyword'],
    );
  }
}
