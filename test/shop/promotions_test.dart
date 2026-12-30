import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seller_panel/core/widgets/seller_sheet.dart';
import 'package:seller_panel/shop/models/seller_product_model.dart';
import 'package:seller_panel/shop/models/shop_promotions.dart';
import 'package:seller_panel/shop/screens/seller_product_edit_screen.dart';
import 'package:seller_panel/shop/screens/shop_dashboard_screen.dart';
import 'package:seller_panel/shop/widgets/promotions/banner_sheet.dart';
import 'package:seller_panel/shop/widgets/promotions/festival_products_sheet.dart';

const String _products = 'Show your products in Diwali festival?';

Future<void> _open(
  WidgetTester tester,
  Widget page, {
  Size size = const Size(360, 800),
  double text = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(text)),
        child: child!,
      ),
      home: page,
    ),
  );
  await tester.pumpAndSettle();
}

Finder _row(SellerProduct product) => find.descendant(
  of: find.byType(FestivalProductsSheet),
  matching: find.text(product.name),
);

void main() {
  tearDown(() {
    final ShopPromotions promotions = ShopPromotions.instance;
    promotions.festivalProducts = const [];
    promotions.banners.toList().forEach(promotions.removeBanner);
  });

  testWidgets('the dashboard can be pulled to refresh', (tester) async {
    await _open(tester, const ShopDashboardScreen());
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 300));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(RefreshProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(RefreshProgressIndicator), findsNothing);
  });

  testWidgets('the lines are above Order Performance', (tester) async {
    await _open(tester, const ShopDashboardScreen());
    await tester.scrollUntilVisible(
      find.text('Order Performance'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top(_products), lessThan(top('Add Banners?')));
    expect(top('Add Banners?'), lessThan(top('Order Performance')));
  });

  testWidgets('selected products are counted on the dashboard', (tester) async {
    final [SellerProduct first, SellerProduct second, ...] =
        dummySellerProducts;
    await _open(tester, const ShopDashboardScreen());
    await tester.ensureVisible(find.text(_products));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_products));
    await tester.pumpAndSettle();
    expect(
      tester.widget<SheetButton>(find.byType(SheetButton)).onPressed,
      isNull,
    );

    await tester.tap(_row(second));
    await tester.tap(_row(first));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show 2 products'));
    await tester.pumpAndSettle();
    expect(find.text('2 products added'), findsOneWidget);
    expect(ShopPromotions.instance.festivalProducts, [first, second]);

    // They are still selected the next time, and can be taken off again.
    await tester.tap(find.text(_products));
    await tester.pumpAndSettle();
    await tester.tap(_row(first));
    await tester.tap(_row(second));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove all products'));
    await tester.pumpAndSettle();
    expect(find.textContaining('added'), findsNothing);
  });

  testWidgets('a product opens in edit mode and comes back changed', (
    tester,
  ) async {
    final SellerProduct product = dummySellerProducts.first;
    final String name = product.name;
    addTearDown(() => product.name = name);
    await _open(tester, const Scaffold(body: FestivalProductsSheet()));

    await tester.tap(find.byTooltip('Edit $name'));
    await tester.pumpAndSettle();
    expect(find.byType(SellerProductEditScreen), findsOneWidget);

    product.name = 'New name';
    Navigator.pop(tester.element(find.byType(SellerProductEditScreen)), true);
    await tester.pumpAndSettle();
    expect(find.text('New name'), findsOneWidget);
  });

  testWidgets('a banner is added with its product', (tester) async {
    final SellerProduct product = dummySellerProducts.first;
    await _open(
      tester,
      Scaffold(body: BannerSheet(pickImage: (_) async => 'banner.png')),
    );
    final Finder save = find.byType(SheetButton);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Please add an image'), findsOneWidget);
    expect(find.text('Please enter a title'), findsOneWidget);
    expect(find.text('Please select a product'), findsOneWidget);
    expect(ShopPromotions.instance.banners, isEmpty);

    await tester.ensureVisible(find.text('Add banner image'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add banner image'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('banner_title')),
      'Diwali Dhamaka',
    );
    await tester.enterText(
      find.byKey(const ValueKey('banner_subtitle')),
      'Up to 50% off',
    );
    await tester.ensureVisible(find.text('Select a product'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select a product'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(product.name).last);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    final PromoBanner banner = ShopPromotions.instance.banners.single;
    expect(banner.title, 'Diwali Dhamaka');
    expect(banner.subtitle, 'Up to 50% off');
    expect(banner.image, 'banner.png');
    expect(banner.product, product);
  });

  testWidgets('a banner on the dashboard can be edited and removed', (
    tester,
  ) async {
    ShopPromotions.instance.saveBanner(
      PromoBanner(
        image: 'banner.png',
        title: 'Old title',
        subtitle: '',
        product: dummySellerProducts.first,
      ),
    );
    await _open(tester, const ShopDashboardScreen());
    expect(find.text('1 banner added'), findsOneWidget);

    Future<void> edit() async {
      await tester.ensureVisible(find.byTooltip('Edit banner'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Edit banner'));
      await tester.pumpAndSettle();
    }

    await edit();
    await tester.enterText(
      find.byKey(const ValueKey('banner_title')),
      'New title',
    );
    await tester.tap(find.text('Save banner'));
    await tester.pumpAndSettle();
    expect(find.text('New title'), findsOneWidget);
    expect(find.text('Old title'), findsNothing);
    expect(ShopPromotions.instance.banners, hasLength(1));

    await edit();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(ShopPromotions.instance.banners, isEmpty);
    expect(find.text('New title'), findsNothing);
  });

  testWidgets('the sheets fit a small phone with large text', (tester) async {
    const Size size = Size(320, 640);
    await _open(
      tester,
      const Scaffold(body: FestivalProductsSheet()),
      size: size,
      text: 1.5,
    );
    expect(tester.takeException(), isNull);
    await _open(
      tester,
      const Scaffold(body: BannerSheet()),
      size: size,
      text: 1.5,
    );
    expect(tester.takeException(), isNull);
  });
}
