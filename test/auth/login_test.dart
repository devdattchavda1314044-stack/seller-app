import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seller_panel/auth/screens/login_screen.dart';
import 'package:seller_panel/auth/screens/splash_screen.dart';
import 'package:seller_panel/auth/widgets/become_member_sheet.dart';
import 'package:seller_panel/auth/widgets/login_form.dart';
import 'package:seller_panel/auth/widgets/login_method_switch.dart';
import 'package:seller_panel/services/screens/services_dashboard_screen.dart';
import 'package:seller_panel/shop/screens/shop_dashboard_screen.dart';

/// The product strip on top never stops moving, so nothing here can settle.
Future<void> _wait(WidgetTester tester) async {
  for (int i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _open(
  WidgetTester tester, {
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
      home: const LoginScreen(),
    ),
  );
  await _wait(tester);
}

/// The password box, hidden until Continue, is there too.
final Finder _input = find.byType(TextField).last;

Future<void> _openMemberForm(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Become a member'));
  await tester.tap(find.text('Become a member'));
  await _wait(tester);
  expect(find.byType(BecomeMemberSheet), findsOneWidget);
}

Finder _inForm(Finder finder) =>
    find.descendant(of: find.byType(BecomeMemberSheet), matching: finder);

Future<void> _tapInForm(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _wait(tester);
}

Future<void> _pick(WidgetTester tester, String hint, String option) async {
  await _tapInForm(tester, _inForm(find.text(hint)));
  await tester.tap(find.text(option).last);
  await _wait(tester);
}

void main() {
  testWidgets('the splash opens the login screen', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
    expect(find.text('SELLER'), findsOneWidget);
    await tester.pump(SplashScreen.duration);
    await _wait(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
  });

  testWidgets('a tap or a swipe swaps phone and email, and keeps what was '
      'typed', (tester) async {
    await _open(tester);
    await tester.enterText(_input, '9876543210');

    await tester.tap(find.text('Email').first);
    await _wait(tester);
    expect(find.text('Enter email address'), findsOneWidget);
    expect(find.text('9876543210'), findsNothing);

    await tester.drag(find.byType(LoginMethodSwitch), const Offset(-200, 0));
    await _wait(tester);
    expect(find.text('9876543210'), findsOneWidget);
  });

  testWidgets('logs in with a phone number, also after going back', (
    tester,
  ) async {
    await _open(tester);
    await tester.enterText(_input, '9876543210');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await _wait(tester);
    await tester.tap(find.text('Back'));
    await _wait(tester);
    expect(find.text('9876543210'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await _wait(tester);
    await tester.enterText(find.byType(TextField).first, '1234');
    await tester.tap(find.text('Login'));
    await _wait(tester);
    expect(find.byType(ShopDashboardScreen), findsOneWidget);
  });

  testWidgets('logs in with an email address', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Email').first);
    await _wait(tester);
    await tester.enterText(_input, 'service@service.com');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await _wait(tester);
    await tester.enterText(find.byType(TextField).first, '1234');
    await tester.tap(find.text('Login'));
    await _wait(tester);
    expect(find.byType(ServicesDashboardScreen), findsOneWidget);
  });

  testWidgets('the text box and the button are equally high', (tester) async {
    await _open(tester);
    final Finder button = find.ancestor(
      of: find.text('Continue'),
      matching: find.byType(AnimatedContainer),
    );
    final Finder box = find
        .ancestor(of: _input, matching: find.byType(Container))
        .first;
    expect(tester.getSize(button.first).height, LoginForm.controlHeight);
    expect(tester.getSize(box).height, LoginForm.controlHeight);
    expect(LoginForm.controlHeight, lessThan(52));
  });

  testWidgets('the privacy policy opens and closes', (tester) async {
    await _open(tester);
    await tester.ensureVisible(find.text('Privacy Policy'));
    await tester.tap(find.text('Privacy Policy'));
    await _wait(tester);
    expect(find.text('Information we collect'), findsOneWidget);
    await tester.tap(find.text('Okay'));
    await _wait(tester);
    expect(find.text('Information we collect'), findsNothing);
  });

  testWidgets('a member with products gives a shop name', (tester) async {
    await _open(tester);
    await _openMemberForm(tester);
    final Finder submit = _inForm(find.byType(FilledButton));

    await tester.tap(submit);
    await _wait(tester);
    for (final String error in [
      'Please enter your name',
      'Please enter your shop name',
      'Please select your state',
      'Please enter your city',
      'Please enter a valid email address',
    ]) {
      expect(find.text(error), findsOneWidget);
    }
    expect(find.text('Please select a service category'), findsNothing);

    Future<void> type(String field, String text) =>
        tester.enterText(find.byKey(ValueKey('member_$field')), text);
    await type('name', 'Test Seller');
    await type('shop', 'Test Shop');
    await type('city', 'Surat');
    await type('email', 'test@example.com');
    await _pick(tester, 'Select your state', 'Assam');
    await _tapInForm(tester, _inForm(find.text('Yes')));
    await tester.tap(submit);
    await _wait(tester);
    expect(find.textContaining('Please'), findsNothing);
    expect(find.textContaining('were not sent yet'), findsOneWidget);
  });

  testWidgets('a member with services picks a category', (tester) async {
    await _open(tester);
    await _openMemberForm(tester);
    expect(find.text('Shop name'), findsOneWidget);

    await _tapInForm(tester, _inForm(find.text('Services')));
    expect(find.text('Shop name'), findsNothing);
    await _pick(tester, 'Select what you offer', 'Plumbing');
    expect(_inForm(find.text('Plumbing')), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    await _open(tester, size: const Size(320, 640), text: 1.5);
    await tester.tap(find.text('Email').first);
    await _wait(tester);
    await _openMemberForm(tester);
    await _tapInForm(tester, _inForm(find.text('Services')));
    await tester.tap(_inForm(find.byType(FilledButton)));
    await _wait(tester);
    expect(tester.takeException(), isNull);
  });
}
