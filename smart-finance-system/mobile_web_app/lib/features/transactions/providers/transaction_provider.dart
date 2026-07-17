import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../services/transaction_service.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionService _transactionService = TransactionService();

  bool isLoading = false;
  bool isLoadingMore = false;
  String? errorMessage;
  List<TransactionModel> allTransactions = [];
  List<TransactionModel> transactions = [];

  String searchQuery = '';
  String? filterCategory;
  String? filterType;
  String sortBy = 'date';
  bool sortAscending = false;

  // Pagination state
  int currentPage = 0;
  bool hasMore = true;
  static const int pageSize = 20;

  List<String> get categories {
    final cats = allTransactions.map((t) => t.categoryName).toSet().toList();
    cats.sort();
    return cats;
  }

  Future<void> loadTransactions() async {
    try {
      isLoading = true;
      errorMessage = null;
      currentPage = 0;
      hasMore = true;
      notifyListeners();

      final paged = await _transactionService.getTransactionsPaged(
        page: 0,
        size: pageSize,
      );

      allTransactions = paged.content;
      currentPage = 0;
      hasMore = !paged.last;
      applyFilters();

      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore || !hasMore) return;
    try {
      isLoadingMore = true;
      notifyListeners();

      final nextPage = currentPage + 1;
      final paged = await _transactionService.getTransactionsPaged(
        page: nextPage,
        size: pageSize,
      );

      allTransactions.addAll(paged.content);
      currentPage = nextPage;
      hasMore = !paged.last;
      applyFilters();

      isLoadingMore = false;
      notifyListeners();
    } catch (e) {
      isLoadingMore = false;
      notifyListeners();
    }
  }

  void search(String query) {
    searchQuery = query;
    applyFilters();
    notifyListeners();
  }

  void filterByCategory(String? category) {
    filterCategory = category;
    applyFilters();
    notifyListeners();
  }

  void filterByType(String? type) {
    filterType = type;
    applyFilters();
    notifyListeners();
  }

  void sortByField(String field) {
    if (sortBy == field) {
      sortAscending = !sortAscending;
    } else {
      sortBy = field;
      sortAscending = field == 'date' ? false : true;
    }
    applyFilters();
    notifyListeners();
  }

  void applyFilters() {
    transactions = List.from(allTransactions);

    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      transactions = transactions.where((t) {
        return (t.description?.toLowerCase().contains(q) ?? false) ||
            t.categoryName.toLowerCase().contains(q) ||
            t.amount.toString().contains(q);
      }).toList();
    }

    if (filterCategory != null) {
      transactions = transactions.where((t) => t.categoryName == filterCategory).toList();
    }

    if (filterType != null) {
      transactions = transactions.where((t) => t.type == filterType).toList();
    }

    transactions.sort((a, b) {
      int cmp;
      switch (sortBy) {
        case 'amount':
          cmp = a.amount.compareTo(b.amount);
          break;
        case 'category':
          cmp = a.categoryName.compareTo(b.categoryName);
          break;
        case 'date':
        default:
          cmp = a.transactionDate.compareTo(b.transactionDate);
          break;
      }
      return sortAscending ? cmp : -cmp;
    });
  }

  Future<bool> createTransaction({
    required num amount,
    required String description,
    required String transactionDate,
    int? categoryId,
    int? bankAccountId,
    String? currency,
  }) async {
    try {
      errorMessage = null;
      notifyListeners();

      await _transactionService.createTransaction(
        amount: amount,
        description: description,
        transactionDate: transactionDate,
        categoryId: categoryId,
        bankAccountId: bankAccountId,
        currency: currency,
      );

      await loadTransactions();
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTransaction({
    required int id,
    required num amount,
    required String description,
    required String transactionDate,
    required int categoryId,
    int? bankAccountId,
    String? currency,
  }) async {
    try {
      errorMessage = null;
      notifyListeners();

      await _transactionService.updateTransaction(
        id: id,
        amount: amount,
        description: description,
        transactionDate: transactionDate,
        categoryId: categoryId,
        bankAccountId: bankAccountId,
        currency: currency,
      );

      await loadTransactions();
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTransaction(int id) async {
    try {
      errorMessage = null;
      notifyListeners();

      await _transactionService.deleteTransaction(id);

      await loadTransactions();
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTransactions(List<int> ids) async {
    try {
      errorMessage = null;
      notifyListeners();

      await _transactionService.deleteTransactions(ids);

      await loadTransactions();
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
