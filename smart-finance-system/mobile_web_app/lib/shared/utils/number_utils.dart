extension MoneyParsing on String {
  num? tryParseMoney() {
    return num.tryParse(replaceAll('.', ''));
  }
}
