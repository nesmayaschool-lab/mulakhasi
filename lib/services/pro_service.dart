import 'dart:async';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../core/app_settings.dart';

class ProService {
  // المعرّف يُنشأ في Google Play Console كمنتج "مرة واحدة" (non-consumable)
  static const productId = 'pro_lifetime';
  static final _iap = InAppPurchase.instance;
  static StreamSubscription<List<PurchaseDetails>>? _sub;

  static Future<void> init() async {
    _sub = _iap.purchaseStream.listen(_onPurchases);
    await _iap.restorePurchases();
  }

  static Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final p in list) {
      if (p.productID != productId) continue;
      if (p.status == PurchaseStatus.purchased ||
          p.status == PurchaseStatus.restored) {
        await AppSettings.instance.setPro(true);
      }
      if (p.pendingCompletePurchase) {
        await _iap.completePurchase(p);
      }
    }
  }

  static Future<bool> buy() async {
    if (!await _iap.isAvailable()) return false;
    final response = await _iap.queryProductDetails({productId});
    if (response.productDetails.isEmpty) return false;
    final param = PurchaseParam(productDetails: response.productDetails.first);
    return _iap.buyNonConsumable(purchaseParam: param);
  }

  static Future<void> restore() => _iap.restorePurchases();
}
