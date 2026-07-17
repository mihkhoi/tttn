import 'transaction_model.dart';

class PagedTransactions {
  final List<TransactionModel> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool last;

  PagedTransactions({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    required this.last,
  });

  factory PagedTransactions.fromJson(Map<String, dynamic> json) {
    return PagedTransactions(
      content: (json['content'] as List)
          .map((item) => TransactionModel.fromJson(item))
          .toList(),
      page: json['page'] ?? 0,
      size: json['size'] ?? 20,
      totalElements: json['totalElements'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
      last: json['last'] ?? true,
    );
  }
}
