import 'package:flutter/material.dart';
import '../../../core/cyber_design_system.dart';
import 'home_shared_widgets.dart';

/// An honest destination for a feature without a supported citizen workflow.
class CitizenFeatureState extends StatelessWidget {
  const CitizenFeatureState({
    super.key,
    required this.title,
    required this.status,
    required this.description,
    required this.icon,
    this.actionLabel,
    this.onAction,
  });
  final String title;
  final String status;
  final String description;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: CyberSpacing.pagePadding,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeroBanner(title: title, subtitle: description, icon: icon),
                const SizedBox(height: 12),
                Text(
                  status,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.secondary,
                  ),
                ),
                if (onAction != null && actionLabel != null) ...[
                  const SizedBox(height: 24),
                  CyberButton(
                    label: actionLabel!,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    onPressed: onAction,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Paint-only entrance: no idle motion and no outgoing live pages.
class CitizenPageEntrance extends StatelessWidget {
  const CitizenPageEntrance({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: CyberMotion.standard,
      curve: CyberMotion.standardCurve,
      child: child,
      builder: (context, value, content) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 6 * (1 - value)),
          child: content,
        ),
      ),
    );
  }
}

class CitizenHoverLift extends StatefulWidget {
  const CitizenHoverLift({super.key, required this.child});
  final Widget child;
  @override
  State<CitizenHoverLift> createState() => _CitizenHoverLiftState();
}

class _CitizenHoverLiftState extends State<CitizenHoverLift> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hovered = true),
    onExit: (_) => setState(() => _hovered = false),
    child: AnimatedContainer(
      duration: CyberMotion.duration(context, CyberMotion.fast),
      curve: CyberMotion.standardCurve,
      transform: Matrix4.translationValues(
        0,
        _hovered && !MediaQuery.disableAnimationsOf(context) ? -2 : 0,
        0,
      ),
      child: widget.child,
    ),
  );
}
