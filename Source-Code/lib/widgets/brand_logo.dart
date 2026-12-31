import 'package:material_ui/material_ui.dart';

class _AttirraMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gold = const Color(0xFFF5C86A);
    final goldLight = const Color(0xFFFFE9A8);
    final white = Colors.white;

    final goldPaint = Paint()
      ..color = gold
      ..strokeWidth = size.width * 0.038
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final lightPaint = Paint()
      ..color = goldLight
      ..strokeWidth = size.width * 0.022
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final whitePaint = Paint()
      ..color = white
      ..strokeWidth = size.width * 0.055
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    // The outer line is a compact wedding-attire garment silhouette.
    final garment = Path()
      ..moveTo(size.width * 0.29, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.30,
        size.height * 0.58,
        size.width * 0.43,
        size.height * 0.48,
      )
      ..quadraticBezierTo(
        size.width * 0.50,
        size.height * 0.42,
        size.width * 0.57,
        size.height * 0.48,
      )
      ..quadraticBezierTo(
        size.width * 0.70,
        size.height * 0.58,
        size.width * 0.71,
        size.height * 0.78,
      )
      ..quadraticBezierTo(
        size.width * 0.50,
        size.height * 0.84,
        size.width * 0.29,
        size.height * 0.78,
      );
    canvas.drawPath(garment, goldPaint);

    // Central A doubles as an embroidered neckline and bodice.
    final letterA = Path()
      ..moveTo(size.width * 0.34, size.height * 0.68)
      ..lineTo(size.width * 0.50, size.height * 0.28)
      ..lineTo(size.width * 0.66, size.height * 0.68);
    canvas.drawPath(letterA, whitePaint);

    canvas.drawLine(
      Offset(size.width * 0.40, size.height * 0.54),
      Offset(size.width * 0.60, size.height * 0.54),
      whitePaint,
    );

    // Gold crown line suggests bridal/ceremonial adornment.
    final crown = Path()
      ..moveTo(size.width * 0.39, size.height * 0.25)
      ..lineTo(size.width * 0.44, size.height * 0.19)
      ..lineTo(size.width * 0.50, size.height * 0.24)
      ..lineTo(size.width * 0.56, size.height * 0.19)
      ..lineTo(size.width * 0.61, size.height * 0.25);
    canvas.drawPath(crown, goldPaint);
    canvas.drawCircle(
      Offset(size.width * 0.50, size.height * 0.14),
      size.width * 0.024,
      Paint()..color = gold,
    );

    // Planner motif: calendar corner, with a subtle completion check.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.63,
          size.height * 0.66,
          size.width * 0.18,
          size.height * 0.18,
        ),
        Radius.circular(size.width * 0.045),
      ),
      lightPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.68, size.height * 0.62),
      Offset(size.width * 0.68, size.height * 0.68),
      lightPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.76, size.height * 0.62),
      Offset(size.width * 0.76, size.height * 0.68),
      lightPaint,
    );
    final check = Path()
      ..moveTo(size.width * 0.67, size.height * 0.74)
      ..lineTo(size.width * 0.71, size.height * 0.78)
      ..lineTo(size.width * 0.77, size.height * 0.71);
    canvas.drawPath(check, goldPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AttirraLogo extends StatelessWidget {
  const AttirraLogo({super.key, this.size = 84, this.compact = false});

  final double size;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2563EB), Color(0xFF5B5FEF), Color(0xFF7C3AED)],
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.65)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6754E8).withValues(alpha: 0.32),
            blurRadius: size * 0.28,
            offset: Offset(0, size * 0.10),
          ),
        ],
      ),
      child: CustomPaint(painter: _AttirraMarkPainter()),
    );

    if (compact) return mark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(height: size * 0.22),
        Text(
          'ATTIRRA',
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : const Color(0xFF171A3A),
            fontSize: size * 0.29,
            height: 1,
            fontWeight: FontWeight.w900,
            letterSpacing: size * 0.09,
          ),
        ),
        SizedBox(height: size * 0.11),
        Text(
          'Wear your story',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: size * 0.12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }
}
