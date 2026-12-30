import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/seller_sheet.dart';
import '../../models/seller_product_model.dart';
import '../../models/shop_promotions.dart';
import '../../screens/seller_product_edit_screen.dart';

Future<void> showFestivalProductsSheet(BuildContext context) =>
    showSellerSheet<void>(context, (_) => const FestivalProductsSheet());

/// The shop's products, to pick the ones customers see for the festival.
class FestivalProductsSheet extends StatefulWidget {
  const FestivalProductsSheet({super.key});

  @override
  State<FestivalProductsSheet> createState() => _FestivalProductsSheetState();
}

class _FestivalProductsSheetState extends State<FestivalProductsSheet> {
  late final Set<SellerProduct> _picked = {
    ...ShopPromotions.instance.festivalProducts,
  };

  void _toggle(SellerProduct product) => setState(() {
    if (!_picked.remove(product)) _picked.add(product);
  });

  Future<void> _edit(SellerProduct product) async {
    final bool? changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => SellerProductEditScreen(product: product),
      ),
    );
    if (changed != true) return;
    ShopPromotions.instance.productEdited();
    if (mounted) setState(() {});
  }

  void _save() {
    ShopPromotions.instance.festivalProducts = [
      for (final SellerProduct product in dummySellerProducts)
        if (_picked.contains(product)) product,
    ];
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final int count = _picked.length;
    final bool hadSome = ShopPromotions.instance.festivalProducts.isNotEmpty;
    return SellerSheet(
      title: 'Diwali festival products',
      subtitle: 'Select the products you want to show',
      footer: SheetButton(
        label: switch (count) {
          0 => hadSome ? 'Remove all products' : 'Select products',
          1 => 'Show 1 product',
          _ => 'Show $count products',
        },
        onPressed: count == 0 && !hadSome ? null : _save,
      ),
      children: [
        if (dummySellerProducts.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Text(
              'You have not added any products yet',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14),
            ),
          ),
        for (final SellerProduct product in dummySellerProducts)
          _ProductRow(
            product: product,
            picked: _picked.contains(product),
            onTap: () => _toggle(product),
            onEdit: () => _edit(product),
          ),
      ],
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({
    required this.product,
    required this.picked,
    required this.onTap,
    required this.onEdit,
  });

  final SellerProduct product;
  final bool picked;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: picked ? AppTokens.surfaceSelected : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: picked ? AppColors.primary : AppTokens.borderField,
          width: picked ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        selected: picked,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: Checkbox(
                    value: picked,
                    activeColor: AppColors.primary,
                    onChanged: (_) => onTap(),
                  ),
                ),
                ProductThumb(product, size: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.25,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text.rich(
                        TextSpan(
                          text: '₹${product.newPrice.toStringAsFixed(0)}  ',
                          children: [
                            if (product.oldPrice > product.newPrice)
                              TextSpan(
                                text: '₹${product.oldPrice.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w400,
                                  color: AppTokens.mutedText,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            if (!product.isActive)
                              const TextSpan(
                                text: '  Inactive',
                                style: TextStyle(color: AppTokens.destructive),
                              ),
                          ],
                        ),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit ${product.name}',
                  onPressed: onEdit,
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 19,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// The first picture of a product.
class ProductThumb extends StatelessWidget {
  const ProductThumb(this.product, {super.key, required this.size});

  final SellerProduct product;
  final double size;

  static const Widget _none = Icon(
    Icons.image_outlined,
    color: AppTokens.mutedText,
  );

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: Container(
      width: size,
      height: size,
      color: AppTokens.tile,
      child: product.images.isEmpty
          ? _none
          : Image.asset(
              product.images.first,
              fit: BoxFit.cover,
              cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                  .round(),
              errorBuilder: (_, _, _) => _none,
            ),
    ),
  );
}
