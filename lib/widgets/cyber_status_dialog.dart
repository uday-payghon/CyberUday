import 'package:flutter/material.dart';

import '../core/cyber_design_system.dart';

enum CyberDialogTone { info, success, warning, error }

Future<T?> showCyberFormDialog<T>(BuildContext context, WidgetBuilder build) {
  final navigator = Navigator.of(context);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final reduced =
      MediaQuery.disableAnimationsOf(context) ||
      MediaQuery.accessibleNavigationOf(context);
  return navigator.push(
    RawDialogRoute<T>(
      requestFocus: true,
      traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop,
      barrierDismissible: false,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: const Color(0x880F172A),
      transitionDuration: reduced ? Duration.zero : CyberMotion.standard,
      pageBuilder: (context, _, _) =>
          themes.wrap(SafeArea(child: build(context))),
      transitionBuilder: (_, animation, _, child) => reduced
          ? child
          : FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween(begin: .96, end: 1.0).animate(animation),
                child: child,
              ),
            ),
    ),
  );
}

/// Returns true only when the primary action is selected.
Future<bool> showCyberStatusDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String primaryLabel,
  String? secondaryLabel,
  CyberDialogTone tone = CyberDialogTone.info,
  bool showClose = false,
}) async {
  final material = MaterialLocalizations.of(context);
  final media = MediaQuery.maybeOf(context);
  final reduceMotion =
      (media?.disableAnimations ?? false) ||
      (media?.accessibleNavigation ?? false);
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final (icon, foreground, background) = switch (tone) {
    CyberDialogTone.info => (
      Icons.info_outline,
      CyberColors.brandAccent,
      const Color(0xFFE6F5F3),
    ),
    CyberDialogTone.success => (
      Icons.check_circle_outline,
      CyberColors.success,
      CyberColors.successContainer,
    ),
    CyberDialogTone.warning => (
      Icons.warning_amber_rounded,
      CyberColors.warning,
      CyberColors.warningContainer,
    ),
    CyberDialogTone.error => (
      Icons.error_outline,
      CyberColors.danger,
      CyberColors.dangerContainer,
    ),
  };
  final route = RawDialogRoute<bool>(
    requestFocus: true,
    traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop,
    barrierDismissible: true,
    barrierLabel: material.modalBarrierDismissLabel,
    barrierColor: const Color(0x880F172A),
    transitionDuration: reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 180),
    transitionBuilder: (_, animation, _, child) {
      if (reduceMotion) return child;
      final progress = animation.drive(CurveTween(curve: Curves.easeOutCubic));
      return FadeTransition(
        opacity: progress,
        child: ScaleTransition(
          scale: progress.drive(Tween(begin: 0.96, end: 1.0)),
          child: child,
        ),
      );
    },
    pageBuilder: (dialogContext, _, _) => themes.wrap(
      SafeArea(
        child: AlertDialog(
          key: const Key('cyber-status-dialog'),
          alignment: Alignment.center,
          constraints: const BoxConstraints(maxWidth: 440),
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 20,
          ),
          scrollable: true,
          backgroundColor: Theme.of(dialogContext).colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          shadowColor: const Color(0x40111827),
          elevation: 16,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          icon: Stack(
            alignment: Alignment.center,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: background,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Icon(icon, color: foreground, size: 26),
                ),
              ),
              if (showClose)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: IconButton(
                    tooltip: material.closeButtonTooltip,
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    icon: const Icon(Icons.close),
                  ),
                ),
            ],
          ),
          title: Text(title, textAlign: TextAlign.center),
          content: message.isEmpty
              ? null
              : Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(dialogContext).colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
          actionsAlignment: MainAxisAlignment.center,
          actionsOverflowAlignment: OverflowBarAlignment.center,
          actionsOverflowButtonSpacing: 8,
          actions: [
            if (secondaryLabel != null)
              TextButton(
                autofocus: tone == CyberDialogTone.warning,
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(secondaryLabel, textAlign: TextAlign.center),
              ),
            FilledButton(
              autofocus:
                  tone != CyberDialogTone.warning || secondaryLabel == null,
              style: FilledButton.styleFrom(
                backgroundColor: CyberColors.brandAccent,
                foregroundColor: CyberColors.onBrandAccent,
                minimumSize: const Size(48, 48),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(primaryLabel, textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    ),
  );
  final result = await navigator.push(route);
  await route.completed;
  return result == true;
}
