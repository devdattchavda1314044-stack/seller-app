import 'package:flutter/foundation.dart';

import 'seller_product_model.dart';

/// A banner for the slider in the customer app. A tap on it there opens
/// [product].
@immutable
class PromoBanner {
  const PromoBanner({
    required this.image,
    required this.title,
    required this.subtitle,
    required this.product,
  });

  /// Path of the picture on this phone.
  final String image;
  final String title;
  final String subtitle;
  final SellerProduct product;
}

/// What the seller puts forward for the festival. Kept only while the app is
/// open, until there is a backend to send it to.
class ShopPromotions extends ChangeNotifier {
  static final ShopPromotions instance = ShopPromotions();

  List<SellerProduct> _festivalProducts = const [];
  List<PromoBanner> _banners = const [];

  List<SellerProduct> get festivalProducts => _festivalProducts;
  List<PromoBanner> get banners => _banners;

  set festivalProducts(List<SellerProduct> products) {
    _festivalProducts = List.unmodifiable(products);
    notifyListeners();
  }

  /// Adds [banner], or puts it in the place of [old].
  void saveBanner(PromoBanner banner, {PromoBanner? old}) {
    _banners = List.unmodifiable([
      for (final PromoBanner item in _banners) item == old ? banner : item,
      if (old == null) banner,
    ]);
    notifyListeners();
  }

  void removeBanner(PromoBanner banner) {
    _banners = List.unmodifiable(_banners.where((item) => item != banner));
    notifyListeners();
  }

  /// A product was edited; what is shown of it may be out of date.
  void productEdited() => notifyListeners();
}
