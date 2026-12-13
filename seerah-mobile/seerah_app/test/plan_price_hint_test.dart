import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:seerah_app/features/pricing/plan_price_hint.dart';

ProductDetails _product({
  required String price,
  required double rawPrice,
  required String currencyCode,
}) {
  return ProductDetails(
    id: 'lifetime',
    title: 'Lifetime',
    description: 'Lifetime',
    price: price,
    rawPrice: rawPrice,
    currencyCode: currencyCode,
  );
}

void main() {
  test('US one-time price becomes cents per lesson', () {
    expect(
      perLessonPrice(
        _product(price: r'$19.99', rawPrice: 19.99, currencyCode: 'USD'),
      ),
      '20¢',
    );
    expect(
      perLessonPrice(
        _product(price: r'$9.99', rawPrice: 9.99, currencyCode: 'USD'),
      ),
      '10¢',
    );
  });

  test('an Indonesian rupiah price stays in rupiah', () {
    expect(
      perLessonPrice(
        _product(price: 'Rp180.000', rawPrice: 180000, currencyCode: 'IDR'),
      ),
      'Rp1.800',
    );
    expect(
      paywallPlanHint(
        lang: 'id',
        lifetime: true,
        product: _product(
          price: 'Rp180.000',
          rawPrice: 180000,
          currencyCode: 'IDR',
        ),
      ),
      '100 pelajaran, sekitar Rp1.800 per pelajaran',
    );
    expect(
      paywallPlanHint(lang: 'id', lifetime: false, product: null),
      'Lebih murah dari secangkir kopi',
    );
  });

  test('euro keeps the store’s symbol and decimal comma', () {
    expect(
      perLessonPrice(
        _product(price: '19,99 €', rawPrice: 19.99, currencyCode: 'EUR'),
      ),
      '0,20 €',
    );
  });

  test('a whole-unit price stays a whole unit', () {
    expect(
      perLessonPrice(
        _product(price: '¥1,980', rawPrice: 1980, currencyCode: 'JPY'),
      ),
      '¥20',
    );
  });

  test('a missing price does not invent a lifetime hint', () {
    expect(
      paywallPlanHint(lang: 'en', lifetime: true, product: null),
      isNull,
    );
    expect(
      paywallPlanHint(lang: 'en', lifetime: false, product: null),
      'Cheaper than a cup of coffee',
    );
  });
}
