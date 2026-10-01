import 'package:flutter/material.dart';
import '../../models/models.dart';

/// Icône d'onglet de la barre de navigation basse.
/// L'onglet sélectionné est identifié par une pastille blanche et une icône
/// verte : sur le fond vert foncé de la barre, un simple changement de couleur
/// de libellé ne suffit pas à être visible.
class NavIcon extends StatelessWidget {
  final IconData icon;
  final bool selected;

  /// Badge optionnel (compteur de demandes).
  final Widget? badge;

  const NavIcon({
    super.key,
    required this.icon,
    required this.selected,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.symmetric(
        horizontal: selected ? 14 : 8,
        vertical: selected ? 4 : 2,
      ),
      decoration: BoxDecoration(
        color: selected ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(
            icon,
            size: selected ? 22 : 20,
            color: selected ? kPrimaryColor : const Color(0x99FFFFFF),
          ),
          if (badge != null) Positioned(right: -10, top: -6, child: badge!),
        ],
      ),
    );
  }
}