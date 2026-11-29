import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'theme.dart';

/// Framer-Motion-style entrance (fade + rise) via flutter_animate.
/// Respects the system "reduce motion" setting.
extension Fx on Widget {
  Widget fx(BuildContext c, {int delay = 0}) => MediaQuery.of(c).disableAnimations
      ? this
      : animate(delay: Duration(milliseconds: delay))
          .fadeIn(duration: 450.ms)
          .slideY(begin: .08, end: 0, curve: Curves.easeOutCubic);
}

/// Centres content and caps its width so phones, tablets and foldables all look right.
class Constrained extends StatelessWidget {
  final Widget child; final double max;
  const Constrained({super.key, required this.child, this.max = 760});
  @override
  Widget build(BuildContext context) =>
      Align(alignment: Alignment.topCenter, child: ConstrainedBox(constraints: BoxConstraints(maxWidth: max), child: child));
}

class KCard extends StatelessWidget {
  final Widget child; final EdgeInsets padding; final Gradient? gradient;
  final Color? color, borderColor; final VoidCallback? onTap; final double radius;
  const KCard({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.gradient, this.color,
      this.borderColor, this.onTap, this.radius = 24});
  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return Container(
      decoration: BoxDecoration(
          color: gradient == null ? (color ?? context.card) : null, gradient: gradient, borderRadius: r,
          border: Border.all(color: borderColor ?? context.line, width: borderColor == null ? 1 : 2)),
      child: Material(type: MaterialType.transparency, child: InkWell(borderRadius: r, onTap: onTap, child: Padding(padding: padding, child: child))),
    );
  }
}

class IconBadge extends StatelessWidget {
  final IconData icon; final Color color; final double size;
  const IconBadge(this.icon, {super.key, this.color = KK.coral, this.size = 42});
  @override
  Widget build(BuildContext context) => Container(
      width: size, height: size,
      decoration: BoxDecoration(color: color.withOpacity(.14), borderRadius: BorderRadius.circular(size * .32)),
      child: Icon(icon, color: color, size: size * .5));
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.fromLTRB(6, 26, 6, 10),
      child: Text(text.toUpperCase(), style: TextStyle(color: context.muted, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.2)));
}

class SettingRow extends StatelessWidget {
  final IconData icon; final String title; final String? subtitle; final Widget? trailing;
  final VoidCallback? onTap; final Color color;
  const SettingRow({super.key, required this.icon, required this.title, this.subtitle, this.trailing, this.onTap, this.color = KK.coral});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [
            IconBadge(icon, color: color), const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              if (subtitle != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text(subtitle!, style: TextStyle(color: context.muted, fontSize: 13.5, height: 1.35))),
            ])),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          ]),
        ),
      );
}

/// Groups rows inside one rounded card with hairline dividers.
class Group extends StatelessWidget {
  final List<Widget> children;
  const Group(this.children, {super.key});
  @override
  Widget build(BuildContext context) => KCard(
      padding: EdgeInsets.zero,
      child: Column(children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) Divider(height: 1, indent: 72, color: context.line),
          children[i],
        ]
      ]));
}

class Pill extends StatelessWidget {
  final IconData icon; final String text; final Color color;
  const Pill(this.icon, this.text, {super.key, this.color = KK.coral});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(.14), borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: color), const SizedBox(width: 6),
        Flexible(child: Text(text, style: TextStyle(color: color, fontSize: 12.5, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
      ]));
}
