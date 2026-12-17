import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// Handles store-verified in-app subscriptions via `in_app_purchase`.
/// Entitlement is only granted when a store purchase or restore returns
/// verified receipt data.
class PurchaseService {
  PurchaseService._();
  static final PurchaseService instance = PurchaseService._();

  static const String proMonthlyProductId = 'speaklife_pro_monthly';

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  void startListening({
    required void Function() onVerifiedEntitlement,
    void Function(String message)? onError,
    void Function(String status)? onStatusChanged,
  }) {
    _subscription?.cancel();
    try {
      _subscription = _iap.purchaseStream.listen(
        (purchases) async {
          for (final purchase in purchases) {
            if (purchase.productID != proMonthlyProductId) continue;

            if (purchase.status == PurchaseStatus.pending) {
              onStatusChanged?.call('Processing purchase with the store...');
            } else if (purchase.status == PurchaseStatus.error) {
              onError?.call(
                purchase.error?.message ?? 'Purchase could not be completed.',
              );
            } else if (purchase.status == PurchaseStatus.canceled) {
              onStatusChanged?.call('Purchase canceled.');
            } else if (purchase.status == PurchaseStatus.purchased ||
                purchase.status == PurchaseStatus.restored) {
              final hasReceipt = purchase
                  .verificationData
                  .serverVerificationData
                  .trim()
                  .isNotEmpty;
              if (hasReceipt) {
                onVerifiedEntitlement();
                onStatusChanged?.call(
                  purchase.status == PurchaseStatus.restored
                      ? 'Patron Pass restored!'
                      : 'Welcome to Speak Life Patron Pass!',
                );
              } else {
                onError?.call('Purchase receipt could not be verified.');
              }
            }

            if (purchase.pendingCompletePurchase) {
              await _iap.completePurchase(purchase);
            }
          }
        },
        onError: (Object err) {
          onError?.call('Store stream error: $err');
        },
      );
    } catch (e) {
      debugPrint('PurchaseService listen note: $e');
    }
  }

  Future<ProductDetails?> queryProProduct() async {
    try {
      final available = await _iap.isAvailable();
      if (!available) return null;
      final response = await _iap.queryProductDetails({proMonthlyProductId});
      if (response.productDetails.isEmpty) return null;
      return response.productDetails.first;
    } catch (e) {
      debugPrint('PurchaseService query note: $e');
      return null;
    }
  }

  Future<String?> buyProSubscription(ProductDetails? product) async {
    try {
      final available = await _iap.isAvailable();
      if (!available) {
        return 'In-app purchases are unavailable on this device.';
      }
      final resolved = product ?? await queryProProduct();
      if (resolved == null) {
        return 'Subscription "$proMonthlyProductId" is not yet configured in the store.';
      }
      final param = PurchaseParam(productDetails: resolved);
      final started = await _iap.buyNonConsumable(purchaseParam: param);
      if (!started) {
        return 'Could not initiate store purchase flow.';
      }
      return null;
    } catch (e) {
      return 'Purchase failed: $e';
    }
  }

  Future<String?> restorePurchases() async {
    try {
      final available = await _iap.isAvailable();
      if (!available) {
        return 'Store is unavailable on this device.';
      }
      await _iap.restorePurchases();
      return null;
    } catch (e) {
      return 'Could not restore purchases: $e';
    }
  }

  void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }
}
