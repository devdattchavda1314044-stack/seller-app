import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../core/theme/app_colors.dart';

enum LoginMethod {
  phone('Phone', Icons.phone_outlined, Icons.phone_rounded),
  email('Email', Icons.mail_outline_rounded, Icons.mail_rounded);

  const LoginMethod(this.label, this.icon, this.activeIcon);

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Phone or email, in the springy style of Material 3 Expressive: the filled
/// pill stretches as it flies across and settles with a small bounce. It
/// follows a tap and a swipe.
class LoginMethodSwitch extends StatefulWidget {
  const LoginMethodSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final LoginMethod value;
  final ValueChanged<LoginMethod> onChanged;

  @override
  State<LoginMethodSwitch> createState() => _LoginMethodSwitchState();
}

class _LoginMethodSwitchState extends State<LoginMethodSwitch>
    with SingleTickerProviderStateMixin {
  /// 0 is phone, 1 is email; it goes a little past either while it bounces.
  late final AnimationController _place = AnimationController.unbounded(
    vsync: this,
    value: widget.value.index.toDouble(),
  );

  static const SpringDescription _spring = SpringDescription(
    mass: 1,
    stiffness: 420,
    damping: 27,
  );

  static const double _height = 46;
  static const double _inset = 4;

  @override
  void didUpdateWidget(LoginMethodSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _settle();
  }

  @override
  void dispose() {
    _place.dispose();
    super.dispose();
  }

  void _settle([double velocity = 0]) {
    final double end = widget.value.index.toDouble();
    if (MediaQuery.disableAnimationsOf(context)) {
      _place.value = end;
      return;
    }
    _place.animateWith(SpringSimulation(_spring, _place.value, end, velocity));
  }

  void _dragEnd(DragEndDetails details, double travel) {
    final double velocity = details.velocity.pixelsPerSecond.dx / travel;
    final LoginMethod picked = _place.value + velocity * 0.15 > 0.5
        ? LoginMethod.email
        : LoginMethod.phone;
    if (picked == widget.value) {
      _settle(velocity);
    } else {
      widget.onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final double pill = (constraints.maxWidth - 2 * _inset) / 2;
      return GestureDetector(
        onHorizontalDragUpdate: (details) => _place.value =
            (_place.value + details.delta.dx / pill).clamp(0.0, 1.0),
        onHorizontalDragEnd: (details) => _dragEnd(details, pill),
        onHorizontalDragCancel: _settle,
        child: Container(
          height: _height,
          decoration: BoxDecoration(
            color: const Color(0xFFEBF0FF),
            borderRadius: BorderRadius.circular(_height / 2),
          ),
          child: AnimatedBuilder(
            animation: _place,
            builder: (context, _) {
              final double at = _place.value;
              // Longest and thinnest halfway between the two.
              final double flight = 1 - (2 * at.clamp(0.0, 1.0) - 1).abs();
              final double width = pill * (1 + 0.28 * flight);
              final double height =
                  (_height - 2 * _inset) * (1 - 0.18 * flight);
              return Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.centerLeft,
                children: [
                  Positioned(
                    left: _inset + pill * at - (width - pill) / 2,
                    width: width,
                    height: height,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF3B6BF5), AppColors.primary],
                        ),
                        borderRadius: BorderRadius.circular(_height / 2),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x401F4ED8),
                            blurRadius: 10,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (final LoginMethod method in LoginMethod.values)
                        Expanded(
                          child: Semantics(
                            button: true,
                            selected: method == widget.value,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => widget.onChanged(method),
                              child: _Label(method: method, lit: false),
                            ),
                          ),
                        ),
                    ],
                  ),
                  // The same labels in white, only where the pill is.
                  ClipRRect(
                    clipper: _PillClipper(
                      RRect.fromRectAndRadius(
                        Rect.fromLTWH(
                          _inset + pill * at - (width - pill) / 2,
                          (_height - height) / 2,
                          width,
                          height,
                        ),
                        const Radius.circular(_height / 2),
                      ),
                    ),
                    child: ExcludeSemantics(
                      child: IgnorePointer(
                        child: Row(
                          children: [
                            for (final LoginMethod method in LoginMethod.values)
                              Expanded(
                                child: _Label(method: method, lit: true),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      );
    },
  );
}

class _PillClipper extends CustomClipper<RRect> {
  const _PillClipper(this.pill);

  final RRect pill;

  @override
  RRect getClip(Size size) => pill;

  @override
  bool shouldReclip(_PillClipper oldClipper) => oldClipper.pill != pill;
}

class _Label extends StatelessWidget {
  const _Label({required this.method, required this.lit});

  final LoginMethod method;
  final bool lit;

  @override
  Widget build(BuildContext context) {
    final Color color = lit ? Colors.white : AppColors.secondaryText;
    return SizedBox(
      height: double.infinity,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(lit ? method.activeIcon : method.icon, size: 18, color: color),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              method.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
