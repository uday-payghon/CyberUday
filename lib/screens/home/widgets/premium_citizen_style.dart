import 'package:flutter/material.dart';

import '../../../core/cyber_design_system.dart';

abstract final class CitizenPalette {
  static const teal = Color(0xFF087F78);
  static const deep = Color(0xFF075B57);
  static const aqua = Color(0xFFDDF5F2);
  static const ink = Color(0xFF102332);
  static const canvas = Color(0xFFF4F8FA);
  static const muted = Color(0xFF55667B);
  static const border = Color(0xFFDCE7EC);
  static const success = Color(0xFF16A085);
  static const warning = Color(0xFFD97706);
  static const coral = Color(0xFFC43D35);
  static const coralSoft = Color(0xFFFFEFEA);
  static const paleBlue = Color(0xFFEAF3FF);
  static const blue = Color(0xFF275B90);
  static const radius = BorderRadius.all(Radius.circular(8));

  static bool dark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;
  static Color canvasFor(BuildContext context) =>
      dark(context) ? Theme.of(context).scaffoldBackgroundColor : canvas;
  static Color inkFor(BuildContext context) =>
      dark(context) || MediaQuery.highContrastOf(context)
      ? Theme.of(context).colorScheme.onSurface
      : ink;
  static Color mutedFor(BuildContext context) =>
      MediaQuery.highContrastOf(context)
      ? Theme.of(context).colorScheme.onSurface
      : dark(context)
      ? Theme.of(context).colorScheme.onSurfaceVariant
      : muted;
  static Color accentFor(BuildContext context) =>
      dark(context) ? Theme.of(context).colorScheme.secondary : deep;
  static Color adaptiveSurface(BuildContext context, Color light) {
    if (!dark(context)) return light;
    final surface = Theme.of(context).colorScheme.surface;
    return light == Colors.white
        ? surface
        : Color.alphaBlend(light.withValues(alpha: .08), surface);
  }
}

/// Low-contrast wave artwork used by the mint rail and welcome banner.
class CitizenWaveArtwork extends CustomPainter {
  const CitizenWaveArtwork({this.vertical = false});
  final bool vertical;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()..color = const Color(0x7772D8CF);
    final mint = Path();
    if (vertical) {
      mint.moveTo(w * .45, 0);
      mint.cubicTo(w * .72, h * .014, w * .81, h * .076, w, h * .074);
      mint.lineTo(w, 0);
      mint.close();
      mint.moveTo(0, h * .915);
      mint.cubicTo(w * .37, h * .868, w * .62, h * 1.01, w, h * .957);
      mint.lineTo(w, h);
      mint.lineTo(0, h);
      mint.close();
    } else {
      mint.moveTo(w * .40, h);
      mint.cubicTo(w * .62, h * .92, w * .64, 0, w * .88, h * .26);
      mint.quadraticBezierTo(w * .93, h * .34, w, h * .10);
      mint.lineTo(w, h);
      mint.close();
    }
    canvas.drawPath(mint, paint);
    final contour = Path();
    if (vertical) {
      contour.moveTo(w * .56, 0);
      contour.cubicTo(w * .75, h * .01, w * .87, h * .087, w, h * .082);
      contour.moveTo(0, h * .945);
      contour.cubicTo(w * .37, h * .89, w * .71, h, w, h * .983);
    } else {
      contour.moveTo(w * .35, h);
      contour.cubicTo(w * .61, h * .88, w * .64, h * .04, w * .88, h * .36);
      contour.quadraticBezierTo(w * .93, h * .41, w, h * .16);
    }
    canvas.drawPath(
      contour,
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..color = const Color(0xAAFFFFFF),
    );
  }

  @override
  bool shouldRepaint(CitizenWaveArtwork oldDelegate) =>
      oldDelegate.vertical != vertical;
}

class CitizenSurface extends StatefulWidget {
  const CitizenSurface({
    super.key,
    required this.child,
    this.onTap,
    this.background = Colors.white,
    this.padding = const EdgeInsets.all(18),
    this.minHeight = 0,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color background;
  final EdgeInsets padding;
  final double minHeight;

  @override
  State<CitizenSurface> createState() => _CitizenSurfaceState();
}

class _CitizenSurfaceState extends State<CitizenSurface> {
  bool _hover = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final interactive = widget.onTap != null;
    final scheme = Theme.of(context).colorScheme;
    final active = interactive && (_hover || _focused);
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: widget.minHeight),
      child: Padding(padding: widget.padding, child: widget.child),
    );
    return AnimatedContainer(
      duration: CyberMotion.duration(context, CyberMotion.fast),
      decoration: BoxDecoration(
        borderRadius: CitizenPalette.radius,
        boxShadow: [
          BoxShadow(
            color: CitizenPalette.ink.withValues(alpha: active ? .12 : .05),
            blurRadius: active ? 18 : 9,
            offset: Offset(0, active ? 5 : 2),
          ),
        ],
      ),
      child: Material(
        color: CitizenPalette.adaptiveSurface(context, widget.background),
        shape: RoundedRectangleBorder(
          borderRadius: CitizenPalette.radius,
          side: BorderSide(
            color: _focused
                ? scheme.secondary
                : CitizenPalette.dark(context) ||
                      MediaQuery.highContrastOf(context)
                ? scheme.outlineVariant
                : CitizenPalette.border,
          ),
        ),
        child: interactive
            ? InkWell(
                borderRadius: CitizenPalette.radius,
                onTap: widget.onTap,
                onHover: (value) => setState(() => _hover = value),
                onFocusChange: (value) => setState(() => _focused = value),
                child: content,
              )
            : content,
      ),
    );
  }
}

class CitizenGlyph extends StatelessWidget {
  const CitizenGlyph(
    this.icon, {
    super.key,
    this.tint = CitizenPalette.teal,
    this.fill = CitizenPalette.aqua,
    this.size = 44,
  });
  final IconData icon;
  final Color tint;
  final Color fill;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: CitizenPalette.dark(context)
            ? (tint == CitizenPalette.coral
                  ? Theme.of(context).colorScheme.errorContainer
                  : Theme.of(context).colorScheme.secondaryContainer)
            : fill,
        borderRadius: CitizenPalette.radius,
      ),
      child: Center(
        child: Icon(
          icon,
          size: size * .49,
          color: CitizenPalette.dark(context)
              ? (tint == CitizenPalette.coral
                    ? Theme.of(context).colorScheme.onErrorContainer
                    : Theme.of(context).colorScheme.onSecondaryContainer)
              : tint,
        ),
      ),
    ),
  );
}

class CitizenSectionTitle extends StatelessWidget {
  const CitizenSectionTitle(this.title, {super.key, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        child: Text(
          title,
          style: TextStyle(
            color: CitizenPalette.inkFor(context),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      if (subtitle != null) ...[
        const SizedBox(height: 4),
        Text(
          subtitle!,
          style: TextStyle(color: CitizenPalette.mutedFor(context)),
        ),
      ],
    ],
  );
}

class CitizenBrandMark extends StatelessWidget {
  const CitizenBrandMark({super.key, required this.size});
  final double size;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: CitizenPalette.dark(context)
          ? const Color(0xFFEAF4F2)
          : Colors.transparent,
      borderRadius: CitizenPalette.radius,
    ),
    child: Image.asset(
      'assets/cyber_uday_mark.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
    ),
  );
}
