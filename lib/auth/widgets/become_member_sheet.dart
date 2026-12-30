import 'package:flutter/material.dart';

import '../../core/constants/indian_states.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/seller_sheet.dart';
import '../../services/models/service_listing_model.dart';

Future<void> showBecomeMemberSheet(BuildContext context) =>
    showSellerSheet<void>(context, (_) => const BecomeMemberSheet());

enum _Business { products, services }

enum _Field { name, shop, category, state, city, email }

/// The form a new seller fills in.
class BecomeMemberSheet extends StatefulWidget {
  const BecomeMemberSheet({super.key});

  @override
  State<BecomeMemberSheet> createState() => _BecomeMemberSheetState();
}

class _BecomeMemberSheetState extends State<BecomeMemberSheet> {
  final _name = TextEditingController();
  final _shop = TextEditingController();
  final _city = TextEditingController();
  final _email = TextEditingController();

  final Map<_Field, GlobalKey> _places = {
    for (final _Field field in _Field.values) field: GlobalKey(),
  };
  Map<_Field, String> _errors = {};

  _Business _business = _Business.products;
  ServiceCategoryOption? _category;
  String? _state;
  bool _startup = false;

  /// True once a complete form was submitted: nothing receives it yet, and
  /// the form says so.
  bool _notSent = false;

  static final RegExp _emailAddress = RegExp(
    r'^[\w.+-]+@([\w-]+\.)+[\w-]{2,}$',
  );

  @override
  void dispose() {
    _name.dispose();
    _shop.dispose();
    _city.dispose();
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    FocusManager.instance.primaryFocus?.unfocus();
    final bool products = _business == _Business.products;
    setState(() {
      _errors = {
        if (_name.text.trim().isEmpty) _Field.name: 'Please enter your name',
        if (products && _shop.text.trim().isEmpty)
          _Field.shop: 'Please enter your shop name',
        if (!products && _category == null)
          _Field.category: 'Please select a service category',
        if (_state == null) _Field.state: 'Please select your state',
        if (_city.text.trim().isEmpty) _Field.city: 'Please enter your city',
        if (!_emailAddress.hasMatch(_email.text.trim()))
          _Field.email: 'Please enter a valid email address',
      };
      _notSent = _errors.isEmpty;
    });
    if (_errors.isEmpty) return;
    // The first mistake may be scrolled out of sight.
    final BuildContext? place = _places[_errors.keys.first]!.currentContext;
    if (place != null) {
      Scrollable.ensureVisible(
        place,
        alignment: 0.1,
        duration: const Duration(milliseconds: 250),
      );
    }
  }

  void _change(_Field? field, [VoidCallback? change]) => setState(() {
    change?.call();
    _errors.remove(field);
    _notSent = false;
  });

  Widget _text(
    _Field field,
    TextEditingController controller, {
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboard,
    TextCapitalization capitals = TextCapitalization.words,
    TextInputAction action = TextInputAction.next,
  }) => SheetField(
    key: _places[field],
    label: label,
    error: _errors[field],
    child: SheetTextField(
      key: ValueKey('member_${field.name}'),
      controller: controller,
      hint: hint,
      icon: icon,
      keyboard: keyboard,
      capitals: capitals,
      action: action,
      hasError: _errors.containsKey(field),
      onChanged: (_) => _change(field),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SellerSheet(
      title: 'Become a member',
      subtitle: 'Start selling on UDUR',
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_notSent)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'Registration is opening soon. Your details were not sent yet.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppTokens.destructive),
              ),
            ),
          SheetButton(label: 'Become a member', onPressed: _submit),
        ],
      ),
      children: [
        _text(
          _Field.name,
          _name,
          label: 'Seller name',
          hint: 'Enter your full name',
          icon: Icons.person_outline_rounded,
          keyboard: TextInputType.name,
        ),
        SheetField(
          label: 'Business type',
          child: SheetChoice<_Business>(
            value: _business,
            options: const {
              _Business.products: 'Products',
              _Business.services: 'Services',
            },
            onChanged: (picked) => _change(null, () {
              _business = picked;
              _errors
                ..remove(_Field.shop)
                ..remove(_Field.category);
            }),
          ),
        ),
        if (_business == _Business.products)
          _text(
            _Field.shop,
            _shop,
            label: 'Shop name',
            hint: 'Enter your shop name',
            icon: Icons.storefront_outlined,
          )
        else
          SheetField(
            key: _places[_Field.category],
            label: 'Service category',
            error: _errors[_Field.category],
            child: SheetDropdown<ServiceCategoryOption>(
              value: _category,
              options: serviceCategories,
              labelOf: (option) => option.name,
              hint: 'Select what you offer',
              icon: Icons.category_outlined,
              hasError: _errors.containsKey(_Field.category),
              onChanged: (picked) =>
                  _change(_Field.category, () => _category = picked),
            ),
          ),
        SheetField(
          key: _places[_Field.state],
          label: 'State',
          error: _errors[_Field.state],
          child: SheetDropdown<String>(
            value: _state,
            options: indianStates,
            labelOf: (option) => option,
            hint: 'Select your state',
            icon: Icons.map_outlined,
            hasError: _errors.containsKey(_Field.state),
            onChanged: (picked) => _change(_Field.state, () => _state = picked),
          ),
        ),
        _text(
          _Field.city,
          _city,
          label: 'City',
          hint: 'Enter your city',
          icon: Icons.location_city_outlined,
        ),
        _text(
          _Field.email,
          _email,
          label: 'Email',
          hint: 'Enter your email address',
          icon: Icons.mail_outline_rounded,
          keyboard: TextInputType.emailAddress,
          capitals: TextCapitalization.none,
          action: TextInputAction.done,
        ),
        SheetField(
          label: 'Is your business a startup?',
          child: SheetChoice<bool>(
            value: _startup,
            options: const {true: 'Yes', false: 'No'},
            onChanged: (picked) => _change(null, () => _startup = picked),
          ),
        ),
      ],
    );
  }
}
