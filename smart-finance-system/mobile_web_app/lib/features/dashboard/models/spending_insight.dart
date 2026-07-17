class SpendingInsight {
  final String type;
  final String title;
  final String description;
  final String severity;

  SpendingInsight({
    required this.type,
    required this.title,
    required this.description,
    required this.severity,
  });

  factory SpendingInsight.fromJson(Map<String, dynamic> json) {
    return SpendingInsight(
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      severity: json['severity'] ?? 'low',
    );
  }
}
