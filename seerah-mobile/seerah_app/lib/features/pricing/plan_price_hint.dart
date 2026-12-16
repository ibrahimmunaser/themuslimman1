import 'package:in_app_purchase/in_app_purchase.dart';

import '../../l10n/app_strings.dart';

/// Short line under a paywall plan. Monthly is a fixed comparison. Lifetime
/// divides the store's one-time price by the 100 lessons. Yearly shows its
/// effective per-month cost, so it's easy to compare against the Monthly
/// row sitting right above it.
String? paywallPlanHint({
  required String lang,
  required bool lifetime,
  bool yearly = false,
  ProductDetails? product,
}) {
  if (yearly) {
    final perMonth = splitPrice(product, 12);
    if (perMonth == null) return null;
    return tv(lang, 'yearlyPerMonthEquivalent', {'price': perMonth});
  }
  if (!lifetime) return t(lang, 'cheaperThanCoffee');
  final each = perLessonPrice(product);
  if (each == null) return null;
  return tv(lang, 'lessonsEachAbout', {'n': 100, 'price': each});
}

/// The one-time price split across 100 lessons, written in the same
/// currency shape as the store's own price string. US amounts under a
/// dollar are cents, so $19.99 reads as 20¢.
String? perLessonPrice(ProductDetails? product) => splitPrice(product, 100);

/// `product`'s price divided evenly by `n`, written in the same currency
/// shape as the store's own price string (used for both the per-lesson
/// Lifetime hint and the per-month Yearly hint).
String? splitPrice(ProductDetails? product, int n) {
  if (product == null || product.rawPrice <= 0 || n <= 0) return null;
  final each = product.rawPrice / n;
  final formatted = product.price.trim();
  final token = RegExp(r'\d[\d.,\s]*\d|\d').firstMatch(formatted);
  if (token == null) return null;
  final compact = token.group(0)!.replaceAll(RegExp(r'\s'), '');
  final dec = RegExp(r'[.,](\d{1,2})$').firstMatch(compact);
  final digits = dec?.group(1)!.length ?? 0;
  final sep = dec == null ? '.' : compact[compact.length - digits - 1];
  final factor = _pow10(digits);
  final rounded = (each * factor).round() / factor;
  if (product.currencyCode.toUpperCase() == 'USD' &&
      rounded > 0 &&
      rounded < 1) {
    final cents = (rounded * 100).round();
    if (cents > 0) return '$cents¢';
  }
  final rendered = _render(
    rounded,
    digits,
    sep,
    _groupSep(compact, digits == 0 ? null : sep),
  );
  return formatted.replaceRange(token.start, token.end, rendered);
}

int _pow10(int digits) {
  var n = 1;
  for (var i = 0; i < digits; i++) {
    n *= 10;
  }
  return n;
}

String? _groupSep(String compact, String? decimalSep) {
  for (final sep in const [',', '.', ' ']) {
    if (sep == decimalSep) continue;
    if (compact.contains(sep)) return sep;
  }
  return null;
}

String _render(double amount, int digits, String decimalSep, String? groupSep) {
  final negative = amount < 0;
  final fixed = amount.abs().toStringAsFixed(digits);
  final parts = fixed.split('.');
  var whole = parts[0];
  if (groupSep != null && whole.length > 3) {
    final buf = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      final fromEnd = whole.length - i;
      if (i > 0 && fromEnd % 3 == 0) buf.write(groupSep);
      buf.write(whole[i]);
    }
    whole = buf.toString();
  }
  final body = digits == 0 ? whole : '$whole$decimalSep${parts[1]}';
  return negative ? '-$body' : body;
}
