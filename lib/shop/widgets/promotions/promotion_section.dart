import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../models/seller_product_model.dart';
import '../../models/shop_promotions.dart';
import 'banner_sheet.dart';
import 'festival_products_sheet.dart';
import 'promo_banner_view.dart';

/// The festival lines on the shop dashboard, each with what was added to it.
class PromotionSection extends StatelessWidget {
  const PromotionSection({super.key});

  @override
  Widget build(BuildContext context) {
    final ShopPromotions promotions = ShopPromotions.instance;
    return ListenableBuilder(
      listenable: promotions,
      builder: (context, _) {
        final List<SellerProduct> products = promotions.festivalProducts;
        final List<PromoBanner> banners = promotions.banners;
        return Column(
          children: [
            _Line(
              text: 'Show your products in Diwali festival?',
              button: products.isEmpty ? 'Add' : 'Change',
              added: switch (products.length) {
                0 => null,
                1 => '1 product added',
                final int count => '$count products added',
              },
              onTap: () => showFestivalProductsSheet(context),
              child: products.isEmpty ? null : _ProductStrip(products),
            ),
            const SizedBox(height: 12),
            _Line(
              text: 'Add Banners?',
              button: 'Add',
              added: switch (banners.length) {
                0 => null,
                1 => '1 banner added',
                final int count => '$count banners added',
              },
              onTap: () => showBannerSheet(context),
              child: banners.isEmpty ? null : _BannerStrip(banners),
            ),
          ],
        );
      },
    );
  }
}

/// Looks like "List your business" in the customer app; green once something
/// was added.
class _Line extends StatelessWidget {
  const _Line({
    required this.text,
    required this.button,
    required this.added,
    required this.onTap,
    this.child,
  });

  final String text;
  final String button;
  final String? added;
  final VoidCallback onTap;
  final Widget? child;

  static const Color _blue = Color(0xFF1A73E8);

  @override
  Widget build(BuildContext context) {
    final bool done = added != null;
    return Material(
      color: done ? AppTokens.openFill : const Color(0xFFEAF3FE),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: done ? AppTokens.success : const Color(0xFF3B82F6),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            text,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 14.5,
                              height: 1.25,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                          if (done)
                            Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 15,
                                    color: AppTokens.successStrong,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      added!,
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppTokens.successText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    // The whole line takes the tap.
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: done ? AppTokens.successStrong : _blue,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        button,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (child != null) ...[const SizedBox(height: 10), child!],
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductStrip extends StatelessWidget {
  const _ProductStrip(this.products);

  final List<SellerProduct> products;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        for (final SellerProduct product in products)
          SizedBox(
            width: 68,
            child: Column(
              spacing: 4,
              children: [
                ProductThumb(product, size: 68),
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10.5,
                    color: AppColors.primaryText,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class _BannerStrip extends StatelessWidget {
  const _BannerStrip(this.banners);

  final List<PromoBanner> banners;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // The next one peeks in when there is more than one.
      final double width =
          (constraints.maxWidth - 24) * (banners.length == 1 ? 1 : 0.88);
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          spacing: 10,
          children: [
            for (final PromoBanner banner in banners)
              SizedBox(
                width: width,
                child: Stack(
                  children: [
                    PromoBannerView(
                      image: banner.image,
                      title: banner.title,
                      subtitle: banner.subtitle,
                      productName: banner.product.name,
                    ),
                    Positioned.fill(
                      child: Material(
                        type: MaterialType.transparency,
                        child: InkWell(
                          onTap: () => showBannerSheet(context, banner: banner),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: IconButton(
                        tooltip: 'Edit banner',
                        onPressed: () =>
                            showBannerSheet(context, banner: banner),
                        icon: const CircleAvatar(
                          radius: 14,
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.edit_outlined,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    },
  );
}
