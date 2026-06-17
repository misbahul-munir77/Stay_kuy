import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  final String title;
  final String? subtitle;
  
  const EmptyState({
    super.key,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon dokumen dengan garis-garis
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey.shade100,
              ),
              child: CustomPaint(
                painter: DocumentIconPainter(),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Custom painter untuk icon dokumen
class DocumentIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade400
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final fillPaint = Paint()
      ..color = Colors.grey.shade50
      ..style = PaintingStyle.fill;

    // Body dokumen
    final documentPath = Path()
      ..moveTo(size.width * 0.2, size.height * 0.15)
      ..lineTo(size.width * 0.2, size.height * 0.85)
      ..lineTo(size.width * 0.8, size.height * 0.85)
      ..lineTo(size.width * 0.8, size.height * 0.35)
      ..lineTo(size.width * 0.65, size.height * 0.35)
      ..lineTo(size.width * 0.65, size.height * 0.15)
      ..close();

    // Lipatan sudut kanan atas
    final foldPath = Path()
      ..moveTo(size.width * 0.65, size.height * 0.15)
      ..lineTo(size.width * 0.8, size.height * 0.35)
      ..lineTo(size.width * 0.65, size.height * 0.35)
      ..close();

    canvas.drawPath(documentPath, fillPaint);
    canvas.drawPath(documentPath, paint);
    canvas.drawPath(foldPath, fillPaint);
    canvas.drawPath(foldPath, paint);

    // Garis-garis horizontal (menyerupai teks)
    final linePaint = Paint()
      ..color = Colors.grey.shade400
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final lineY1 = size.height * 0.5;
    final lineY2 = size.height * 0.6;
    final lineY3 = size.height * 0.7;
    final lineStartX = size.width * 0.25;
    final lineEndX = size.width * 0.75;

    canvas.drawLine(
      Offset(lineStartX, lineY1),
      Offset(lineEndX, lineY1),
      linePaint,
    );
    canvas.drawLine(
      Offset(lineStartX, lineY2),
      Offset(lineEndX, lineY2),
      linePaint,
    );
    canvas.drawLine(
      Offset(lineStartX, lineY3),
      Offset(lineEndX * 0.8, lineY3),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
