import 'package:flutter/material.dart';
import '../models/models.dart';

const Color kAccentColor = kPrimaryColor;
const Color kAccentAltColor = kPrimaryColor;
const Color kAccentDeepColor = kPrimaryColor;

/// Bouton de déconnexion Material Design 3 :
/// pastille turquoise avec dégradé, effet d'enfoncement animé et ombre portée.
class LogoutButton extends StatefulWidget {
  final VoidCallback onPressed;
  final String tooltip;

  const LogoutButton({
    super.key,
    required this.onPressed,
    this.tooltip = 'Déconnexion',
  });

  @override
  State<LogoutButton> createState() => _LogoutButtonState();
}

class _LogoutButtonState extends State<LogoutButton> {
  bool _pressed = false;
  bool _hovered = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  void _setHovered(bool value) {
    if (_hovered != value) setState(() => _hovered = value);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.tooltip,
      child: MouseRegion(
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        cursor: SystemMouseCursors.click,
        child: Tooltip(
          message: widget.tooltip,
          child: GestureDetector(
            onTapDown: (_) => _setPressed(true),
            onTapUp: (_) => _setPressed(false),
            onTapCancel: () => _setPressed(false),
            onTap: widget.onPressed,
            child: AnimatedScale(
              scale: _pressed ? 0.88 : 1.0,
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOutCubic,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: _hovered
                        ? const [Color(0xFFFFFFFF), Color(0xFFEAF5EA)]
                        : const [Color(0xFFFFFFFF), Color(0xFFF4F9F4)],
                  ),
                  border: Border.all(color: kPrimaryColor, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: kAccentColor.withValues(
                        alpha: _hovered ? 0.45 : 0.18,
                      ),
                      blurRadius: _hovered ? 14 : 7,
                      spreadRadius: _hovered ? 1 : 0,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.power_settings_new_rounded,
                  size: 19,
                  color: kPrimaryColor.withValues(alpha: _pressed ? 0.6 : 1.0),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}