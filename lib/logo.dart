import 'dart:math';
import 'package:flutter/material.dart';
import 'theme.dart';

/// Original mark: rising sun with rays over a small hourglass drum (Kudukuduppai).
class LogoPainter extends CustomPainter {
  final double progress; final Color drum;
  LogoPainter({this.progress = 1, this.drum = KK.ink});
  @override
  void paint(Canvas c, Size z) {
    final w = z.width, h = z.height, cx = w / 2, base = h * 0.74;
    final sunY = base - h * 0.28 * progress, r = w * 0.22;
    final ray = Paint()..color = KK.coral.withOpacity(.75 * progress)..strokeWidth = w * .02..strokeCap = StrokeCap.round;
    for (var i = 0; i < 9; i++) {
      final a = pi + (pi / 8) * i;
      c.drawLine(Offset(cx + cos(a) * (r + w * .05), sunY + sin(a) * (r + w * .05)),
          Offset(cx + cos(a) * (r + w * .13), sunY + sin(a) * (r + w * .13)), ray);
    }
    c.save();
    c.clipRect(Rect.fromLTWH(0, 0, w, base));
    c.drawCircle(Offset(cx, sunY), r, Paint()..shader = const LinearGradient(colors: [Color(0xFFFFB38A), KK.coral], begin: Alignment.topCenter, end: Alignment.bottomCenter)
        .createShader(Rect.fromCircle(center: Offset(cx, sunY), radius: r)));
    c.restore();
    c.drawLine(Offset(w * .14, base), Offset(w * .86, base), Paint()..color = KK.coral..strokeWidth = w * .02..strokeCap = StrokeCap.round);
    final dw = w * .22, dh = h * .2, top = base + h * .04;
    c.drawPath(
        Path()..moveTo(cx - dw / 2, top)..lineTo(cx + dw / 2, top)..lineTo(cx + dw * .08, top + dh / 2)
          ..lineTo(cx + dw / 2, top + dh)..lineTo(cx - dw / 2, top + dh)..lineTo(cx - dw * .08, top + dh / 2)..close(),
        Paint()..color = drum);
  }
  @override
  bool shouldRepaint(covariant LogoPainter o) => o.progress != progress || o.drum != drum;
}

class KKLogo extends StatelessWidget {
  final double size, progress; final Color? drum;
  const KKLogo({super.key, this.size = 48, this.progress = 1, this.drum});
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size),
      painter: LogoPainter(progress: progress, drum: drum ?? (context.dark ? KK.inkDark : KK.ink)));
}
