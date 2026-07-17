class TrendAnalysis {
  final String summary;
  final List<TrendItem> items;
  final List<String> suggestions;

  TrendAnalysis({
    required this.summary,
    required this.items,
    required this.suggestions,
  });

  factory TrendAnalysis.fromJson(Map<String, dynamic> json) {
    return TrendAnalysis(
      summary: json['summary'] ?? '',
      items: (json['items'] as List? ?? [])
          .map((item) => TrendItem.fromJson(item))
          .toList(),
      suggestions: List<String>.from(json['suggestions'] ?? []),
    );
  }
}

class TrendItem {
  final String label;
  final double changePercentage;
  final TrendType type;

  TrendItem({
    required this.label,
    required this.changePercentage,
    required this.type,
  });

  factory TrendItem.fromJson(Map<String, dynamic> json) {
    return TrendItem(
      label: json['label'] ?? '',
      changePercentage: (json['change_percentage'] as num?)?.toDouble() ?? 0.0,
      type: TrendType.values[json['type'] as int],
    );
  }
}

enum TrendType {
  increase,
  decrease,
  stable,
}
