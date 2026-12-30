import 'package:flutter_test/flutter_test.dart';
import 'package:seller_panel/auth/screens/splash_screen.dart';
import 'package:seller_panel/main.dart';

void main() {
  testWidgets('the app starts with the splash', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(SplashScreen), findsOneWidget);
  });
}
