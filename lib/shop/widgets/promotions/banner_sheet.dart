import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/seller_sheet.dart';
import '../../models/seller_product_model.dart';
import '../../models/shop_promotions.dart';
import '../../utils/media_picker_util.dart';
import 'promo_banner_view.dart';

/// Opens the form for a new banner, or for [banner] to change it.
Future<void> showBannerSheet(BuildContext context, {PromoBanner? banner}) =>
    showSellerSheet<void>(context, (_) => BannerSheet(banner: banner));

Future<String?> _pickImage(BuildContext context) async {
  final List<String> paths = await MediaPickerUtil.pickImages(context);
  return paths.isEmpty ? null : paths.first;
}

class BannerSheet extends StatefulWidget {
  const BannerSheet({super.key, this.banner, this.pickImage = _pickImage});

  final PromoBanner? banner;

  /// Path of the picture that was picked, or null.
  final Future<String?> Function(BuildContext context) pickImage;

  @override
  State<BannerSheet> createState() => _BannerSheetState();
}

class _BannerSheetState extends State<BannerSheet> {
  late final _title = TextEditingController(text: widget.banner?.title);
  late final _subtitle = TextEditingController(text: widget.banner?.subtitle);
  late String? _image = widget.banner?.image;
  late SellerProduct? _product = widget.banner?.product;

  /// What is missing is only pointed out after the first try to save.
  bool _tried = false;

  @override
  void dispose() {
    _title.dispose();
    _subtitle.dispose();
    super.dispose();
  }

  Future<void> _choose() async {
    final String? path = await widget.pickImage(context);
    if (path != null && mounted) setState(() => _image = path);
  }

  void _save() {
    final String title = _title.text.trim();
    if (_image == null || title.isEmpty || _product == null) {
      setState(() => _tried = true);
      return;
    }
    ShopPromotions.instance.saveBanner(
      PromoBanner(
        image: _image!,
        title: title,
        subtitle: _subtitle.text.trim(),
        product: _product!,
      ),
      old: widget.banner,
    );
    Navigator.pop(context);
  }

  void _remove() {
    ShopPromotions.instance.removeBanner(widget.banner!);
    Navigator.pop(context);
  }

  String? _error(bool missing, String text) => _tried && missing ? text : null;

  @override
  Widget build(BuildContext context) {
    final bool isNew = widget.banner == null;
    final String? imageError = _error(_image == null, 'Please add an image');
    final String? titleError = _error(
      _title.text.trim().isEmpty,
      'Please enter a title',
    );
    final String? productError = _error(
      _product == null,
      'Please select a product',
    );
    return SellerSheet(
      title: isNew ? 'Add banner' : 'Edit banner',
      footer: Row(
        spacing: 12,
        children: [
          if (!isNew)
            TextButton(
              onPressed: _remove,
              style: TextButton.styleFrom(
                foregroundColor: AppTokens.destructive,
              ),
              child: const Text('Remove'),
            ),
          Expanded(
            child: SheetButton(
              label: isNew ? 'Add banner' : 'Save banner',
              onPressed: _save,
            ),
          ),
        ],
      ),
      children: [
        SheetField(
          label: 'Banner image',
          error: imageError,
          child: _image == null
              ? _EmptyImage(onTap: _choose, hasError: imageError != null)
              : Stack(
                  children: [
                    PromoBannerView(
                      image: _image!,
                      title: _title.text.trim(),
                      subtitle: _subtitle.text.trim(),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: FilledButton.tonal(
                        onPressed: _choose,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Text('Change'),
                      ),
                    ),
                  ],
                ),
        ),
        SheetField(
          label: 'Title',
          error: titleError,
          child: SheetTextField(
            key: const ValueKey('banner_title'),
            controller: _title,
            hint: 'For example: Diwali Dhamaka',
            icon: Icons.title_rounded,
            capitals: TextCapitalization.sentences,
            maxLength: 40,
            hasError: titleError != null,
            onChanged: (_) => setState(() {}),
          ),
        ),
        SheetField(
          label: 'Subtitle (optional)',
          child: SheetTextField(
            key: const ValueKey('banner_subtitle'),
            controller: _subtitle,
            hint: 'For example: Up to 50% off',
            icon: Icons.short_text_rounded,
            capitals: TextCapitalization.sentences,
            action: TextInputAction.done,
            maxLength: 60,
            onChanged: (_) => setState(() {}),
          ),
        ),
        SheetField(
          label: 'Product to open',
          error: productError,
          child: SheetDropdown<SellerProduct>(
            value: _product,
            options: dummySellerProducts,
            labelOf: (product) => product.name,
            hint: 'Select a product',
            icon: Icons.link_rounded,
            hasError: productError != null,
            onChanged: (picked) => setState(() => _product = picked),
          ),
        ),
      ],
    );
  }
}

class _EmptyImage extends StatelessWidget {
  const _EmptyImage({required this.onTap, required this.hasError});

  final VoidCallback onTap;
  final bool hasError;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: PromoBannerView.aspectRatio,
    child: Material(
      color: AppTokens.fieldFill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: hasError ? AppTokens.destructive : AppTokens.borderField,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        // Smaller rather than cut off, with large text.
        child: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              Icon(
                Icons.add_photo_alternate_outlined,
                size: 30,
                color: AppColors.primary,
              ),
              Text(
                'Add banner image',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              Text(
                'A wide photo looks best',
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.secondaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
