import 'dart:math' as math;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/question_model.dart';
import 'constants.dart';

class WorksheetPdfGenerator {
  // ── Emoji → readable text ──────────────────────────────────────────────────
  static const _emojiToText = {
    '🍎': 'apple',
    '⭐': 'star',
    '🐟': 'fish',
    '🦋': 'butterfly',
    '🎈': 'balloon',
    '🌸': 'flower',
    '🐱': 'cat',
    '🐶': 'dog',
    '❤️': 'heart',
    '📚': 'book',
    '🔺': '',
    '🟧': '',
    '🟩': '',
    '⬠': '',
    '⬡': '',
    '🎲': '',
    '🔵': '',
    '🥫': '',
    '📦': '',
    '🎂': '',
    '⚡': '',
    '🏅': '',
    '📊': '',
  };

  static String _sanitize(String text) {
    var r = text;
    _emojiToText.forEach((e, w) => r = r.replaceAll(e, w.isEmpty ? '' : w));
    // Strip any remaining emoji / non-BMP glyphs
    r = r.replaceAll(
      RegExp(
        r'[\u{1F000}-\u{1FFFF}\u{2600}-\u{27BF}\u{FE00}-\u{FEFF}\u{200D}]+',
        unicode: true,
      ),
      '',
    );
    return r.replaceAll(RegExp(r'  +'), ' ').trim();
  }

  // ── Type detection ─────────────────────────────────────────────────────────
  static bool _isCounting(Question q) =>
      q.type == 'counting' ||
      q.questionText.toLowerCase().startsWith('count the');

  static bool _isShape(Question q) => q.type == 'shapes';

  static String _countingItem(Question q) {
    final line = q.questionText.split('\n').first;
    final match = RegExp(r'[Cc]ount the (\w+)').firstMatch(line);
    return match?.group(1) ?? 'item';
  }

  // ── Shape drawing helpers ──────────────────────────────────────────────────
  static const _shapeColor = PdfColor.fromInt(0xFF5CB8FF);
  static const _shapeFill = PdfColor.fromInt(0xFFEAF6FF);

  static String? _extractShapeName(String text) {
    for (final s in [
      'Triangle',
      'Square',
      'Rectangle',
      'Pentagon',
      'Hexagon',
      'Circle',
      'Cube',
      'Sphere',
      'Cylinder',
      'Pyramid',
      'Rectangular Prism',
    ]) {
      if (text.toLowerCase().contains(s.toLowerCase())) return s;
    }
    return null;
  }

  static pw.Widget _drawShape(String name, double size) {
    switch (name.toLowerCase()) {
      case 'circle':
        return pw.Container(
          width: size,
          height: size,
          decoration: const pw.BoxDecoration(
            shape: pw.BoxShape.circle,
            color: _shapeFill,
            border: pw.Border.fromBorderSide(
                pw.BorderSide(color: _shapeColor, width: 2)),
          ),
        );
      case 'square':
        return pw.Container(
          width: size,
          height: size,
          decoration: pw.BoxDecoration(
            color: _shapeFill,
            border: pw.Border.all(color: _shapeColor, width: 2),
          ),
        );
      case 'rectangle':
        return pw.Container(
          width: size * 1.7,
          height: size,
          decoration: pw.BoxDecoration(
            color: _shapeFill,
            border: pw.Border.all(color: _shapeColor, width: 2),
          ),
        );
      case 'triangle':
        return pw.CustomPaint(
          size: PdfPoint(size, size),
          painter: (canvas, ps) {
            canvas
              ..moveTo(ps.x / 2, 4)
              ..lineTo(ps.x - 2, ps.y - 2)
              ..lineTo(2, ps.y - 2)
              ..closePath()
              ..setFillColor(_shapeFill)
              ..fillPath()
              ..moveTo(ps.x / 2, 4)
              ..lineTo(ps.x - 2, ps.y - 2)
              ..lineTo(2, ps.y - 2)
              ..closePath()
              ..setStrokeColor(_shapeColor)
              ..setLineWidth(2)
              ..strokePath();
          },
        );
      case 'pentagon':
        return pw.CustomPaint(
          size: PdfPoint(size, size),
          painter: (canvas, ps) {
            final cx = ps.x / 2;
            final cy = ps.y / 2;
            final r = ps.x / 2 - 2;
            final pts = List.generate(5, (i) {
              final a = (i * 72 - 90) * math.pi / 180;
              return [cx + r * math.cos(a), cy + r * math.sin(a)];
            });
            canvas.moveTo(pts[0][0], pts[0][1]);
            for (int i = 1; i < 5; i++) canvas.lineTo(pts[i][0], pts[i][1]);
            canvas
              ..closePath()
              ..setFillColor(_shapeFill)
              ..fillPath();
            canvas.moveTo(pts[0][0], pts[0][1]);
            for (int i = 1; i < 5; i++) canvas.lineTo(pts[i][0], pts[i][1]);
            canvas
              ..closePath()
              ..setStrokeColor(_shapeColor)
              ..setLineWidth(2)
              ..strokePath();
          },
        );
      case 'hexagon':
        return pw.CustomPaint(
          size: PdfPoint(size, size),
          painter: (canvas, ps) {
            final cx = ps.x / 2;
            final cy = ps.y / 2;
            final r = ps.x / 2 - 2;
            final pts = List.generate(6, (i) {
              final a = (i * 60 - 90) * math.pi / 180;
              return [cx + r * math.cos(a), cy + r * math.sin(a)];
            });
            canvas.moveTo(pts[0][0], pts[0][1]);
            for (int i = 1; i < 6; i++) canvas.lineTo(pts[i][0], pts[i][1]);
            canvas
              ..closePath()
              ..setFillColor(_shapeFill)
              ..fillPath();
            canvas.moveTo(pts[0][0], pts[0][1]);
            for (int i = 1; i < 6; i++) canvas.lineTo(pts[i][0], pts[i][1]);
            canvas
              ..closePath()
              ..setStrokeColor(_shapeColor)
              ..setLineWidth(2)
              ..strokePath();
          },
        );
      default:
        // Cube / prism / 3-D shapes → labelled box
        return pw.Container(
          width: size,
          height: size,
          decoration: pw.BoxDecoration(
            color: _shapeFill,
            border: pw.Border.all(color: _shapeColor, width: 2),
            borderRadius: pw.BorderRadius.circular(4),
          ),
        );
    }
  }

  // ── Main entry ─────────────────────────────────────────────────────────────
  static Future<void> generateAndPrint({
    required List<Question> questions,
    required String childName,
    required int age,
    required String activityId,
    required String difficulty,
  }) async {
    final pdf = pw.Document();
    final actLabel =
        AppConstants.activityTypes.firstWhere((a) => a.id == activityId).label;
    final date = DateFormat('MMM dd, yyyy').format(DateTime.now());
    final diffLabel = difficulty[0].toUpperCase() + difficulty.substring(1);

    final fontReg = await PdfGoogleFonts.nunitoRegular();
    final fontBold = await PdfGoogleFonts.nunitoBold();
    final fontXB = await PdfGoogleFonts.nunitoExtraBold();
    final theme = pw.ThemeData.withFont(base: fontReg, bold: fontBold);

    // 6 per page
    final pages = <List<Question>>[];
    for (int i = 0; i < questions.length; i += 6) {
      pages.add(questions.sublist(
          i, (i + 6) > questions.length ? questions.length : i + 6));
    }

    for (int pageIdx = 0; pageIdx < pages.length; pageIdx++) {
      pdf.addPage(pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        theme: theme,
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────
            pw.Container(
              padding: const pw.EdgeInsets.only(bottom: 10),
              margin: const pw.EdgeInsets.only(bottom: 14),
              decoration: const pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(
                      color: PdfColor.fromInt(0xFF5CB8FF), width: 2),
                ),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Kids Learning Game Builder',
                          style: pw.TextStyle(
                              font: fontXB,
                              fontSize: 18,
                              color: const PdfColor.fromInt(0xFF5CB8FF))),
                      pw.SizedBox(height: 3),
                      pw.Text('$actLabel  |  $diffLabel Level',
                          style: pw.TextStyle(
                              fontSize: 10,
                              color: const PdfColor.fromInt(0xFF718096))),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(date,
                          style: pw.TextStyle(
                              fontSize: 10,
                              color: const PdfColor.fromInt(0xFF718096))),
                      pw.Text('Page ${pageIdx + 1} of ${pages.length}',
                          style: pw.TextStyle(
                              fontSize: 9,
                              color: const PdfColor.fromInt(0xFFA0AEC0))),
                    ],
                  ),
                ],
              ),
            ),

            // ── Student info ───────────────────────────────────
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              margin: const pw.EdgeInsets.only(bottom: 14),
              decoration: pw.BoxDecoration(
                color: const PdfColor.fromInt(0xFFF7FAFC),
                borderRadius: pw.BorderRadius.circular(6),
                border:
                    pw.Border.all(color: const PdfColor.fromInt(0xFFE2E8F0)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Name: ${childName.isEmpty ? "________________________" : childName}',
                    style: pw.TextStyle(font: fontBold, fontSize: 11),
                  ),
                  pw.Text('Age: $age years', style: pw.TextStyle(fontSize: 11)),
                  pw.Text('Score: _____ / ${questions.length}',
                      style: pw.TextStyle(fontSize: 11)),
                ],
              ),
            ),

            // ── Questions ──────────────────────────────────────
            ...pages[pageIdx].asMap().entries.map((e) =>
                _buildQuestion(pageIdx * 6 + e.key, e.value, fontBold, fontXB)),

            pw.Spacer(),

            // ── Footer ─────────────────────────────────────────
            if (pageIdx == pages.length - 1)
              pw.Container(
                padding: const pw.EdgeInsets.only(top: 8),
                decoration: const pw.BoxDecoration(
                  border: pw.Border(
                    top: pw.BorderSide(color: PdfColor.fromInt(0xFFE2E8F0)),
                  ),
                ),
                child: pw.Column(children: [
                  pw.Text(
                    'Answer Key:  ${_buildAnswerKey(questions)}',
                    style: pw.TextStyle(
                        fontSize: 7, color: const PdfColor.fromInt(0xFFA0AEC0)),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Generated by Kids Learning Game Builder',
                    style: pw.TextStyle(
                        fontSize: 8, color: const PdfColor.fromInt(0xFFA0AEC0)),
                  ),
                ]),
              ),
          ],
        ),
      ));
    }

    await Printing.layoutPdf(
      onLayout: (_) async => pdf.save(),
      name: 'worksheet_${activityId}_$difficulty',
    );
  }

  // ── Question card ──────────────────────────────────────────────────────────
  static pw.Widget _buildQuestion(
      int index, Question q, pw.Font fontBold, pw.Font fontXB) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: const PdfColor.fromInt(0xFFFFFAF5),
        borderRadius: pw.BorderRadius.circular(6),
        border: pw.Border.all(
            color: const PdfColor.fromInt(0xFFE8ECF0), width: 0.8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Question ${index + 1}',
              style: pw.TextStyle(
                  font: fontXB,
                  fontSize: 11,
                  color: const PdfColor.fromInt(0xFF5CB8FF))),
          pw.SizedBox(height: 5),

          // Body — branched by type
          if (_isCounting(q))
            _countingBody(q, fontBold)
          else if (_isShape(q))
            _shapeBody(q, fontBold)
          else
            _textBody(q),

          pw.SizedBox(height: 8),
          _optionsRow(q, fontBold),
        ],
      ),
    );
  }

  // ── Counting: draw coloured squares ───────────────────────────────────────
  static pw.Widget _countingBody(Question q, pw.Font fontBold) {
    final count = q.answer;
    final itemName = _countingItem(q);
    const boxSize = 13.0;
    const gap = 3.0;
    const perRow = 10;
    final rows = (count / perRow).ceil();

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Count the ${itemName}s:',
          style: pw.TextStyle(
              font: fontBold,
              fontSize: 12,
              color: const PdfColor.fromInt(0xFF2D3748)),
        ),
        pw.SizedBox(height: 6),
        // Legend chip
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: pw.BoxDecoration(
            color: const PdfColor.fromInt(0xFFEAF6FF),
            borderRadius: pw.BorderRadius.circular(4),
            border: pw.Border.all(
                color: const PdfColor.fromInt(0xFF5CB8FF), width: 0.5),
          ),
          child: pw.Text(
            'Each square = 1 $itemName   |   Total to count: $count',
            style: pw.TextStyle(
                fontSize: 8, color: const PdfColor.fromInt(0xFF5CB8FF)),
          ),
        ),
        pw.SizedBox(height: 6),
        // Grid of squares
        ...List.generate(rows, (row) {
          final start = row * perRow;
          final end = math.min(start + perRow, count);
          final inRow = end - start;
          return pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: gap),
            child: pw.Row(children: [
              ...List.generate(
                  inRow,
                  (_) => pw.Container(
                        width: boxSize,
                        height: boxSize,
                        margin: const pw.EdgeInsets.only(right: gap),
                        decoration: pw.BoxDecoration(
                          color: const PdfColor.fromInt(0xFF5CB8FF),
                          borderRadius: pw.BorderRadius.circular(2),
                        ),
                      )),
            ]),
          );
        }),
      ],
    );
  }

  // ── Shape: draws the shape + clean text ───────────────────────────────────
  static pw.Widget _shapeBody(Question q, pw.Font fontBold) {
    final clean = _sanitize(q.questionText);
    final shapeName = _extractShapeName(q.questionText);

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(clean,
            style: const pw.TextStyle(
                fontSize: 12, color: PdfColor.fromInt(0xFF2D3748))),
        if (shapeName != null) ...[
          pw.SizedBox(height: 8),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              _drawShape(shapeName, 40),
              pw.SizedBox(width: 12),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(shapeName,
                      style: pw.TextStyle(
                          font: fontBold,
                          fontSize: 13,
                          color: const PdfColor.fromInt(0xFF5CB8FF))),
                  pw.Text(
                    _shapeHint(shapeName),
                    style: pw.TextStyle(
                        fontSize: 9, color: const PdfColor.fromInt(0xFF718096)),
                  ),
                ],
              ),
            ],
          ),
        ],
      ],
    );
  }

  static String _shapeHint(String name) {
    return switch (name.toLowerCase()) {
      'triangle' => '3 straight sides',
      'square' => '4 equal sides',
      'rectangle' => '4 sides, 2 pairs equal',
      'pentagon' => '5 sides',
      'hexagon' => '6 sides',
      'circle' => 'No straight sides',
      'cube' => '6 faces, 12 edges, 8 vertices',
      'sphere' => 'Curved surface, no edges',
      'cylinder' => '3 faces, 2 circular edges',
      'pyramid' => '5 faces, 8 edges, 5 vertices',
      'rectangular prism' => '6 faces, 12 edges, 8 vertices',
      _ => '',
    };
  }

  // ── Plain text body ────────────────────────────────────────────────────────
  static pw.Widget _textBody(Question q) {
    return pw.Text(
      _sanitize(q.questionText),
      style:
          const pw.TextStyle(fontSize: 13, color: PdfColor.fromInt(0xFF2D3748)),
    );
  }

  // ── Options row ────────────────────────────────────────────────────────────
  static pw.Widget _optionsRow(Question q, pw.Font fontBold) {
    return pw.Wrap(
      spacing: 8,
      runSpacing: 6,
      children: q.options.asMap().entries.map((e) {
        final letter = String.fromCharCode(65 + e.key);
        return pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: pw.BoxDecoration(
            borderRadius: pw.BorderRadius.circular(5),
            border: pw.Border.all(
                color: const PdfColor.fromInt(0xFF5CB8FF), width: 0.8),
            color: const PdfColor.fromInt(0xFFF0F8FF),
          ),
          child: pw.Text('$letter)  ${e.value}',
              style: pw.TextStyle(
                  font: fontBold,
                  fontSize: 11,
                  color: const PdfColor.fromInt(0xFF2D3748))),
        );
      }).toList(),
    );
  }

  // ── Answer key ─────────────────────────────────────────────────────────────
  static String _buildAnswerKey(List<Question> questions) {
    return questions.asMap().entries.map((e) {
      final idx = e.value.options.indexOf(e.value.answer);
      final letter = idx >= 0 ? String.fromCharCode(65 + idx) : '?';
      return 'Q${e.key + 1}:$letter';
    }).join('  ');
  }
}
