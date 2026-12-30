import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/seller_sheet.dart';

Future<void> showPrivacyPolicySheet(BuildContext context) =>
    showSellerSheet<void>(context, (_) => const _PrivacyPolicySheet());

/// Placeholder text until the policy comes from the backend.
const List<(String, String)> _sections = [
  (
    'Information we collect',
    'Your name, phone number, email address, shop or service details and '
        'address, and the products or services you add to UDUR.',
  ),
  (
    'How we use it',
    'To set up your seller account, show your products and services to '
        'customers, pass orders and bookings on to you, and help you when you '
        'contact us.',
  ),
  (
    'What customers can see',
    'Your business name, photos, offers and business hours are shown in the '
        'UDUR app. Your password is never shown to anyone.',
  ),
  (
    'Sharing',
    'Details needed to complete an order can be shared with the customer and '
        'the delivery partner of that order.',
  ),
  (
    'Your choices',
    'You can change your business details from your profile at any time, and '
        'ask us to close your account.',
  ),
];

class _PrivacyPolicySheet extends StatelessWidget {
  const _PrivacyPolicySheet();

  @override
  Widget build(BuildContext context) => SellerSheet(
    title: 'Privacy Policy',
    subtitle: 'Sample text, the final policy will be added later',
    footer: SheetButton(label: 'Okay', onPressed: () => Navigator.pop(context)),
    children: [
      for (final (String title, String text) in _sections) ...[
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryText,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            height: 1.5,
            color: AppTokens.tertiaryText,
          ),
        ),
        const SizedBox(height: 16),
      ],
    ],
  );
}
