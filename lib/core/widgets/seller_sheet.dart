import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Opens a [SellerSheet] from the bottom.
Future<T?> showSellerSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(SellerSheet.topRadius),
        ),
      ),
      builder: builder,
    );

/// The body of a sheet: title and close button, scrolling content, and a
/// button that stays above the keyboard.
class SellerSheet extends StatelessWidget {
  const SellerSheet({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
    this.footer,
  });

  /// Kept small on purpose.
  static const double topRadius = 8;

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 8, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryText,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.secondaryText,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTokens.dividerStrong),
          Flexible(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
          if (footer != null)
            DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppTokens.dividerStrong)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: footer,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The filled button at the bottom of a sheet.
class SheetButton extends StatelessWidget {
  const SheetButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.primary,
      minimumSize: const Size.fromHeight(46),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    ),
    child: Text(label),
  );
}

/// Name of a field, with what is wrong with it underneath.
class SheetField extends StatelessWidget {
  const SheetField({
    super.key,
    required this.label,
    required this.child,
    this.error,
  });

  final String label;
  final String? error;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppTokens.tertiaryText,
          ),
        ),
        const SizedBox(height: 6),
        child,
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              error!,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppTokens.destructive,
              ),
            ),
          ),
      ],
    ),
  );
}

InputDecoration _decoration(String hint, {IconData? icon, bool error = false}) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: color, width: width),
      );
  final Color idle = error ? AppTokens.destructive : AppTokens.borderField;
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(fontSize: 13.5, color: AppTokens.mutedText),
    prefixIcon: icon == null
        ? null
        : Icon(icon, size: 19, color: AppColors.secondaryText),
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    border: border(idle),
    enabledBorder: border(idle),
    focusedBorder: border(AppColors.primary, 1.5),
  );
}

const TextStyle _valueStyle = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w500,
  color: AppColors.primaryText,
);

class SheetTextField extends StatelessWidget {
  const SheetTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.icon,
    this.hasError = false,
    this.keyboard,
    this.capitals = TextCapitalization.none,
    this.action = TextInputAction.next,
    this.maxLength,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final IconData? icon;
  final bool hasError;
  final TextInputType? keyboard;
  final TextCapitalization capitals;
  final TextInputAction action;
  final int? maxLength;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: keyboard,
    textCapitalization: capitals,
    textInputAction: action,
    inputFormatters: [
      if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
    ],
    onChanged: onChanged,
    style: _valueStyle,
    decoration: _decoration(hint, icon: icon, error: hasError),
  );
}

class SheetDropdown<T extends Object> extends StatelessWidget {
  const SheetDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.labelOf,
    required this.hint,
    required this.onChanged,
    this.icon,
    this.hasError = false,
  });

  final T? value;
  final List<T> options;
  final String Function(T) labelOf;
  final String hint;
  final ValueChanged<T> onChanged;
  final IconData? icon;
  final bool hasError;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T>(
    initialValue: value,
    isExpanded: true,
    menuMaxHeight: 320,
    borderRadius: BorderRadius.circular(8),
    icon: const Icon(
      Icons.keyboard_arrow_down_rounded,
      color: AppColors.secondaryText,
    ),
    style: Theme.of(context).textTheme.bodyLarge?.merge(_valueStyle),
    decoration: _decoration(hint, icon: icon, error: hasError),
    items: [
      for (final T option in options)
        DropdownMenuItem<T>(
          value: option,
          child: Text(labelOf(option), overflow: TextOverflow.ellipsis),
        ),
    ],
    onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
    onChanged: (T? picked) {
      if (picked != null) onChanged(picked);
    },
  );
}

/// Two or three choices next to each other, one of them picked.
class SheetChoice<T extends Object> extends StatelessWidget {
  const SheetChoice({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => SegmentedButton<T>(
    segments: [
      for (final MapEntry<T, String> option in options.entries)
        ButtonSegment<T>(value: option.key, label: Text(option.value)),
    ],
    selected: {value},
    expandedInsets: EdgeInsets.zero,
    onSelectionChanged: (Set<T> picked) => onChanged(picked.first),
    style: SegmentedButton.styleFrom(
      foregroundColor: AppColors.secondaryText,
      selectedForegroundColor: AppColors.primary,
      selectedBackgroundColor: AppTokens.actionSoft,
      side: const BorderSide(color: AppTokens.borderField),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
