import 'package:flutter/material.dart';

/// Light gray chat background with subtle repeating icon watermark (Figma).
class ChatWatermarkBackground extends StatelessWidget {
  const ChatWatermarkBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Color(0xFFF0F0F0)),
        const CustomPaint(painter: _ChatWatermarkPainter()),
        child,
      ],
    );
  }
}

class _ChatWatermarkPainter extends CustomPainter {
  const _ChatWatermarkPainter();

  static const _icons = [
    Icons.menu_book_outlined,
    Icons.lightbulb_outline,
    Icons.school_outlined,
    Icons.science_outlined,
    Icons.calculate_outlined,
    Icons.edit_note_outlined,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 72.0;
    final paint = Paint()
      ..color = const Color(0xFF9CA3AF).withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (var row = 0.0; row < size.height + spacing; row += spacing) {
      for (var col = 0.0; col < size.width + spacing; col += spacing) {
        final index =
            ((row / spacing).floor() + (col / spacing).floor()) % _icons.length;
        final offset = Offset(col + 12, row + 12);
        _drawIcon(canvas, _icons[index], offset, paint);
      }
    }
  }

  void _drawIcon(Canvas canvas, IconData icon, Offset offset, Paint paint) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: 22,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: paint.color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
