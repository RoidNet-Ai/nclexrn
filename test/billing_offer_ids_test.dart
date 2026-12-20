import 'package:flutter_test/flutter_test.dart';
import 'package:nclexrn/core/billing/billing.dart';

void main() {
  group('Apple discount offer ids (burned-id guard)', () {
    test('Apple uses offer ids, never the burned discount ids', () {
      expect(BillingConfig.discountYearlyApple, 'pro_yearly_offer');
      expect(BillingConfig.discountLifetimeApple, 'pro_lifetime_offer');
      for (final id in [
        BillingConfig.discountYearlyApple,
        BillingConfig.discountLifetimeApple,
      ]) {
        expect(id, isNot(contains('discount')));
      }
    });

    test('Play keeps the discount ids', () {
      expect(BillingConfig.discountYearly, 'pro_yearly_discount');
      expect(BillingConfig.discountLifetime, 'pro_lifetime_discount');
    });

    test('Apple offer ids normalize to the discount kinds', () {
      expect(
        BillingConfig.kindFor('com.roidnet.nclexrn.pro_yearly_offer'),
        BillingConfig.discountYearly,
      );
      expect(
        BillingConfig.kindFor('com.roidnet.nclexrn.pro_lifetime_offer'),
        BillingConfig.discountLifetime,
      );
    });

    test('Play discount ids still normalize to the discount kinds', () {
      expect(
        BillingConfig.kindFor('pro_yearly_discount:yearly-discount'),
        BillingConfig.discountYearly,
      );
      expect(
        BillingConfig.kindFor('com.roidnet.nclexrn.pro_lifetime_discount'),
        BillingConfig.discountLifetime,
      );
    });

    test('base plans are not swallowed by the offer aliases', () {
      expect(BillingConfig.kindFor('com.roidnet.nclexrn.pro_yearly'),
          BillingConfig.yearly);
      expect(BillingConfig.kindFor('com.roidnet.nclexrn.pro_lifetime'),
          BillingConfig.lifetime);
      expect(BillingConfig.kindFor('com.roidnet.nclexrn.pro_monthly'),
          BillingConfig.monthly);
      expect(BillingConfig.kindFor('com.roidnet.nclexrn.pro_weekly'),
          BillingConfig.weekly);
      expect(BillingConfig.kindFor('com.roidnet.nclexrn.unknown'), '');
    });
  });
}
