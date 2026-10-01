import 'package:flutter/material.dart';
import '../../models/models.dart';

/// Une entrée d'action rapide.
class QuickAction {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  final String? badge;

  const QuickAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.color = kPrimaryColor,
    this.badge,
  });
}

/// Rangée d'actions rapides Material Design 3 :
/// cartes tactiles avec effet d'encre, halo d'accent et révélation en cascade.
class QuickActions extends StatefulWidget {
  final String title;
  final List<QuickAction> actions;

  const QuickActions({
    super.key,
    required this.actions,
    this.title = 'Actions rapides',
  });

  @override
  State<QuickActions> createState() => _QuickActionsState();
}

class _QuickActionsState extends State<QuickActions> {
  int? _pressedIndex;

  @override
  Widget build(BuildContext context) {
    if (widget.actions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
          child: Row(
            children: [
              const Icon(Icons.bolt_rounded, color: kPrimaryColor, size: 18),
              const SizedBox(width: 6),
              Text(
                widget.title,
                style: const TextStyle(
                  color: kTextPrimaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            // 2 colonnes sur téléphone, 4 sur tablette.
            final columns = constraints.maxWidth >= 560 ? 4 : 2;
            final spacing = 12.0;
            final itemWidth =
                (constraints.maxWidth - spacing * (columns - 1)) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: List.generate(widget.actions.length, (i) {
                return _QuickActionTile(
                  action: widget.actions[i],
                  width: itemWidth,
                  delay: Duration(milliseconds: i * 70),
                  pressed: _pressedIndex == i,
                  onPress: () => setState(() => _pressedIndex = i),
                  onRelease: () {
                    if (_pressedIndex == i) {
                      setState(() => _pressedIndex = null);
                    }
                  },
                );
              }),
            );
          },
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatefulWidget {
  final QuickAction action;
  final double width;
  final Duration delay;
  final bool pressed;
  final VoidCallback onPress;
  final VoidCallback onRelease;

  const _QuickActionTile({
    required this.action,
    required this.width,
    required this.delay,
    required this.pressed,
    required this.onPress,
    required this.onRelease,
  });

  @override
  State<_QuickActionTile> createState() => _QuickActionTileState();
}

class _QuickActionTileState extends State<_QuickActionTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
    );

    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = curved;
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(curved);

    Future.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final action = widget.action;

    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: AnimatedScale(
          scale: widget.pressed ? 0.95 : 1.0,
          duration: const Duration(milliseconds: 130),
          curve: Curves.easeOutCubic,
          child: Material(
            color: action.color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: action.onTap,
              onHighlightChanged: (highlighted) =>
                  highlighted ? widget.onPress() : widget.onRelease(),
              splashColor: action.color.withValues(alpha: 0.18),
              highlightColor: action.color.withValues(alpha: 0.07),
              child: Container(
                width: widget.width,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: action.color.withValues(
                      alpha: widget.pressed ? 0.55 : 0.28,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: action.color.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(action.icon, color: action.color, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            action.label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: kTextPrimaryColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              height: 1.2,
                            ),
                          ),
                          if (action.badge != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              action.badge!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: action.color,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}